namespace ParkEasy.DataGen.Models;

public sealed record ParkingLotData(
    Guid Id,
    string Name,
    string Type,
    int Capacity
);