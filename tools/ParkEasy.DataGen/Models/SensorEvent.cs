namespace ParkEasy.DataGen.Models;

public record SensorEvent(
    int LotId,
    int SlotId,
    DateTime Timestamp,
    bool IsOccupied
);