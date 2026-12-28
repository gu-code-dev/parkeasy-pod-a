using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;

using ParkEasy.DataGen;
using ParkEasy.Domain.Entities;
using ParkEasy.Domain.Enums;
using ParkEasy.Domain.ValueObjects;
using ParkEasy.Infrastructure.Persistence;

var builder = Host.CreateApplicationBuilder(args);

var options = builder.Configuration
    .GetSection("DataGen")
    .Get<DataGenOptions>() ?? new DataGenOptions();

builder.Services.AddSingleton(options);
builder.Services.AddTransient<ParkingHistoryGenerator>();
builder.Services.AddScoped<DatabaseSeeder>();

var connectionString = builder.Configuration.GetConnectionString("DefaultConnection")
    ?? throw new InvalidOperationException("ConnectionStrings:DefaultConnection is missing in appsettings.json.");

builder.Services.AddDbContext<ParkEasyDbContext>(opt =>
    opt.UseSqlServer(connectionString));

using var host = builder.Build();

if (args.Length == 0)
{
    Console.WriteLine("Available commands:");
    Console.WriteLine("seed");
    Console.WriteLine("generate --seed 42 --out data/generated");
    Console.WriteLine("import <csv-file-path>");
    Console.WriteLine("simulate");
    return 1;
}

string command = args[0].ToLowerInvariant();

switch (command)
{
    case "seed":
        using (var scope = host.Services.CreateScope())
        {
            var seeder = scope.ServiceProvider.GetRequiredService<DatabaseSeeder>();
            await seeder.SeedParkingDataAsync();
            await seeder.SeedVehiclesAsync();
        }

        break;

    case "generate":

        int seed = 42;
        string output = options.OutputDirectory;

        for (int i = 1; i < args.Length; i++)
        {
            if (args[i] == "--seed" && i + 1 < args.Length && int.TryParse(args[i + 1], out int parsedSeed))
            {
                seed = parsedSeed;
                i++;
            }
            else if (args[i] == "--out" && i + 1 < args.Length)
            {
                output = args[i + 1];
                i++;
            }
        }

        Directory.CreateDirectory(output);

        var generator = host.Services.GetRequiredService<ParkingHistoryGenerator>();
        var generatedBookings = generator.Generate(seed).ToList();

        CsvWriter.WriteBookings(
            Path.Combine(output, "bookings.csv"),
            generatedBookings);

        CsvWriter.WriteSensorEvents(
            Path.Combine(output, "sensor_events.csv"),
            generatedBookings);

        Console.WriteLine("Data generation completed.");
        Console.WriteLine($"Files saved in: {Path.GetFullPath(output)}");

        DataSummary.PrintBookings(generatedBookings);

        break;

    case "import":

        if (args.Length != 2 || !File.Exists(args[1]))
        {
            Console.WriteLine("Provide a valid CSV file path.");
            return 1;
        }

        var records = CsvImporter.ReadBookings(args[1]).ToList();
        DataSummary.PrintBookings(records);

        using (var scope = host.Services.CreateScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<ParkEasyDbContext>();
            db.ChangeTracker.AutoDetectChangesEnabled = false;

            // Existing Lots aur Slots DB se load karo (duplicate error se bachne ke liye)
            var existingLots = await db.Lots
                .Include(l => l.Levels)
                .ThenInclude(lv => lv.Slots)
                .AsNoTracking()
                .ToListAsync();

            if (!existingLots.Any())
            {
                Console.WriteLine("Lots table is empty. Run 'dotnet run --project tools/ParkEasy.DataGen -- seed' first.");
                return 1;
            }

            // Lot ID mapping (e.g., 1 -> Office, 2 -> Mall, 3 -> Residential)
            var lotIdMap = options.Lots.ToDictionary(
                o => o.Id,
                o => existingLots.First(l => l.Name.Contains(o.Type, StringComparison.OrdinalIgnoreCase)).Id
            );

            // (LotId, SlotCode) -> Slot Guid map
            var slotMap = existingLots
                .SelectMany(l => l.Levels.SelectMany(lv => lv.Slots.Select(s => new { LotId = l.Id, s.Code, s.Id })))
                .ToDictionary(x => (x.LotId, x.Code), x => x.Id);

            // Vehicles aur Bookings batch mein insert karo
            const int batchSize = 2000;
            for (int i = 0; i < records.Count; i++)
            {
                var r = records[i];
                var slotType = r.VehicleType.Equals("Two-wheeler", StringComparison.OrdinalIgnoreCase)
                    ? SlotType.Compact
                    : SlotType.Standard;

                var vehicle = new Vehicle($"SIM-{r.BookingId:D6}", slotType);
                db.Vehicles.Add(vehicle);

                var dbLotId = lotIdMap[r.LotId];
                var slotCode = $"S{r.SlotId:D3}"; // DB format: S001, S002...

                if (!slotMap.TryGetValue((dbLotId, slotCode), out var dbSlotId))
                    continue;

                var window = new TimeRange(
                    new DateTimeOffset(DateTime.SpecifyKind(r.EntryTime, DateTimeKind.Utc)),
                    new DateTimeOffset(DateTime.SpecifyKind(r.ExitTime, DateTimeKind.Utc)));

                var booking = Booking.Create(dbSlotId, vehicle.Id, window);
                db.Bookings.Add(booking);

                if ((i + 1) % batchSize == 0)
                {
                    await db.SaveChangesAsync();
                    db.ChangeTracker.Clear();
                    Console.WriteLine($"Imported {i + 1}/{records.Count} bookings...");
                }
            }

            await db.SaveChangesAsync();
            db.ChangeTracker.AutoDetectChangesEnabled = true;
        }

        Console.WriteLine("Database import completed.");

        break;

    case "simulate":

        string sensorPath = Path.Combine(
            options.OutputDirectory, "sensor_events.csv");

        if (!File.Exists(sensorPath))
        {
            Console.WriteLine("Sensor data not found. Run generate first.");
            return 1;
        }

        var simulator = new SensorSimulator();

        var eventCounts = new Dictionary<bool, int>
        {
            [true] = 0,
            [false] = 0
        };

        using (var cts = new CancellationTokenSource())
        {
            ConsoleCancelEventHandler cancelHandler = (sender, e) =>
            {
                e.Cancel = true;
                cts.Cancel();
            };

            Console.CancelKeyPress += cancelHandler;

            Console.WriteLine("Sensor simulation started.");
            Console.WriteLine("Press Ctrl+C to stop.");

            try
            {
                await foreach (var sensorEvent in
                    simulator.Simulate(sensorPath, cts.Token))
                {
                    eventCounts[sensorEvent.IsOccupied]++;

                    string status = sensorEvent.IsOccupied
                        ? "Occupied" : "Available";

                    Console.WriteLine(
                        $"{sensorEvent.Timestamp:yyyy-MM-dd HH:mm:ss} | Lot {sensorEvent.LotId} | Slot {sensorEvent.SlotId} | {status}");
                }
            }
            catch (OperationCanceledException)
            {
                Console.WriteLine("Simulation stopped.");
            }
            finally
            {
                Console.CancelKeyPress -= cancelHandler;
            }
        }

        Console.WriteLine("\n--- Sensor Simulation Summary ---");
        Console.WriteLine($"Total events: {eventCounts.Values.Sum()}");
        Console.WriteLine($"Occupied events: {eventCounts[true]}");
        Console.WriteLine($"Available events: {eventCounts[false]}");

        break;

    default:
        Console.WriteLine("Available commands:");
        Console.WriteLine("seed");
        Console.WriteLine("generate --seed 42 --out data/generated");
        Console.WriteLine("import <csv-file-path>");
        Console.WriteLine("simulate");
        break;
}

return 0;