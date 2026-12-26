using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Options;

using ParkEasy.DataGen;

var builder = Host.CreateApplicationBuilder(
    new HostApplicationBuilderSettings
    {
        ContentRootPath = AppContext.BaseDirectory
    });

builder.Services.Configure<DataGenOptions>(
    builder.Configuration.GetSection("DataGen"));

builder.Services.AddTransient<ParkingHistoryGenerator>();

using var host = builder.Build();

var options = host.Services
    .GetRequiredService<IOptions<DataGenOptions>>().Value;

var command = args.Length > 0 ? args[0] : "help";

switch (command)
{
    case "generate":

        int seed = options.Seed;
        string output = options.OutputDirectory;

        for (int i = 1; i < args.Length; i++)
        {
            switch (args[i])
            {
                case "--seed":
                    if (++i >= args.Length ||
                        !int.TryParse(args[i], out seed))
                    {
                        Console.WriteLine("Invalid seed.");
                        return 1;
                    }
                    break;

                case "--out":
                    if (++i >= args.Length ||
                        string.IsNullOrWhiteSpace(args[i]))
                    {
                        Console.WriteLine("Invalid output directory.");
                        return 1;
                    }

                    output = args[i];
                    break;

                default:
                    Console.WriteLine($"Unknown argument: {args[i]}");
                    return 1;
            }
        }

        Directory.CreateDirectory(output);

        var generator = host.Services
            .GetRequiredService<ParkingHistoryGenerator>();

        Console.WriteLine($"Generating parking history with seed {seed}...");

        CsvWriter.WriteBookings(
            Path.Combine(output, "bookings.csv"),
            generator.Generate(seed));

        CsvWriter.WriteSensorEvents(
            Path.Combine(output, "sensor_events.csv"),
            generator.Generate(seed));

        Console.WriteLine("Data generation completed.");
        Console.WriteLine($"Files saved in: {Path.GetFullPath(output)}");

        DataSummary.PrintBookings(
            generator.Generate(seed));

        break;

    case "import":

        if (args.Length != 2 || !File.Exists(args[1]))
        {
            Console.WriteLine("Provide a valid CSV file path.");
            return 1;
        }

        DataSummary.PrintBookings(
            CsvImporter.ReadBookings(args[1]));

        Console.WriteLine("Import completed.");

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
        Console.WriteLine("generate --seed 42 --out data/generated");
        Console.WriteLine("import <csv-file-path>");
        Console.WriteLine("simulate");
        break;
}

return 0;