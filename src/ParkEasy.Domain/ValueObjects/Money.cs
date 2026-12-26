namespace ParkEasy.Domain.ValueObjects;

// Paise represent karne ke liye Value Object. Double use nahi karte kyunki usmein rounding error aata hai; decimal exact hota hai.
// Amount = kitne paise, Currency = kis currency mein (default INR).
public sealed record Money(decimal Amount, string Currency = "INR")  // sealed same as final in Java, Record declaration means that it will hold data, with generated value based equality (basically used to make a type).
{
    public static Money Zero(string currency = "INR") => Of(0m, currency);

    public static Money Of(decimal amount, string currency = "INR")
    {
        if (amount < 0)
        {
            throw new ArgumentOutOfRangeException(nameof(amount), "Amount can not be negative");
        }

        if (string.IsNullOrWhiteSpace(currency))
        {
            throw new ArgumentException("Currency is required.", nameof(currency));
        }

        return new Money(amount, currency.ToUpperInvariant());
    }

    public Money Add(Money other)
    {
        if (!string.Equals(Currency, other.Currency, StringComparison.Ordinal))
        {
            throw new InvalidOperationException($"Cannot add {Currency} and {other.Currency}.");
        }
        return new Money(Amount + other.Amount, Currency);
    }

    public Money Multiply(decimal factor)
    {
        if (factor < 0)
        {
            throw new ArgumentOutOfRangeException(nameof(factor), "Factor cannot be negative");
        }
        return new Money(Amount * factor, Currency);
    }
}