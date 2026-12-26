using System.Globalization;

using ParkEasy.DataGen.Models;

namespace ParkEasy.DataGen.Services;

public sealed class CsvWriter
{
    public void Write(
        string outputDirectory,
        IEnumerable<ParkingLotData> lots,
        IEnumerable<ParkingBooking> bookings,
        IEnumerable<SensorEvent> sensorEvents)
    {
        Directory.CreateDirectory(outputDirectory);

        WriteLots(
            Path.Combine(outputDirectory, "lots.csv"),
            lots
        );

        WriteBookings(
            Path.Combine(outputDirectory, "bookings.csv"),
            bookings
        );

        WriteSensorEvents(
            Path.Combine(outputDirectory, "sensor_events.csv"),
            sensorEvents
        );
    }

    private static void WriteLots(
        string filePath,
        IEnumerable<ParkingLotData> lots)
    {
        using var writer = new StreamWriter(filePath);

        writer.WriteLine("LotId,Name,Type,Capacity");

        foreach (var lot in lots)
        {
            writer.WriteLine(FormattableString.Invariant(
                $"{lot.Id},{lot.Name},{lot.Type},{lot.Capacity}"
            ));
        }
    }

    private static void WriteBookings(
        string filePath,
        IEnumerable<ParkingBooking> bookings)
    {
        using var writer = new StreamWriter(filePath);

        writer.WriteLine(
            "BookingId,LotId,SlotId,VehicleNumber," +
            "VehicleType,EntryTime,ExitTime," +
            "IsFestival,IsRainy,DurationMinutes"
        );

        foreach (var booking in bookings)
        {
            writer.WriteLine(FormattableString.Invariant(
                $"{booking.BookingId},{booking.LotId},{booking.SlotId},{booking.VehicleNumber},{booking.VehicleType},{booking.EntryTime:O},{booking.ExitTime:O},{booking.IsFestival},{booking.IsRainy},{booking.DurationMinutes:F2}"
            ));
        }
    }

    private static void WriteSensorEvents(
        string filePath,
        IEnumerable<SensorEvent> sensorEvents)
    {
        using var writer = new StreamWriter(filePath);

        writer.WriteLine(
            "EventId,LotId,SlotId,Timestamp,IsOccupied"
        );

        foreach (var sensor in sensorEvents)
        {
            writer.WriteLine(FormattableString.Invariant(
                $"{sensor.EventId},{sensor.LotId},{sensor.SlotId},{sensor.Timestamp:O},{sensor.IsOccupied}"
            ));
        }
    }
}