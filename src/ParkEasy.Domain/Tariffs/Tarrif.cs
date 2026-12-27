using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.Domain.Tariffs;

// Abstract base class: har tariff rule (Hourly, Flat, EV) ko Calculate method implement karna zaroori hai.
public abstract class Tariff
{
    // Stay ke TimeRange ke hisaab se total parking fee calculate karta hai.
    public abstract Money Calculate(TimeRange stay);
}