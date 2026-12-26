using ParkEasy.Domain.Enums;

namespace ParkEasy.Domain.Entities;

// Park hone wali gaadi ki basic details store karne ke liye entity.
public sealed class Vehicle
{
    // Vehicle ki unique ID
    public Guid Id
    {
        get; private set;
    }
    // Gaadi ka number plate (uppercase mein normalized)
    public string LicensePlate
    {
        get; private set;
    }
    // Is gaadi ko kis type ka slot chahiye (e.g. Standard, Ev)
    public SlotType RequiredSlotType
    {
        get; private set;
    }

    public Vehicle(string licensePlate, SlotType requiredSlotType = SlotType.Standard)
    {
        if (string.IsNullOrWhiteSpace(licensePlate))
        {
            throw new ArgumentException("License PLate is required.", nameof(licensePlate));
        }
        Id = Guid.NewGuid();
        LicensePlate = licensePlate.Trim().ToUpperInvariant();
        RequiredSlotType = requiredSlotType;
    }
}