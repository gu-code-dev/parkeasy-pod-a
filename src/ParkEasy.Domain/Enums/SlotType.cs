namespace ParkEasy.Domain.Enums;
// Parking slot ki category batane ke liye; isi ke basis pe TariffFactory rate decide karti hai.
public enum SlotType
{
    // Chhoti gaadi / hatchback
    Compact = 0,
    // Normal sedan / regular car
    Standard = 1,
    // SUV / badi gaadi
    Large = 2,
    // Electric vehicle (charging point ke saath)
    Ev = 3
}