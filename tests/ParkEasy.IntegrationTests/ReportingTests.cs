using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

using ParkEasy.Domain.Entities;
using ParkEasy.Domain.Enums;
using ParkEasy.Domain.ValueObjects;
using ParkEasy.Infrastructure.Persistence;

using Testcontainers.MsSql;

namespace ParkEasy.IntegrationTests;

public class ReportingTests : IAsyncLifetime
{
    private readonly MsSqlContainer container =
        new MsSqlBuilder("mcr.microsoft.com/mssql/server:2022-latest")
            .Build();

    private WebApplicationFactory<Program> factory = null!;

    public async Task InitializeAsync()
    {
        await container.StartAsync();

        factory = new WebApplicationFactory<Program>()
            .WithWebHostBuilder(builder =>
            {
                builder.ConfigureAppConfiguration((_, config) =>
                {
                    config.AddInMemoryCollection(
                        new Dictionary<string, string?>
                        {
                            ["ConnectionStrings:Default"] =
                                container.GetConnectionString()
                        });
                });
            });
    }

    public async Task DisposeAsync()
    {
        if (factory is not null)
        {
            await factory.DisposeAsync();
        }

        await container.DisposeAsync();
    }

    [Fact]
    public async Task LiveOccupancy_MatchesLinq()
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider
            .GetRequiredService<ParkEasyDbContext>();

        var connection = new SqlConnectionStringBuilder(
            container.GetConnectionString())
        {
            InitialCatalog = "ParkEasyReportingTests"
        };

        db.Database.SetConnectionString(connection.ConnectionString);

        await db.Database.MigrateAsync();
        await using var transaction =
            await db.Database.BeginTransactionAsync();

        var lot = new Lot("Test Occupancy", "Test Address");
        var level = lot.AddLevel(0);

        var slot = level.AddSlot("S-01", SlotType.Standard);
        slot.Occupy();

        level.AddSlot("S-02", SlotType.Standard);

        db.Lots.Add(lot);
        await db.SaveChangesAsync();

        var expected = await db.Slots
            .Where(s => s.LevelId == level.Id)
            .GroupBy(s => s.Type)
            .Select(g => new
            {
                TotalSlots = g.Count(),
                OccupiedSlots = g.Count(s => s.IsOccupied)
            })
            .SingleAsync();

        var results = await db.Database
            .SqlQuery<OccupancyResult>($@"
                SELECT TotalSlots, OccupiedSlots
                FROM dbo.vw_LiveOccupancy
                WHERE LotId = {lot.Id}
                AND LevelNumber = 0
                AND SlotType = 1")
            .ToListAsync();

        var actual = Assert.Single(results);

        Assert.Equal(expected.TotalSlots, actual.TotalSlots);
        Assert.Equal(expected.OccupiedSlots, actual.OccupiedSlots);

        await transaction.RollbackAsync();
    }

    [Fact]
    public async Task DailyRevenue_MatchesLinq()
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider
            .GetRequiredService<ParkEasyDbContext>();

        var connection = new SqlConnectionStringBuilder(
            container.GetConnectionString())
        {
            InitialCatalog = "ParkEasyReportingTests"
        };

        db.Database.SetConnectionString(connection.ConnectionString);

        await db.Database.MigrateAsync();
        await using var transaction =
            await db.Database.BeginTransactionAsync();

        var lot = new Lot("Test Revenue", "Test Address");
        var level = lot.AddLevel(0);
        var slot = level.AddSlot("S-01", SlotType.Standard);

        db.Lots.Add(lot);
        await db.SaveChangesAsync();

        var vehicleId = Guid.NewGuid();
        var bookingId = Guid.NewGuid();
        var plate = Guid.NewGuid().ToString("N").Substring(0, 16);

        var start = new DateTimeOffset(
            2026, 12, 29, 10, 0, 0, TimeSpan.Zero);

        var end = start.AddMinutes(150);

        await db.Database.ExecuteSqlInterpolatedAsync($@"
            INSERT INTO dbo.Vehicles
                (Id, LicensePlate, RequiredSlotType)
            VALUES ({vehicleId}, {plate}, 1);

            INSERT INTO dbo.Bookings
                (Id, SlotId, VehicleId, StartTime, EndTime, Status)
            VALUES
                ({bookingId}, {slot.Id}, {vehicleId},
                 {start}, {end}, 3);
        ");

        db.Invoices.Add(
            new Invoice(bookingId, Money.Of(120m), end));

        await db.SaveChangesAsync();

        var day = new DateTimeOffset(
            2026, 12, 29, 0, 0, 0, TimeSpan.Zero);

        var invoices = await (
            from invoice in db.Invoices
            join booking in db.Bookings
                on invoice.BookingId equals booking.Id
            join parkingSlot in db.Slots
                on booking.SlotId equals parkingSlot.Id
            join parkingLevel in db.Levels
                on parkingSlot.LevelId equals parkingLevel.Id
            where parkingLevel.LotId == lot.Id
                && invoice.IssuedAt >= day
                && invoice.IssuedAt < day.AddDays(1)
            select invoice
        ).AsNoTracking().ToListAsync();

        var expected = invoices.Aggregate(
            Money.Zero(), (sum, invoice) => sum.Add(invoice.Total));

        var results = await db.Database
            .SqlQuery<RevenueResult>($@"
                EXEC dbo.sp_DailyRevenue
                    @LotId = {lot.Id},
                    @Date = {day.Date}")
            .ToListAsync();

        var actual = Assert.Single(results);

        Assert.Equal(expected, Money.Of(actual.DailyRevenue));

        await transaction.RollbackAsync();
    }

    public class OccupancyResult
    {
        public int TotalSlots { get; set; }
        public int OccupiedSlots { get; set; }
    }

    public class RevenueResult
    {
        [Precision(38, 2)]
        public decimal DailyRevenue { get; set; }
    }
}