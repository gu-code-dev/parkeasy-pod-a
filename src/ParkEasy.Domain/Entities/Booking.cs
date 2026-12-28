using ParkEasy.Domain.Enums;
using ParkEasy.Domain.Events;
using ParkEasy.Domain.Exceptions;
using ParkEasy.Domain.Tariffs;
using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.Domain.Entities;

// Main Booking entity: overlap check karti hai, state transitions (Pending -> Confirmed -> CheckedIn -> CheckedOut) control karti hai, aur events raise karti hai.
public sealed class Booking
{
    // Events (BookingCreated, CheckedOut) internally store karne ke liye
    private readonly List<object> _domainEvents = [];

    // Booking ki unique ID
    public Guid Id
    {
        get; private set;
    }

    // Kaunsa slot book hua
    public Guid SlotId
    {
        get; private set;
    }

    // Kaunsi gaadi ke liye booking hai
    public Guid VehicleId
    {
        get; private set;
    }

    // Booking kab start hogi (SQL column: StartTime)
    public DateTimeOffset StartTime
    {
        get; private set;
    }

    // Booking kab khatam hogi (SQL column: EndTime)
    public DateTimeOffset EndTime
    {
        get; private set;
    }

    // Kitne baje se kitne baje tak ki booking hai (StartTime aur EndTime se banta hai)
    public TimeRange Window => new(StartTime, EndTime);

    // Current status (private set taaki bahar se koi rule skip na kare)
    public BookingStatus Status
    {
        get; private set;
    }

    // Check-out ke baad bana bill (pehle null rehta hai)
    public Invoice? Invoice
    {
        get; private set;
    }

    // Bahar se sirf read kar sakte hain, modify nahi
    public IReadOnlyCollection<object> DomainEvents =>
    _domainEvents.AsReadOnly();

    private Booking(Guid slotId, Guid vehicleId, DateTimeOffset startTime, DateTimeOffset endTime)
    {
        Id = Guid.NewGuid();
        SlotId = slotId;
        VehicleId = vehicleId;
        StartTime = startTime;
        EndTime = endTime;
        Status = BookingStatus.Pending;
    }

    public static Booking Create(
        Guid slotId,
        Guid vehicleId,
        TimeRange window,
        IEnumerable<Booking>? existingBookings = null)
    {
        if (slotId == Guid.Empty)
        {
            throw new ArgumentException("SlotId cannot be empty.",
            nameof(slotId));
        }

        if (vehicleId == Guid.Empty)
        {
            throw new ArgumentException("VehicleId cannot be empty.",
            nameof(vehicleId));
        }

        if (existingBookings is not null)
        {
            var hasOverlap = existingBookings.Any(b =>
                b.SlotId == slotId &&
                b.Status is BookingStatus.Pending or BookingStatus.Confirmed or
                BookingStatus.CheckedIn &&
                b.Window.Overlaps(window));

            if (hasOverlap)
            {
                throw new BookingOverlapException(slotId, window);
            }
        }

        var booking = new Booking(slotId, vehicleId, window.Start, window.End);
        booking._domainEvents.Add(new BookingCreated(booking.Id, slotId,
        vehicleId, window, DateTimeOffset.UtcNow));
        return booking;
    }

    public void Confirm() => Status = Status switch
    {
        BookingStatus.Pending => BookingStatus.Confirmed,
        _ => throw new InvalidOperationException($"Cannot confirm booking in '{Status}' status.")
    };

    public void CheckIn() => Status = Status switch
    {
        BookingStatus.Confirmed => BookingStatus.CheckedIn,
        _ => throw new InvalidOperationException($"Cannot check in booking in '{Status}' status.")
    };

    public void Cancel() => Status = Status switch
    {
        BookingStatus.Pending or BookingStatus.Confirmed => BookingStatus.Cancelled,
        _ => throw new InvalidOperationException($"Cannot cancel booking in '{Status}' status.")
    };

    public Invoice CheckOut(Tariff tariff, DateTimeOffset? actualEnd = null)
    {
        Status = Status switch
        {
            BookingStatus.CheckedIn => BookingStatus.CheckedOut,
            _ => throw new InvalidOperationException($"Cannot check out booking in '{Status}' status.")
        };

        var stay = actualEnd is { } end && end > Window.Start
            ? new TimeRange(Window.Start, end)
            : Window;

        var total = tariff.Calculate(stay);
        var now = DateTimeOffset.UtcNow;
        var invoice = new Invoice(Id, total, now);
        Invoice = invoice;
        _domainEvents.Add(new CheckedOut(Id, invoice.Id, total, now));
        return invoice;
    }
}