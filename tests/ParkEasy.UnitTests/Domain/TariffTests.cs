using ParkEasy.Domain.Enums;
using ParkEasy.Domain.Tariffs;
using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.UnitTests.Domain;

public sealed class TariffTests
{
    [Theory]
    [InlineData(10, 0, 12, 0, 0, 80)]   // Exact 2 hours
    [InlineData(10, 0, 12, 40, 0, 120)] // 2h 40m -> rounded up to 3h
    [InlineData(22, 30, 1, 10, 1, 120)] // Across midnight: 2h 40m -> 3h
    [InlineData(23, 50, 0, 5, 1, 40)]   // Across midnight: 15m -> 1h
    public void HourlyTariff_Calculate_RoundsUpAndHandlesMidnight(
        int startHour, int startMin,
        int endHour, int endMin,
        int endDayOffset,
        decimal expectedAmount)
    {
        var baseDay = new DateTimeOffset(2026, 12, 26, 0, 0, 0, TimeSpan.Zero);
        var stay = new TimeRange(
            baseDay.AddHours(startHour).AddMinutes(startMin),
            baseDay.AddDays(endDayOffset).AddHours(endHour).AddMinutes(endMin));

        var tariff = new HourlyTariff(Money.Of(40m));

        var total = tariff.Calculate(stay);

        Assert.Equal(Money.Of(expectedAmount), total);
    }

    [Fact]
    public void FlatTariff_Calculate_ReturnsFlatRateRegardlessOfDuration()
    {
        var start = new DateTimeOffset(2026, 12, 26, 8, 0, 0, TimeSpan.Zero);
        var stay = new TimeRange(start, start.AddHours(10));
        var tariff = new FlatTariff(Money.Of(200m));

        Assert.Equal(Money.Of(200m), tariff.Calculate(stay));
    }

    [Fact]
    public void EvTariff_Calculate_AddsSurchargeToRoundedHourlyRate()
    {
        var start = new DateTimeOffset(2026, 12, 26, 23, 0, 0, TimeSpan.Zero);
        var stay = new TimeRange(start, start.AddHours(2).AddMinutes(15)); // 3 hours
        var tariff = new EvTariff(Money.Of(40m), Money.Of(50m));

        Assert.Equal(Money.Of(170m), tariff.Calculate(stay));
    }

    [Theory]
    [InlineData(SlotType.Compact, typeof(HourlyTariff))]
    [InlineData(SlotType.Standard, typeof(HourlyTariff))]
    [InlineData(SlotType.Large, typeof(FlatTariff))]
    [InlineData(SlotType.Ev, typeof(EvTariff))]
    public void TariffFactory_Create_ReturnsExpectedTariffType(SlotType slotType, Type expectedType)
    {
        var tariff = TariffFactory.Create(slotType, Money.Of(40m));

        Assert.IsType(expectedType, tariff);
    }
}