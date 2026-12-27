using System.Diagnostics;
using System.Runtime.CompilerServices;

using Microsoft.Extensions.Options;

using ParkEasy.DataGen.Configuration;
using ParkEasy.DataGen.Models;

namespace ParkEasy.DataGen.Services;

public sealed class SensorSimulator
{
    private readonly DataGenOptions _options;

    public SensorSimulator(IOptions<DataGenOptions> options)
    {
        _options = options.Value;
    }

    public async IAsyncEnumerable<SensorEvent> ReplayAsync(
        IEnumerable<SensorEvent> sensorEvents,
        [EnumeratorCancellation]
        CancellationToken cancellationToken = default,
        bool alreadySorted = false)
    {
        // Avoid sorting when events are already chronological.

        var orderedEvents = alreadySorted
            ? sensorEvents
            : sensorEvents
                .OrderBy(sensor => sensor.Timestamp)
                .ThenBy(sensor => sensor.IsOccupied)
                .ThenBy(sensor => sensor.EventId);

        double replaySpeed = _options.SensorReplaySpeed;

        if (!double.IsFinite(replaySpeed) || replaySpeed <= 0)
        {
            throw new InvalidOperationException(
                "Sensor replay speed must be greater than zero."
            );
        }

        DateTime? firstTimestamp = null;

        var stopwatch = new Stopwatch();

        cancellationToken.ThrowIfCancellationRequested();

        foreach (var sensor in orderedEvents)
        {
            cancellationToken.ThrowIfCancellationRequested();

            if (firstTimestamp == null)
            {
                firstTimestamp = sensor.Timestamp;
                stopwatch.Start();
            }

            // Calculate elapsed historical time.

            TimeSpan historicalElapsed =
                sensor.Timestamp - firstTimestamp.Value;

            // Apply configurable replay speed.

            TimeSpan targetElapsed = TimeSpan.FromMilliseconds(
                historicalElapsed.TotalMilliseconds / replaySpeed
            );

            // Account for time already spent processing events.

            TimeSpan remainingDelay =
                targetElapsed - stopwatch.Elapsed;

            while (remainingDelay > TimeSpan.Zero)
            {
                // Limit individual delays to one minute.

                TimeSpan delay = remainingDelay >
                    TimeSpan.FromMinutes(1)
                        ? TimeSpan.FromMinutes(1)
                        : remainingDelay;

                await Task.Delay(
                    delay,
                    cancellationToken
                );

                remainingDelay =
                    targetElapsed - stopwatch.Elapsed;
            }

            cancellationToken.ThrowIfCancellationRequested();

            yield return sensor;
        }
    }

    public async Task SimulateAsync(
        IEnumerable<SensorEvent> sensorEvents,
        CancellationToken cancellationToken = default,
        bool alreadySorted = false)
    {
        Console.WriteLine("Sensor simulation started.");

        Console.WriteLine(
            $"Replay speed: {_options.SensorReplaySpeed}x"
        );

        Console.WriteLine("Press Ctrl+C to stop.");
        Console.WriteLine();

        int occupiedEvents = 0;
        int availableEvents = 0;

        try
        {
            await foreach (var sensor in ReplayAsync(
                sensorEvents,
                cancellationToken,
                alreadySorted))
            {
                string status = sensor.IsOccupied
                    ? "OCCUPIED"
                    : "AVAILABLE";

                if (sensor.IsOccupied)
                {
                    occupiedEvents++;
                }
                else
                {
                    availableEvents++;
                }

                Console.WriteLine(
                    $"[{sensor.Timestamp:yyyy-MM-dd HH:mm:ss}] " +
                    $"Lot: {sensor.LotId} | " +
                    $"Slot: {sensor.SlotId} | " +
                    $"Status: {status}"
                );
            }

            Console.WriteLine("Sensor simulation completed.");
        }
        catch (OperationCanceledException)
            when (cancellationToken.IsCancellationRequested)
        {
            Console.WriteLine();
            Console.WriteLine("Sensor simulation stopped.");
        }

        Console.WriteLine();
        Console.WriteLine("===== SENSOR SIMULATION SUMMARY =====");

        Console.WriteLine(
            $"Occupied Events: {occupiedEvents}"
        );

        Console.WriteLine(
            $"Available Events: {availableEvents}"
        );

        Console.WriteLine(
            $"Total Replayed Events: " +
            $"{occupiedEvents + availableEvents}"
        );
    }
}