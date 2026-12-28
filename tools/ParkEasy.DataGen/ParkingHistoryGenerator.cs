using Microsoft.Extensions.Options;

using ParkEasy.DataGen.Models;

namespace ParkEasy.DataGen;

public class ParkingHistoryGenerator
{
    private readonly DataGenOptions options;

    public ParkingHistoryGenerator(IOptions<DataGenOptions> config)
    {
        options = config.Value;
    }

    public IEnumerable<BookingRecord> Generate(int seed)
    {
        var rng = new Random(seed);
        int bookingId = 1;

        DateTime start = options.StartDate;
        DateTime end = start.AddMonths(options.Months);

        var slotAvailability = new Dictionary<int, DateTime[]>();

        foreach (var lot in options.Lots)
        {
            slotAvailability[lot.Id] = new DateTime[lot.Capacity];
        }

        for (DateTime day = start; day < end; day = day.AddDays(1))
        {
            bool isFestival = ParkingDemandRules.IsFestivalDay(day);

            bool isRainy = ParkingDemandRules.IsRainyDay(
                rng, options.RainProbability);

            for (int hour = 0; hour < 24; hour++)
            {
                DateTime time = day.AddHours(hour);

                foreach (var lot in options.Lots)
                {
                    double demand = ParkingDemandRules
                        .GetHourlyDemand(lot.Type, time);

                    foreach (string vehicleType in new[] { "Car", "TwoWheeler" })
                    {
                        double adjusted = ParkingDemandRules.GetAdjustedDemand(
                            demand, vehicleType, isFestival, isRainy, options);

                        double ratio = vehicleType == "Car" ? 0.75 : 0.25;

                        int count = (int)Math.Round(
                            lot.Capacity * adjusted * ratio * 0.30
                            * (0.95 + rng.NextDouble() * 0.10));

                        for (int i = 0; i < count; i++)
                        {
                            DateTime entry = time;

                            int slot = Array.FindIndex(
                                slotAvailability[lot.Id],
                                available => available <= entry);

                            if (slot == -1)
                                break;

                            int duration = GetStayDuration(lot.Type, rng);

                            DateTime exit = entry.AddMinutes(duration);

                            slotAvailability[lot.Id][slot] = exit;

                            yield return new BookingRecord(
                                bookingId++,
                                lot.Id,
                                slot + 1,
                                vehicleType,
                                entry,
                                exit,
                                isFestival,
                                isRainy
                            );
                        }
                    }
                }
            }
        }
    }

    private static int GetStayDuration(string lotType, Random rng)
    {
        return lotType switch
        {
            "Office" => rng.Next(360, 541),
            "Mall" => rng.Next(60, 241),
            "Residential" => rng.Next(240, 721),
            _ => rng.Next(60, 181)
        };
    }
}