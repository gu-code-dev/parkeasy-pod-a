using Microsoft.Extensions.Options;

using ParkEasy.DataGen.Configuration;
using ParkEasy.DataGen.Services;

namespace ParkEasy.UnitTests.DataGen;

public sealed class CsvTests : IDisposable
{
    private readonly string _outputDirectory;

    public CsvTests()
    {
        _outputDirectory = Path.Combine(
            Path.GetTempPath(),
            "ParkEasyTests",
            Guid.NewGuid().ToString());

        Directory.CreateDirectory(_outputDirectory);
    }

    private static HistoryGenerator CreateGenerator()
    {
        return new HistoryGenerator(
            Options.Create(new DataGenOptions
            {
                Seed = 42,
                Months = 1,
                LotCount = 3,
                SlotsPerLot = 5,
                StartDate = new DateTime(2025, 1, 1)
            }));
    }

    [Fact]
    public void Write_ShouldCreateAllCsvFiles()
    {
        var result = CreateGenerator().Generate();

        var writer = new CsvWriter();

        writer.Write(
            _outputDirectory,
            result.Lots,
            result.Bookings,
            result.SensorEvents);

        Assert.True(File.Exists(
            Path.Combine(_outputDirectory, "lots.csv")));

        Assert.True(File.Exists(
            Path.Combine(_outputDirectory, "bookings.csv")));

        Assert.True(File.Exists(
            Path.Combine(_outputDirectory, "sensor_events.csv")));
    }

    [Fact]
    public void Import_ShouldReadValidBookings()
    {
        var generated = CreateGenerator().Generate();

        var writer = new CsvWriter();

        writer.Write(
            _outputDirectory,
            generated.Lots,
            generated.Bookings,
            generated.SensorEvents);

        var importer = new CsvImporter();

        var result = importer.ImportBookings(
            Path.Combine(_outputDirectory, "bookings.csv"));

        Assert.Empty(result.Errors);

        Assert.Equal(
            generated.Bookings.Count,
            result.Bookings.Count);

        Assert.Equal(
            generated.Bookings.ToArray(),
            result.Bookings.ToArray());
    }

    [Fact]
    public void Import_ShouldRejectInvalidBooking()
    {
        var generated = CreateGenerator().Generate();

        var writer = new CsvWriter();

        writer.Write(
            _outputDirectory,
            generated.Lots,
            generated.Bookings,
            generated.SensorEvents);

        string filePath = Path.Combine(
            _outputDirectory, "bookings.csv");

        File.AppendAllText(
            filePath,
            "invalid,invalid,invalid" +
            Environment.NewLine);

        var importer = new CsvImporter();

        var result = importer.ImportBookings(filePath);

        Assert.Single(result.Errors);

        Assert.Equal(
            generated.Bookings.Count,
            result.Bookings.Count);
    }

    [Fact]
    public void Import_ShouldRejectDuplicateBooking()
    {
        var generated = CreateGenerator().Generate();

        var writer = new CsvWriter();

        writer.Write(
            _outputDirectory,
            generated.Lots,
            generated.Bookings,
            generated.SensorEvents);

        string filePath = Path.Combine(
            _outputDirectory, "bookings.csv");

        string duplicateRow = File.ReadLines(filePath)
            .Skip(1)
            .First();

        File.AppendAllText(
            filePath,
            duplicateRow + Environment.NewLine);

        var importer = new CsvImporter();

        var result = importer.ImportBookings(filePath);

        Assert.Single(result.Errors);

        Assert.Equal(
            generated.Bookings.Count,
            result.Bookings.Count);
    }

    public void Dispose()
    {
        if (Directory.Exists(_outputDirectory))
        {
            Directory.Delete(_outputDirectory, true);
        }
    }
}