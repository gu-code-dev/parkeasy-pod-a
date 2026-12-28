
using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.Domain.Entities;

// Check-out ke time jo final parking bill banta hai, uski entity.
public sealed class Invoice
{
    // Invoice ki unique ID
    public Guid Id
    {
        get; private set;
    }

    // Kis booking ka bill hai
    public Guid BookingId
    {
        get; private set;
    }

    // Total payable amount (Money object)
    public Money Total
    {
        get; private set;
    }

    // Bill kis time pe generate hua
    public DateTimeOffset IssuedAt
    {
        get; private set;
    }

    // EF Core ke liye parameterless constructor
    private Invoice()
    {
        Total = Money.Zero();
    }

    // Original constructor - existing business logic unchanged
    public Invoice(Guid bookingId, Money total, DateTimeOffset? issuedAt = null)
    {
        if (bookingId == Guid.Empty)
        {
            throw new ArgumentException("BookingId cannot be empty.", nameof(bookingId));
        }

        Id = Guid.NewGuid();
        BookingId = bookingId;
        Total = total;
        IssuedAt = issuedAt ?? DateTimeOffset.UtcNow;
    }
}