using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.Domain.Tariffs;

// Fixed (flat) rate charge karta hai, chahe gaadi kitni bhi der khadi rahe (e.g. Large slots ke liye).
public sealed class FlatTariff : Tariff
{
    // Ek baar ka fixed charge
    public Money FlatRate
    {
        get;
    }
    public FlatTariff(Money flatRate)
    {
        FlatRate = flatRate;
    }

    public override Money Calculate(TimeRange stay) => FlatRate;
}