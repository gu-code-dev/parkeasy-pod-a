using Microsoft.Extensions.Options;

using ParkEasy.DataGen.Configuration;
using ParkEasy.DataGen.Models;
using ParkEasy.DataGen.Services;

namespace ParkEasy.UnitTests.DataGen;

public sealed class SensorStreamingTests : IDisposable
{
    private readonly string _filePath;

    private const string Header =
        "EventId,LotId,SlotId,Timestamp,IsOccupied";

    public SensorStreamingTests()
    {
        _filePath = Path.GetTempFileName();
    }

    private static string CreateRow(
        DateTime timestamp,
        bool isOccupied)
    {
        return $"{Guid.NewGuid()}," +
               $"{Guid.NewGuid()}," +
               $"{Guid.NewGuid()}," +
               $"{timestamp:O}," +
               $"{isOccupied}";
    }

    [Fact]
    public void ReadSensorEvents_ShouldReadValidEvents()
    {
        var timestamp = new DateTime(2025, 1, 1);

        File.WriteAllLines(_filePath,
        [
            Header,
            CreateRow(timestamp, true),
            CreateRow(timestamp.AddMinutes(5), false)
        ]);

        var importer = new CsvImporter();

        var events = importer
            .ReadSensorEvents(_filePath)
            .ToList();

        Assert.Equal(2, events.Count);
        Assert.True(events[0].IsOccupied);
        Assert.False(events[1].IsOccupied);
    }

    [Fact]
    public void ReadSensorEvents_ShouldRejectInvalidHeader()
    {
        File.WriteAllText(_filePath, "InvalidHeader");

        var importer = new CsvImporter();

        Assert.Throws<InvalidDataException>(() =>
        {
            importer.ReadSensorEvents(_filePath).ToList();
        });
    }

    [Fact]
    public void ReadSensorEvents_ShouldRejectInvalidRecord()
    {
        File.WriteAllLines(_filePath,
        [
            Header,
            "invalid,invalid,invalid"
        ]);

        var importer = new CsvImporter();

        Assert.Throws<InvalidDataException>(() =>
        {
            importer.ReadSensorEvents(_filePath).ToList();
        });
    }

    [Fact]
    public void ReadSensorEvents_ShouldRejectUnsortedEvents()
    {
        var timestamp = new DateTime(2025, 1, 1);

        File.WriteAllLines(_filePath,
        [
            Header,
            CreateRow(timestamp.AddMinutes(10), true),
            CreateRow(timestamp, false)
        ]);

        var importer = new CsvImporter();

        Assert.Throws<InvalidDataException>(() =>
        {
            importer.ReadSensorEvents(_filePath).ToList();
        });
    }

    [Fact]
    public void ReadSensorEvents_ShouldReadLazily()
    {
        File.WriteAllLines(_filePath,
        [
            Header,
            CreateRow(new DateTime(2025, 1, 1), true),
            "invalid,invalid,invalid"
        ]);

        var importer = new CsvImporter();

        var firstEvent = importer
            .ReadSensorEvents(_filePath)
            .First();

        Assert.True(firstEvent.IsOccupied);
    }

    [Fact]
    public async Task ReplayAsync_ShouldStreamCsvEvents()
    {
        var timestamp = new DateTime(2025, 1, 1);

        File.WriteAllLines(_filePath,
        [
            Header,
            CreateRow(timestamp, true),
            CreateRow(timestamp.AddSeconds(1), false)
        ]);

        var importer = new CsvImporter();

        var simulator = new SensorSimulator(
            Options.Create(new DataGenOptions
            {
                SensorReplaySpeed = 3600
            }));

        var replayed = new List<SensorEvent>();

        await foreach (var sensor in simulator.ReplayAsync(
            importer.ReadSensorEvents(_filePath),
            alreadySorted: true))
        {
            replayed.Add(sensor);
        }

        Assert.Equal(2, replayed.Count);
        Assert.True(replayed[0].IsOccupied);
        Assert.False(replayed[1].IsOccupied);
    }

    public void Dispose()
    {
        File.Delete(_filePath);
    }
}