namespace ParkEasy.DataGen.Models;

public sealed record SensorEvent(
    Guid EventId,
    Guid LotId,
    Guid SlotId,
    DateTime Timestamp,
    bool IsOccupied
);