using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Options;

using ParkEasy.DataGen;
using ParkEasy.DataGen.Configuration;
using ParkEasy.DataGen.Services;
using ParkEasy.Infrastructure.Persistence;

var builder = Host.CreateApplicationBuilder(
    new HostApplicationBuilderSettings
    {
        ContentRootPath = AppContext.BaseDirectory,
        Args = []
    }
);

builder.Services
    .AddOptions<DataGenOptions>()
    .Bind(builder.Configuration.GetSection("DataGen"))
    .Validate(options => options.Months > 0,
        "Months must be greater than zero.")
    .Validate(options => options.LotCount > 0,
        "LotCount must be greater than zero.")
    .Validate(options => options.SlotsPerLot > 0,
        "SlotsPerLot must be greater than zero.")
    .Validate(options => options.SensorIntervalMilliseconds >= 0,
        "Sensor interval cannot be negative.")
    .Validate(options =>
        double.IsFinite(options.SensorReplaySpeed) &&
        options.SensorReplaySpeed > 0,
        "Sensor replay speed must be greater than zero.")
    .Validate(options =>
        !string.IsNullOrWhiteSpace(options.OutputDirectory),
        "Output directory is required.");

// Command-line arguments

string command = args.Length > 0
    ? args[0].ToLowerInvariant()
    : "help";

int? seedOverride = null;
string? outputOverride = null;

if (command == "generate")
{
    for (int i = 1; i < args.Length; i++)
    {
        switch (args[i])
        {
            case "--seed":
                if (i + 1 >= args.Length ||
                    !int.TryParse(args[++i], out int seed))
                {
                    Console.Error.WriteLine("Invalid seed value.");
                    return 1;
                }

                seedOverride = seed;
                break;

            case "--out":
                if (i + 1 >= args.Length ||
                    string.IsNullOrWhiteSpace(args[i + 1]) ||
                    args[i + 1].StartsWith("--"))
                {
                    Console.Error.WriteLine(
                        "Output directory is required."
                    );

                    return 1;
                }

                outputOverride = args[++i];
                break;

            default:
                Console.Error.WriteLine(
                    $"Unknown argument: {args[i]}"
                );

                return 1;
        }
    }
}

// Override appsettings.json using command-line values

builder.Services.PostConfigure<DataGenOptions>(options =>
{
    if (seedOverride.HasValue)
    {
        options.Seed = seedOverride.Value;
    }

    if (outputOverride != null)
    {
        options.OutputDirectory = outputOverride;
    }
});

// Dependency injection

string? connectionString = builder.Configuration.GetConnectionString("DefaultConnection");

if (!string.IsNullOrWhiteSpace(connectionString))
{
    builder.Services.AddDbContext<ParkEasyDbContext>(opt =>
        opt.UseSqlServer(connectionString));
    builder.Services.AddScoped<DatabaseSeeder>();
}

builder.Services.AddSingleton<HistoryGenerator>();
builder.Services.AddSingleton<CsvWriter>();
builder.Services.AddSingleton<CsvImporter>();
builder.Services.AddSingleton<SensorSimulator>();
builder.Services.AddSingleton<SummaryService>();

using var host = builder.Build();

var options = host.Services
    .GetRequiredService<IOptions<DataGenOptions>>()
    .Value;

var generator = host.Services
    .GetRequiredService<HistoryGenerator>();

var csvWriter = host.Services
    .GetRequiredService<CsvWriter>();

var csvImporter = host.Services
    .GetRequiredService<CsvImporter>();

var simulator = host.Services
    .GetRequiredService<SensorSimulator>();

var summaryService = host.Services
    .GetRequiredService<SummaryService>();

string repositoryRoot = FindRepositoryRoot();

string outputDirectory = Path.GetFullPath(
    Path.Combine(
        repositoryRoot,
        options.OutputDirectory
    )
);

// Execute command

switch (command)
{
    case "seed":
        {
            if (string.IsNullOrWhiteSpace(connectionString))
            {
                Console.Error.WriteLine(
                    "ConnectionStrings:DefaultConnection is missing in appsettings.json."
                );

                return 1;
            }

            using var scope = host.Services.CreateScope();
            var seeder = scope.ServiceProvider.GetRequiredService<DatabaseSeeder>();
            await seeder.SeedParkingDataAsync();
            await seeder.SeedVehiclesAsync();

            break;
        }

    case "generate":
        {
            Console.WriteLine("Generating parking history...");

            Console.WriteLine($"Seed: {options.Seed}");
            Console.WriteLine($"Months: {options.Months}");

            var result = generator.Generate();

            csvWriter.Write(
                outputDirectory,
                result.Lots,
                result.Bookings,
                result.SensorEvents
            );

            Console.WriteLine("Data generated successfully.");

            Console.WriteLine(
                $"Output directory: {outputDirectory}"
            );

            Console.WriteLine(
                $"Lots: {result.Lots.Count}"
            );

            Console.WriteLine(
                $"Bookings: {result.Bookings.Count}"
            );

            Console.WriteLine(
                $"Sensor Events: {result.SensorEvents.Count}"
            );

            summaryService.PrintSummary(
                result.Lots,
                result.Bookings
            );

            break;
        }

    case "simulate":
        {
            string sensorFilePath = Path.Combine(
                outputDirectory,
                "sensor_events.csv"
            );

            if (!File.Exists(sensorFilePath))
            {
                Console.Error.WriteLine(
                    "Sensor CSV file not found."
                );

                Console.Error.WriteLine(
                    "Run generate before simulate."
                );

                return 1;
            }

            Console.WriteLine(
                $"Reading sensor events from: {sensorFilePath}"
            );

            using var cancellation =
                new CancellationTokenSource();

            ConsoleCancelEventHandler handler = (_, eventArgs) =>
            {
                eventArgs.Cancel = true;
                cancellation.Cancel();
            };

            Console.CancelKeyPress += handler;

            try
            {
                var sensorEvents =
                    csvImporter.ReadSensorEvents(sensorFilePath);

                await simulator.SimulateAsync(
                    sensorEvents,
                    cancellation.Token,
                    alreadySorted: true
                );
            }
            catch (InvalidDataException exception)
            {
                Console.Error.WriteLine(exception.Message);
                return 1;
            }
            catch (IOException exception)
            {
                Console.Error.WriteLine(exception.Message);
                return 1;
            }
            finally
            {
                Console.CancelKeyPress -= handler;
            }

            break;
        }

    case "import":
        {
            string filePath = args.Length > 1
                ? args[1]
                : Path.Combine(
                    outputDirectory,
                    "bookings.csv"
                );

            var result = csvImporter.ImportBookings(filePath);

            Console.WriteLine("===== CSV IMPORT RESULT =====");

            Console.WriteLine(
                $"Valid Records: {result.Bookings.Count}"
            );

            Console.WriteLine(
                $"Invalid Records: {result.Errors.Count}"
            );

            foreach (string error in result.Errors)
            {
                Console.WriteLine(error);
            }

            if (result.Errors.Count > 0)
            {
                return 1;
            }

            break;
        }

    case "summary":
        {
            var result = generator.Generate();

            summaryService.PrintSummary(
                result.Lots,
                result.Bookings
            );

            break;
        }

    case "help":
        {
            PrintHelp();
            break;
        }

    default:
        {
            Console.WriteLine(
                $"Unknown command: {command}"
            );

            PrintHelp();

            return 1;
        }
}

return 0;

// Find repository root

static string FindRepositoryRoot()
{
    DirectoryInfo? directory =
        new DirectoryInfo(AppContext.BaseDirectory);

    while (directory != null)
    {
        if (File.Exists(
            Path.Combine(directory.FullName, "ParkEasy.sln")))
        {
            return directory.FullName;
        }

        directory = directory.Parent;
    }

    return Directory.GetCurrentDirectory();
}

// Display available commands

static void PrintHelp()
{
    Console.WriteLine("===== PARKEASY DATA GENERATOR =====");
    Console.WriteLine();

    Console.WriteLine("Available commands:");

    Console.WriteLine(
        "seed      - Seed Lots, Levels, Slots, and Vehicles into SQL Server"
    );

    Console.WriteLine(
        "generate  - Generate parking history and CSV files"
    );

    Console.WriteLine(
        "simulate  - Stream and replay existing sensor CSV events"
    );

    Console.WriteLine(
        "import    - Import and validate booking CSV"
    );

    Console.WriteLine(
        "summary   - Display parking statistics"
    );

    Console.WriteLine(
        "help      - Display available commands"
    );

    Console.WriteLine();
    Console.WriteLine("Generate options:");

    Console.WriteLine(
        "--seed <number>     Override the configured random seed"
    );

    Console.WriteLine(
        "--out <directory>   Override the output directory"
    );

    Console.WriteLine();
    Console.WriteLine("Examples:");

    Console.WriteLine("seed");

    Console.WriteLine(
        "generate --seed 42 --out data/generated"
    );

    Console.WriteLine(
        "generate --seed 43 --out data/generated"
    );

    Console.WriteLine(
        "import data/generated/bookings.csv"
    );

    Console.WriteLine("simulate");
    Console.WriteLine("summary");
}
