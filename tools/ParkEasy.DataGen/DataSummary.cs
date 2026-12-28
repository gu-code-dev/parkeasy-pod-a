using ParkEasy.DataGen.Models;

namespace ParkEasy.DataGen;

public static class DataSummary
{
    private class LotSummary
    {
        public int TotalBookings { get; set; }
        public int Cars { get; set; }
        public int TwoWheelers { get; set; }
        public double TotalMinutes { get; set; }
    }

    public static void PrintBookings(
        IEnumerable<BookingRecord> bookings)
    {
        var summary = new Dictionary<int, LotSummary>();

        foreach (var booking in bookings)
        {
            if (!summary.ContainsKey(booking.LotId))
                summary[booking.LotId] = new LotSummary();

            var lot = summary[booking.LotId];

            lot.TotalBookings++;

            if (booking.VehicleType == "Car")
                lot.Cars++;
            else
                lot.TwoWheelers++;

            lot.TotalMinutes +=
                (booking.ExitTime - booking.EntryTime).TotalMinutes;
        }

        Console.WriteLine("\n--- Parking History Summary ---");

        Console.WriteLine(
            $"Total bookings: {summary.Values.Sum(x => x.TotalBookings)}");

        Console.WriteLine(
            $"Total cars: {summary.Values.Sum(x => x.Cars)}");

        Console.WriteLine(
            $"Total two-wheelers: {summary.Values.Sum(x => x.TwoWheelers)}");

        foreach (var item in summary.OrderBy(x => x.Key))
        {
            var lot = item.Value;

            Console.WriteLine($"\nLot {item.Key}");
            Console.WriteLine($"Bookings: {lot.TotalBookings}");
            Console.WriteLine($"Cars: {lot.Cars}");
            Console.WriteLine($"Two-wheelers: {lot.TwoWheelers}");
            Console.WriteLine(
                $"Average stay: {lot.TotalMinutes / lot.TotalBookings:F2} minutes");
        }
    }
}