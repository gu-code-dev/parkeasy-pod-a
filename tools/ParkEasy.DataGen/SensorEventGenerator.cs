using ParkEasy.DataGen.Models;

namespace ParkEasy.DataGen;

public static class SensorEventGenerator
{
    public static IEnumerable<SensorEvent> Generate(
        IEnumerable<BookingRecord> bookings)
    {
        foreach (var booking in bookings)
        {
            yield return new SensorEvent(
                booking.LotId,
                booking.SlotId,
                booking.EntryTime,
                true
            );

            yield return new SensorEvent(
                booking.LotId,
                booking.SlotId,
                booking.ExitTime,
                false
            );
        }
    }
}
