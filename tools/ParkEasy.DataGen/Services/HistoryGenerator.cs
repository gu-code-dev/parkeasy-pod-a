using Microsoft.Extensions.Options;

using ParkEasy.DataGen.Configuration;
using ParkEasy.DataGen.Models;

namespace ParkEasy.DataGen.Services;

public sealed class HistoryGenerator
{
    private readonly DataGenOptions _options;

    private const double CarShare = 0.75;
    private const double TwoWheelerShare = 0.25;
    private const double FestivalCarMultiplier = 1.30;
    private const double RainTwoWheelerMultiplier = 0.50;

    public HistoryGenerator(IOptions<DataGenOptions> options)
    {
        _options = options.Value;
    }

    public (
        List<ParkingLotData> Lots,
        List<ParkingBooking> Bookings,
        List<SensorEvent> SensorEvents
    ) Generate()
    {
        var random = new Random(_options.Seed);

        var lots = new List<ParkingLotData>();
        var bookings = new List<ParkingBooking>();
        var sensorEvents = new List<SensorEvent>();

        string[] lotTypes =
        [
            "Office",
            "Mall",
            "Residential"
        ];

        DateTime startDate = _options.StartDate.Date;
        DateTime endDate = startDate.AddMonths(_options.Months);

        // Create parking lots

        for (int i = 0; i < _options.LotCount; i++)
        {
            string type = lotTypes[i % lotTypes.Length];

            lots.Add(new ParkingLotData(
                CreateGuid(random),
                $"{type} Parking {i + 1}",
                type,
                _options.SlotsPerLot
            ));
        }

        // Create parking slots

        var slotsByLot = lots.ToDictionary(
            lot => lot.Id,
            lot => Enumerable.Range(0, lot.Capacity)
                .Select(_ => CreateGuid(random))
                .ToArray()
        );

        // Track slot availability

        var availableFrom = slotsByLot.Values
            .SelectMany(slots => slots)
            .ToDictionary(slotId => slotId, _ => startDate);

        // Generate parking history

        for (
            DateTime date = startDate;
            date < endDate;
            date = date.AddDays(1)
        )
        {
            bool isWeekend =
                date.DayOfWeek == DayOfWeek.Saturday ||
                date.DayOfWeek == DayOfWeek.Sunday;

            bool isSaturday =
                date.DayOfWeek == DayOfWeek.Saturday;

            bool isFestival = IsFestival(date);

            bool isRainy =
                random.NextDouble() <
                (date.Month is >= 6 and <= 9 ? 0.35 : 0.05);

            for (int hour = 0; hour < 24; hour++)
            {
                DateTime entryTime = date.AddHours(hour);

                foreach (var lot in lots)
                {
                    double demand = GetDemand(
                        lot.Type,
                        hour,
                        isWeekend,
                        isSaturday
                    );

                    // Calculate separate vehicle demand

                    double carDemand = demand * CarShare;

                    double twoWheelerDemand =
                        demand * TwoWheelerShare;

                    // Festival days increase car demand by 30%

                    if (isFestival)
                    {
                        carDemand *= FestivalCarMultiplier;
                    }

                    // Rain reduces two-wheeler demand by 50%

                    if (isRainy)
                    {
                        twoWheelerDemand *=
                            RainTwoWheelerMultiplier;
                    }

                    double totalDemand =
                        carDemand + twoWheelerDemand;

                    double bookingProbability =
                        Math.Clamp(totalDemand, 0.0, 1.0);

                    foreach (Guid slotId in slotsByLot[lot.Id])
                    {
                        // Prevent overlapping bookings

                        if (availableFrom[slotId] > entryTime)
                        {
                            continue;
                        }

                        if (random.NextDouble() >= bookingProbability)
                        {
                            continue;
                        }

                        int duration = GetDuration(
                            random,
                            lot.Type
                        );

                        DateTime exitTime =
                            entryTime.AddMinutes(duration);

                        if (exitTime > endDate)
                        {
                            exitTime = endDate;
                        }

                        // Select vehicle using adjusted demand

                        double carProbability =
                            carDemand / totalDemand;

                        string vehicleType =
                            random.NextDouble() < carProbability
                                ? "Car"
                                : "TwoWheeler";

                        string vehicleNumber =
                            $"SIM-{bookings.Count + 1:D8}";

                        var booking = new ParkingBooking(
                            CreateGuid(random),
                            lot.Id,
                            slotId,
                            vehicleNumber,
                            vehicleType,
                            entryTime,
                            exitTime,
                            isFestival,
                            isRainy
                        );

                        bookings.Add(booking);

                        availableFrom[slotId] = exitTime;

                        // Vehicle entry sensor event

                        sensorEvents.Add(new SensorEvent(
                            CreateGuid(random),
                            lot.Id,
                            slotId,
                            entryTime,
                            true
                        ));

                        // Vehicle exit sensor event

                        sensorEvents.Add(new SensorEvent(
                            CreateGuid(random),
                            lot.Id,
                            slotId,
                            exitTime,
                            false
                        ));
                    }
                }
            }
        }

        // Sort bookings chronologically

        bookings = bookings
            .OrderBy(booking => booking.EntryTime)
            .ThenBy(booking => booking.BookingId)
            .ToList();

        // Process exits before entries at the same timestamp

        sensorEvents = sensorEvents
            .OrderBy(sensor => sensor.Timestamp)
            .ThenBy(sensor => sensor.IsOccupied)
            .ThenBy(sensor => sensor.EventId)
            .ToList();

        return (lots, bookings, sensorEvents);
    }

    // Generate deterministic IDs

    private static Guid CreateGuid(Random random)
    {
        byte[] bytes = new byte[16];

        random.NextBytes(bytes);

        return new Guid(bytes);
    }

    // Simulated Diwali week for the 2025 dataset

    private static bool IsFestival(DateTime date)
    {
        return date.Year == 2025 &&
               date.Month == 10 &&
               date.Day is >= 17 and <= 23;
    }

    // Generate parking duration

    private static int GetDuration(
        Random random,
        string lotType
    )
    {
        return lotType switch
        {
            "Office" => random.Next(240, 541),

            "Mall" => random.Next(60, 241),

            "Residential" => random.Next(180, 721),

            _ => random.Next(30, 181)
        };
    }

    // Generate realistic parking demand

    private static double GetDemand(
        string lotType,
        int hour,
        bool isWeekend,
        bool isSaturday
    )
    {
        double demand = lotType switch
        {
            // Office parking - weekday peak at 10 AM

            "Office" when !isWeekend &&
                hour == 10 => 0.80,

            "Office" when !isWeekend &&
                hour == 8 => 0.15,

            "Office" when !isWeekend &&
                hour == 9 => 0.25,

            "Office" when !isWeekend &&
                hour == 11 => 0.35,

            "Office" when !isWeekend &&
                hour is >= 12 and <= 17 => 0.20,

            "Office" => 0.02,

            // Mall parking - Saturday evening peak

            "Mall" when isSaturday &&
                hour == 18 => 0.80,

            "Mall" when isSaturday &&
                hour is >= 19 and <= 21 => 0.65,

            "Mall" when isSaturday &&
                hour is >= 12 and <= 17 => 0.20,

            "Mall" when isSaturday &&
                hour is >= 10 and <= 11 => 0.15,

            "Mall" when isWeekend &&
                hour is >= 12 and <= 21 => 0.65,

            "Mall" when hour is >= 16 and <= 21 => 0.55,

            "Mall" when hour is >= 10 and <= 21 => 0.25,

            "Mall" => 0.02,

            // Residential parking - evening and overnight

            "Residential" when
                hour is >= 18 or <= 7 => 0.60,

            "Residential" => 0.10,

            _ => 0.10
        };

        return Math.Clamp(demand, 0.0, 1.0);
    }
}