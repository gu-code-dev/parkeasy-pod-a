using System.Globalization;
using System.Runtime.CompilerServices;

using ParkEasy.DataGen.Models;

namespace ParkEasy.DataGen;

public class SensorSimulator
{
    public async IAsyncEnumerable<SensorEvent> Simulate(
        string path,
        [EnumeratorCancellation] CancellationToken cancellationToken = default)
    {
        DateTime? previousTime = null;

        using var reader = new StreamReader(path);

        await reader.ReadLineAsync(cancellationToken);

        while (await reader.ReadLineAsync(cancellationToken) is string line)
        {
            string[] fields = line.Split(',');

            var sensorEvent = new SensorEvent(
                int.Parse(fields[0]),
                int.Parse(fields[1]),
                DateTime.ParseExact(
                    fields[2],
                    "yyyy-MM-dd HH:mm:ss",
                    CultureInfo.InvariantCulture),
                bool.Parse(fields[3])
            );

            if (previousTime.HasValue)
            {
                TimeSpan delay =
                    sensorEvent.Timestamp - previousTime.Value;

                if (delay > TimeSpan.Zero)
                {
                    await Task.Delay(delay, cancellationToken);
                }
            }

            previousTime = sensorEvent.Timestamp;

            yield return sensorEvent;
        }
    }
}