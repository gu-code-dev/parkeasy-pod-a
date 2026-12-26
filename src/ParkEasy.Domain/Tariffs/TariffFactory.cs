using ParkEasy.Domain.Enums;
using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.Domain.Tariffs;

// Factory class: SlotType dekh kar automatically sahi Tariff object bana kar deta hai.
public static class TariffFactory
{
    // slotType = kis type ka slot hai, baseRate = basic rate, evSurCharge = EV ke liye optional extra fee (default 50).
    public static Tariff Create(SlotType slotType, Money baseRate, Money? evSurCharge = null) => slotType switch
    {
        SlotType.Compact or SlotType.Standard => new HourlyTariff(baseRate),
        SlotType.Large => new FlatTariff(baseRate),
        SlotType.Ev => new EvTariff(baseRate, evSurCharge ?? Money.Of(50m, baseRate.Currency)),
        _ => throw new ArgumentOutOfRangeException(nameof(slotType), slotType, "Unsupported slot type.")
    };
}