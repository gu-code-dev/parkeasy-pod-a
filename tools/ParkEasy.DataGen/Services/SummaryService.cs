using ParkEasy.DataGen.Models;

namespace ParkEasy.DataGen.Services;

public sealed class SummaryService
{
    public void PrintSummary(
        IEnumerable<ParkingLotData> lots,
        IEnumerable<ParkingBooking> bookings)
    {
        var lotList = lots.ToList();
        var bookingList = bookings.ToList();

        Console.WriteLine();
        Console.WriteLine("===== PARKING HISTORY SUMMARY =====");

        Console.WriteLine($"Total Lots: {lotList.Count}");

        Console.WriteLine(
            $"Total Capacity: {lotList.Sum(l => l.Capacity)}"
        );

        Console.WriteLine(
            $"Total Bookings: {bookingList.Count}"
        );

        Console.WriteLine(
            $"Average Duration: " +
            $"{bookingList.Select(b => b.DurationMinutes).DefaultIfEmpty(0).Average():F2} minutes"
        );

        Console.WriteLine(
            $"Festival Bookings: {bookingList.Count(b => b.IsFestival)}"
        );

        Console.WriteLine(
            $"Rainy Day Bookings: {bookingList.Count(b => b.IsRainy)}"
        );

        Console.WriteLine();
        Console.WriteLine("===== BOOKINGS BY PARKING LOT =====");

        var lotSummary = lotList.GroupJoin(
            bookingList,
            lot => lot.Id,
            booking => booking.LotId,
            (lot, records) => new
            {
                lot.Name,
                Bookings = records.Count()
            }
        );

        foreach (var item in lotSummary)
        {
            Console.WriteLine(
                $"{item.Name}: {item.Bookings}"
            );
        }

        if (bookingList.Count == 0 || lotList.Count == 0)
        {
            Console.WriteLine("No occupancy data available.");
            return;
        }

        DateTime startDate =
            bookingList.Min(b => b.EntryTime).Date;

        DateTime endDate =
            bookingList.Max(b => b.ExitTime);

        int days = Math.Max(
            1,
            (int)Math.Ceiling(
                (endDate - startDate).TotalDays
            )
        );

        // Combined occupancy of all parking lots.

        PrintHourlyOccupancy(
            "ALL PARKING LOTS",
            lotList.Sum(l => l.Capacity),
            bookingList,
            days
        );

        // Individual parking lot occupancy.

        var bookingsByLot = bookingList
            .ToLookup(b => b.LotId);

        foreach (var lot in lotList)
        {
            PrintHourlyOccupancy(
                $"{lot.Name} ({lot.Type})",
                lot.Capacity,
                bookingsByLot[lot.Id],
                days
            );
        }

        PrintDemandPeaks(lotList, bookingList);
    }

    private static void PrintHourlyOccupancy(
        string title,
        int capacity,
        IEnumerable<ParkingBooking> bookings,
        int days)
    {
        Console.WriteLine();

        Console.WriteLine(
            $"===== HOURLY OCCUPANCY: {title} ====="
        );

        if (capacity <= 0 || days <= 0)
        {
            Console.WriteLine("No data available.");
            return;
        }

        double[] occupiedMinutes = new double[24];

        foreach (var booking in bookings)
        {
            DateTime current = booking.EntryTime;

            while (current < booking.ExitTime)
            {
                DateTime nextHour = current.Date
                    .AddHours(current.Hour + 1);

                DateTime segmentEnd =
                    nextHour < booking.ExitTime
                        ? nextHour
                        : booking.ExitTime;

                occupiedMinutes[current.Hour] +=
                    (segmentEnd - current).TotalMinutes;

                current = segmentEnd;
            }
        }

        double[] percentages = occupiedMinutes
            .Select(minutes =>
                minutes / (capacity * (double)days * 60) * 100)
            .ToArray();

        for (int hour = 0; hour < 24; hour++)
        {
            double percentage = percentages[hour];

            int barLength = (int)Math.Round(
                percentage / 2
            );

            string bar = new string(
                '#',
                Math.Clamp(barLength, 0, 50)
            );

            Console.WriteLine(
                $"{hour:D2}:00 | {bar,-50} {percentage:F2}%"
            );
        }

        double peakOccupancy = percentages.Max();

        if (peakOccupancy == 0)
        {
            Console.WriteLine("No occupied periods.");
            return;
        }

        int peakHour = Array.IndexOf(
            percentages,
            peakOccupancy
        );

        Console.WriteLine();

        Console.WriteLine(
            $"Peak Hour: {peakHour:D2}:00"
        );

        Console.WriteLine(
            $"Peak Occupancy: {peakOccupancy:F2}%"
        );
    }

    private static void PrintDemandPeaks(
        IEnumerable<ParkingLotData> lots,
        IEnumerable<ParkingBooking> bookings)
    {
        Console.WriteLine();
        Console.WriteLine("===== BOOKING ARRIVAL DEMAND PEAKS =====");

        var bookingsByLot = bookings
            .ToLookup(b => b.LotId);

        foreach (var lot in lots)
        {
            IEnumerable<ParkingBooking> records =
                bookingsByLot[lot.Id];

            if (lot.Type == "Office")
            {
                records = records.Where(b =>
                    b.EntryTime.DayOfWeek != DayOfWeek.Saturday &&
                    b.EntryTime.DayOfWeek != DayOfWeek.Sunday);
            }
            else if (lot.Type == "Mall")
            {
                records = records.Where(b =>
                    b.EntryTime.DayOfWeek == DayOfWeek.Saturday);
            }

            var peak = records
                .GroupBy(b => b.EntryTime.Hour)
                .Select(group => new
                {
                    Hour = group.Key,
                    Count = group.Count()
                })
                .OrderByDescending(group => group.Count)
                .ThenBy(group => group.Hour)
                .FirstOrDefault();

            if (peak == null)
            {
                Console.WriteLine($"{lot.Name}: No bookings");
                continue;
            }

            string period = lot.Type switch
            {
                "Office" => "Weekdays",
                "Mall" => "Saturdays",
                _ => "All days"
            };

            Console.WriteLine(
                $"{lot.Name} ({period}): " +
                $"{peak.Hour:D2}:00 | " +
                $"{peak.Count} arrivals"
            );
        }
    }
}