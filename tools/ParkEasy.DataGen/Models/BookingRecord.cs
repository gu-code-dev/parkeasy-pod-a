namespace ParkEasy.DataGen.Models;

public record BookingRecord(
    int BookingId,
    int LotId,
    int SlotId,
    string VehicleType,
    DateTime EntryTime,
    DateTime ExitTime,
    bool IsFestival,
    bool IsRainy
);