using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

using ParkEasy.Application.Gate;
using ParkEasy.Domain.Entities;
using ParkEasy.Domain.Enums;
using ParkEasy.Domain.ValueObjects;
using ParkEasy.Infrastructure.Persistence;

using Testcontainers.MsSql;

namespace ParkEasy.IntegrationTests;

public sealed class CheckOutTests : IAsyncLifetime
{
    private readonly MsSqlContainer _container =
        new MsSqlBuilder("mcr.microsoft.com/mssql/server:2022-latest")
            .Build();

    private WebApplicationFactory<Program> _factory = null!;

    private Guid _bookingId;
    private Guid _slotId;

    private readonly DateTimeOffset _startTime =
        new(2026, 12, 29, 10, 0, 0, TimeSpan.Zero);

    public async Task InitializeAsync()
    {
        // Start SQL Server container
        await _container.StartAsync();

        var connectionString = new SqlConnectionStringBuilder(
            _container.GetConnectionString())
        {
            InitialCatalog = "ParkEasyCheckOutTests"
        }.ConnectionString;

        // Start the API using the test database
        _factory = new CheckOutApiFactory(connectionString);

        using var scope = _factory.Services.CreateScope();

        var db = scope.ServiceProvider
            .GetRequiredService<ParkEasyDbContext>();

        // Apply existing EF Core migrations
        await db.Database.MigrateAsync();

        // Create test data
        var lot = new Lot(
            "Test Parking",
            "Greater Noida");

        var level = lot.AddLevel(1);

        var slot = level.AddSlot(
            "B-12",
            SlotType.Standard);

        var vehicle = new Vehicle(
            "UP16AB1234",
            SlotType.Standard);

        var booking = Booking.Create(
            slot.Id,
            vehicle.Id,
            new TimeRange(
                _startTime,
                _startTime.AddHours(3)));

        booking.Confirm();
        booking.CheckIn();

        slot.Occupy();

        db.Lots.Add(lot);
        db.Levels.Add(level);
        db.Slots.Add(slot);
        db.Vehicles.Add(vehicle);
        db.Bookings.Add(booking);

        await db.SaveChangesAsync();

        _bookingId = booking.Id;
        _slotId = slot.Id;
    }

    [Fact]
    public async Task CheckOut_WhenSuccessful_CommitsAllChanges()
    {
        // Arrange
        using var scope = _factory.Services.CreateScope();

        var service = scope.ServiceProvider
            .GetRequiredService<CheckOutService>();

        var baseRate = Money.Of(20m);
        var actualEnd = _startTime.AddHours(2);

        // Act
        var invoice = await service.CheckOutAsync(
            _bookingId,
            baseRate,
            actualEnd);

        // Verify using a fresh database context
        using var verificationScope =
            _factory.Services.CreateScope();

        var db = verificationScope.ServiceProvider
            .GetRequiredService<ParkEasyDbContext>();

        var booking = await db.Bookings
            .AsNoTracking()
            .SingleAsync(b => b.Id == _bookingId);

        var slot = await db.Slots
            .AsNoTracking()
            .SingleAsync(s => s.Id == _slotId);

        var savedInvoice = await db.Invoices
            .AsNoTracking()
            .SingleAsync(i => i.BookingId == _bookingId);

        // Assert
        Assert.Equal(BookingStatus.CheckedOut, booking.Status);

        Assert.False(slot.IsOccupied);

        Assert.Equal(invoice.Id, savedInvoice.Id);

        Assert.Equal(_bookingId, savedInvoice.BookingId);

        Assert.Equal(40m, savedInvoice.Total.Amount);

        Assert.Equal("INR", savedInvoice.Total.Currency);
    }

    [Fact]
    public async Task CheckOut_WhenFailureOccurs_RollsBackAllChanges()
    {
        // Arrange
        using var scope = _factory.Services.CreateScope();

        var service = scope.ServiceProvider
            .GetRequiredService<CheckOutService>();

        var db = scope.ServiceProvider
            .GetRequiredService<ParkEasyDbContext>();

        var baseRate = Money.Of(20m);
        var actualEnd = _startTime.AddHours(2);

        // Simulate failure after database writes
        // but before the transaction commits.
        db.SavedChanges += (_, _) =>
        {
            throw new InvalidOperationException(
                "Simulated checkout failure.");
        };

        // Act
        var exception =
            await Assert.ThrowsAsync<InvalidOperationException>(
                () => service.CheckOutAsync(
                    _bookingId,
                    baseRate,
                    actualEnd));

        Assert.Equal(
            "Simulated checkout failure.",
            exception.Message);

        // Verify rollback using a fresh database context
        using var verificationScope =
            _factory.Services.CreateScope();

        var verificationDb = verificationScope.ServiceProvider
            .GetRequiredService<ParkEasyDbContext>();

        var booking = await verificationDb.Bookings
            .AsNoTracking()
            .SingleAsync(b => b.Id == _bookingId);

        var slot = await verificationDb.Slots
            .AsNoTracking()
            .SingleAsync(s => s.Id == _slotId);

        var invoiceExists = await verificationDb.Invoices
            .AnyAsync(i => i.BookingId == _bookingId);

        // Assert that all database changes were rolled back
        Assert.Equal(BookingStatus.CheckedIn, booking.Status);

        Assert.True(slot.IsOccupied);

        Assert.False(invoiceExists);
    }

    public async Task DisposeAsync()
    {
        if (_factory is not null)
        {
            await _factory.DisposeAsync();
        }

        await _container.DisposeAsync();
    }

    private sealed class CheckOutApiFactory(
        string connectionString)
        : WebApplicationFactory<Program>
    {
        protected override void ConfigureWebHost(
            IWebHostBuilder builder)
        {
            builder.ConfigureServices(services =>
            {
                services.RemoveAll<ParkEasyDbContext>();

                services.AddScoped<ParkEasyDbContext>(_ =>
                {
                    var options =
                        new DbContextOptionsBuilder<ParkEasyDbContext>()
                            .UseSqlServer(connectionString)
                            .Options;

                    return new ParkEasyDbContext(options);
                });
            });
        }
    }
}