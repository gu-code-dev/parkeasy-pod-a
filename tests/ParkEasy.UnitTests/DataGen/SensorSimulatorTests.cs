using Microsoft.Extensions.Options;

using ParkEasy.DataGen.Configuration;
using ParkEasy.DataGen.Models;
using ParkEasy.DataGen.Services;

namespace ParkEasy.UnitTests.DataGen;

public sealed class SensorSimulatorTests
{
    private static SensorSimulator CreateSimulator()
    {
        return new SensorSimulator(
            Options.Create(new DataGenOptions
            {
                SensorReplaySpeed = 3600
            }));
    }

    [Fact]
    public async Task ReplayAsync_ShouldReturnAllEvents()
    {
        var simulator = CreateSimulator();

        var timestamp = new DateTime(2025, 1, 1);
        var lotId = Guid.NewGuid();
        var slotId = Guid.NewGuid();

        var events = new List<SensorEvent>
        {
            new(
                Guid.NewGuid(),
                lotId,
                slotId,
                timestamp,
                true),

            new(
                Guid.NewGuid(),
                lotId,
                slotId,
                timestamp.AddSeconds(1),
                false)
        };

        var replayed = new List<SensorEvent>();

        await foreach (var sensor in
            simulator.ReplayAsync(events))
        {
            replayed.Add(sensor);
        }

        Assert.Equal(2, replayed.Count);
        Assert.Equal(events.ToArray(), replayed.ToArray());
    }

    [Fact]
    public async Task ReplayAsync_ShouldReturnEventsInOrder()
    {
        var simulator = CreateSimulator();

        var timestamp = new DateTime(2025, 1, 1);
        var lotId = Guid.NewGuid();
        var slotId = Guid.NewGuid();

        var events = new List<SensorEvent>
        {
            new(
                Guid.NewGuid(),
                lotId,
                slotId,
                timestamp.AddSeconds(2),
                false),

            new(
                Guid.NewGuid(),
                lotId,
                slotId,
                timestamp,
                true)
        };

        var replayed = new List<SensorEvent>();

        await foreach (var sensor in
            simulator.ReplayAsync(events))
        {
            replayed.Add(sensor);
        }

        Assert.Equal(2, replayed.Count);

        Assert.True(
            replayed[0].Timestamp <
            replayed[1].Timestamp);
    }

    [Fact]
    public async Task ReplayAsync_ShouldSupportCancellation()
    {
        var simulator = CreateSimulator();

        using var cancellation =
            new CancellationTokenSource();

        cancellation.Cancel();

        var events = new List<SensorEvent>
        {
            new(
                Guid.NewGuid(),
                Guid.NewGuid(),
                Guid.NewGuid(),
                new DateTime(2025, 1, 1),
                true)
        };

        await Assert.ThrowsAnyAsync<OperationCanceledException>(
            async () =>
            {
                await foreach (var sensor in
                    simulator.ReplayAsync(
                        events,
                        cancellation.Token))
                {
                    _ = sensor;
                }
            });
    }

    [Fact]
    public async Task ReplayAsync_ShouldHandleEmptyEvents()
    {
        var simulator = CreateSimulator();

        var replayed = new List<SensorEvent>();

        await foreach (var sensor in
            simulator.ReplayAsync(
                Array.Empty<SensorEvent>()))
        {
            replayed.Add(sensor);
        }

        Assert.Empty(replayed);
    }
}