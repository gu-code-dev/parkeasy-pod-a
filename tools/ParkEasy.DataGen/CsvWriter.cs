using System.Globalization;

using ParkEasy.DataGen.Models;

namespace ParkEasy.DataGen;

public static class CsvWriter
{
    public static void WriteBookings(
        string path, IEnumerable<BookingRecord> bookings)
    {
        using var writer = new StreamWriter(path);

        writer.WriteLine(
            "BookingId,LotId,SlotId,VehicleType,EntryTime,ExitTime,IsFestival,IsRainy");

        foreach (var booking in bookings)
        {
            writer.WriteLine(FormattableString.Invariant(
                $"{booking.BookingId},{booking.LotId},{booking.SlotId},{booking.VehicleType},{booking.EntryTime:yyyy-MM-dd HH:mm:ss},{booking.ExitTime:yyyy-MM-dd HH:mm:ss},{booking.IsFestival},{booking.IsRainy}"));
        }
    }

    public static void WriteSensorEvents(
        string path, IEnumerable<BookingRecord> bookings)
    {
        using var writer = new StreamWriter(path);

        writer.WriteLine("LotId,SlotId,Timestamp,IsOccupied");

        var pending = new PriorityQueue<SensorEvent, (DateTime, int, int, int)>();

        foreach (var booking in bookings)
        {
            while (pending.TryPeek(out var next, out _) &&
                   next.Timestamp <= booking.EntryTime)
            {
                WriteEvent(writer, pending.Dequeue());
            }

            foreach (var sensorEvent in SensorEventGenerator.Generate(
                new[] { booking }))
            {
                if (sensorEvent.IsOccupied)
                {
                    WriteEvent(writer, sensorEvent);
                }
                else
                {
                    pending.Enqueue(sensorEvent,
                        (sensorEvent.Timestamp, sensorEvent.LotId,
                         sensorEvent.SlotId, 0));
                }
            }
        }

        while (pending.Count > 0)
        {
            WriteEvent(writer, pending.Dequeue());
        }
    }

    private static void WriteEvent(
        StreamWriter writer, SensorEvent sensorEvent)
    {
        writer.WriteLine(FormattableString.Invariant(
            $"{sensorEvent.LotId},{sensorEvent.SlotId},{sensorEvent.Timestamp:yyyy-MM-dd HH:mm:ss},{sensorEvent.IsOccupied}"));
    }
}