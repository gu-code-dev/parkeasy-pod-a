
using Microsoft.EntityFrameworkCore;

using ParkEasy.Domain.Entities;
using ParkEasy.Domain.Enums;
using ParkEasy.Infrastructure.Persistence;

namespace ParkEasy.DataGen;

public class DatabaseSeeder
{
    private readonly ParkEasyDbContext _db;

    public DatabaseSeeder(ParkEasyDbContext db)
    {
        _db = db;
    }

    public async Task SeedParkingDataAsync()
    {
        if (await _db.Lots.AnyAsync())
        {
            Console.WriteLine("Parking data already exists.");
            return;
        }

        var lotData = new[]
        {
            new { Name = "Office Parking", Address = "Office Location", Capacity = 100 },
            new { Name = "Mall Parking", Address = "Mall Location", Capacity = 150 },
            new { Name = "Residential Parking", Address = "Residential Location", Capacity = 80 }
        };

        foreach (var data in lotData)
        {
            var lot = new Lot(data.Name, data.Address);
            var level = lot.AddLevel(1);

            for (int i = 1; i <= data.Capacity; i++)
            {
                level.AddSlot($"S{i:000}", SlotType.Standard);
            }

            _db.Lots.Add(lot);
        }

        await _db.SaveChangesAsync();

        Console.WriteLine("Parking seed data inserted successfully.");
        Console.WriteLine("Lots: 3");
        Console.WriteLine("Levels: 3");
        Console.WriteLine("Slots: 330");
    }

    public async Task SeedVehiclesAsync()
    {
        if (await _db.Vehicles.AnyAsync())
        {
            Console.WriteLine("Vehicles already exist.");
            return;
        }

        var vehicles = new List<Vehicle>();

        for (int i = 1; i <= 330; i++)
        {
            vehicles.Add(
                new Vehicle(
                    $"PE-{i:0000}",
                    SlotType.Standard));
        }

        await _db.Vehicles.AddRangeAsync(vehicles);
        await _db.SaveChangesAsync();

        Console.WriteLine("Vehicles inserted: 330");
    }
}