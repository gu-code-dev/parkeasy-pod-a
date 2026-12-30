using System.Net;
using System.Net.Http.Json;

using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

using ParkEasy.Application.Lots.DTOs;
using ParkEasy.Domain.Entities;
using ParkEasy.Domain.Enums;
using ParkEasy.Infrastructure.Persistence;

using Testcontainers.MsSql;

namespace ParkEasy.IntegrationTests;

public sealed class LotsTests : IAsyncLifetime
{
    private readonly MsSqlContainer _container =
        new MsSqlBuilder("mcr.microsoft.com/mssql/server:2022-latest")
            .Build();

    private WebApplicationFactory<Program> _factory = null!;
    private HttpClient _client = null!;

    private Guid _lotId;

    public async Task InitializeAsync()
    {
        await _container.StartAsync();

        var connectionString = new SqlConnectionStringBuilder(
            _container.GetConnectionString())
        {
            InitialCatalog = "ParkEasyLotsTests"
        }.ConnectionString;

        _factory = new LotsApiFactory(connectionString);
        _client = _factory.CreateClient();

        using var scope = _factory.Services.CreateScope();

        var db = scope.ServiceProvider
            .GetRequiredService<ParkEasyDbContext>();

        await db.Database.MigrateAsync();

        var lot = new Lot(
            "Test Parking",
            "Sector 18, Noida");

        var level = lot.AddLevel(0);
        var slot = level.AddSlot("A-01", SlotType.Standard);

        db.Lots.Add(lot);
        db.Levels.Add(level);
        db.Slots.Add(slot);

        await db.SaveChangesAsync();

        _lotId = lot.Id;
    }

    [Fact]
    public async Task SearchLots_ReturnsPaginatedResults()
    {
        var response = await _client.GetAsync(
            "/api/v1/lots?page=1&pageSize=10");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);

        var result = await response.Content
            .ReadFromJsonAsync<PagedResultResponse>();

        Assert.NotNull(result);
        Assert.Equal(1, result.Page);
        Assert.Equal(10, result.PageSize);
        Assert.Equal(1, result.TotalCount);
        Assert.Single(result.Items);
    }

    [Fact]
    public async Task GetLot_WhenNotFound_Returns404ProblemDetails()
    {
        var response = await _client.GetAsync(
            $"/api/v1/lots/{Guid.NewGuid()}");

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);

        var problem = await response.Content
            .ReadFromJsonAsync<ProblemDetailsResponse>();

        Assert.NotNull(problem);
        Assert.Equal(404, problem.Status);
        Assert.Equal("Lot not found", problem.Title);
    }

    [Fact]
    public async Task SearchLots_WhenPageSizeExceedsLimit_Returns400()
    {
        var response = await _client.GetAsync(
            "/api/v1/lots?pageSize=500");

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);

        var problem = await response.Content
            .ReadFromJsonAsync<ProblemDetailsResponse>();

        Assert.NotNull(problem);
        Assert.Equal(400, problem.Status);
    }
    [Fact]
    public async Task SearchLots_WhenAvailabilityWindowIsInvalid_Returns400()
    {
        var response = await _client.GetAsync(
            "/api/v1/lots?availableFrom=2027-01-01T12:00:00Z&availableTo=2027-01-01T10:00:00Z");

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task GetSlots_WhenLotExists_ReturnsSlotDetails()
    {
        var response = await _client.GetAsync(
            $"/api/v1/lots/{_lotId}/slots");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);

        var slots = await response.Content
            .ReadFromJsonAsync<List<SlotResponse>>();

        Assert.NotNull(slots);

        var slot = Assert.Single(slots);

        Assert.Equal("A-01", slot.Code);
        Assert.Equal(SlotType.Standard, slot.Type);
        Assert.Equal(SlotAvailabilityStatus.Free, slot.Status);
    }

    public async Task DisposeAsync()
    {
        _client?.Dispose();

        if (_factory is not null)
        {
            await _factory.DisposeAsync();
        }

        await _container.DisposeAsync();
    }

    private sealed class LotsApiFactory(string connectionString)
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

    private sealed class PagedResultResponse
    {
        public List<LotResponse> Items { get; set; } = [];
        public int Page { get; set; }
        public int PageSize { get; set; }
        public int TotalCount { get; set; }
    }

    private sealed class LotResponse
    {
        public Guid Id { get; set; }
        public string Name { get; set; } = string.Empty;
        public string Address { get; set; } = string.Empty;
    }

    private sealed class ProblemDetailsResponse
    {
        public int? Status { get; set; }
        public string? Title { get; set; }
    }
    private sealed class SlotResponse
    {
        public Guid Id { get; set; }
        public string Code { get; set; } = string.Empty;
        public SlotType Type { get; set; }
        public int LevelNumber { get; set; }
        public SlotAvailabilityStatus Status { get; set; }
    }
}