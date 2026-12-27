using ParkEasy.Domain.Tariffs;
using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.Domain.Tariffs;

// Ghante ke hisaab se charge karta hai (partial hour upar round hota hai, e.g. 2h 40m = 3 hours).
public sealed class HourlyTariff : Tariff
{
    // Ek ghante ka rate
    public Money HourlyRate
    {
        get;
    }
    public HourlyTariff(Money hourlyRate)
    {
        HourlyRate = hourlyRate;
    }

    public override Money Calculate(TimeRange stay)
    {
        // Ticks / TicksPerHour se exact decimal hours milte hain; Math.Ceiling agle poore ghante pe round karta hai.
        var totalHours = Math.Ceiling((decimal)stay.Duration.Ticks / TimeSpan.TicksPerHour);
        return HourlyRate.Multiply(totalHours);
    }
}