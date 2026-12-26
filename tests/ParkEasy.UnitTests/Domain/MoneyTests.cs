using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.UnitTests.Domain;

public sealed class MoneyTests
{
    [Fact]
    public void Of_WhenNegativeAmount_ThrowsArgumentOutOfRangeException()
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => Money.Of(-1m));
    }

    [Fact]
    public void Add_WhenCurrenciesDiffer_ThrowsInvalidOperationException()
    {
        var inr = Money.Of(50m, "INR");
        var usd = Money.Of(10m, "USD");

        Assert.Throws<InvalidOperationException>(() => inr.Add(usd));
    }

    [Fact]
    public void Multiply_WithValidFactor_ReturnsScaledMoney()
    {
        var rate = Money.Of(40m);

        Assert.Equal(Money.Of(120m), rate.Multiply(3m));
    }
}