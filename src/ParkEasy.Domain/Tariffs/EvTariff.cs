using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.Domain.Tariffs;

// Electric vehicles ke liye tariff: hourly parking rate + extra charging surcharge.
public sealed class EvTariff : Tariff
{
    // Ek ghante ka normal parking rate
    public Money HourlyRate
    {
        get;
    }

    // EV charging ke liye extra fixed charge
    public Money ChargingSurCharge
    {
        get;
    }
    public EvTariff(Money hourlyRate, Money chargingSurCharge)
    {
        HourlyRate = hourlyRate;
        ChargingSurCharge = chargingSurCharge;
    }

    public override Money Calculate(TimeRange stay)
    {
        var totalHours = Math.Ceiling((decimal)stay.Duration.Ticks / TimeSpan.TicksPerHour);
        return HourlyRate.Multiply(totalHours).Add(ChargingSurCharge);
    }
}