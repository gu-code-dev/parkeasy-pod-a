namespace ParkEasy.DataGen.Models;

public sealed record ParkingBooking(
    Guid BookingId,
    Guid LotId,
    Guid SlotId,
    string VehicleNumber,
    string VehicleType,
    DateTime EntryTime,
    DateTime ExitTime,
    bool IsFestival,
    bool IsRainy
)
{
    public double DurationMinutes =>
        (ExitTime - EntryTime).TotalMinutes;
}