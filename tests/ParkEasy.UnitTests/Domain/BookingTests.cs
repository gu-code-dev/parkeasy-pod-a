using ParkEasy.Domain.Entities;
using ParkEasy.Domain.Enums;
using ParkEasy.Domain.Events;
using ParkEasy.Domain.Exceptions;
using ParkEasy.Domain.Tariffs;
using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.UnitTests.Domain;

public sealed class BookingTests
{
    private static TimeRange Window(int startHour, int endHour)
    {
        var day = new DateTimeOffset(2026, 12, 26, 0, 0, 0, TimeSpan.Zero);
        return new TimeRange(day.AddHours(startHour), day.AddHours(endHour));
    }

    [Fact]
    public void Create_WhenNoOverlap_StartsPendingAndRaisesBookingCreated()
    {
        var slotId = Guid.NewGuid();
        var vehicleId = Guid.NewGuid();
        var window = Window(10, 12);

        var booking = Booking.Create(slotId, vehicleId, window);

        Assert.Equal(BookingStatus.Pending, booking.Status);
        var createdEvent = Assert.Single(booking.DomainEvents);
        var typedEvent = Assert.IsType<BookingCreated>(createdEvent);
        Assert.Equal(booking.Id, typedEvent.BookingId);
    }

    [Fact]
    public void Create_WhenOverlappingActiveBooking_ThrowsBookingOverlapException()
    {
        var slotId = Guid.NewGuid();
        var existing = Booking.Create(slotId, Guid.NewGuid(), Window(10, 12));
        existing.Confirm();

        Assert.Throws<BookingOverlapException>(() =>
            Booking.Create(slotId, Guid.NewGuid(), Window(11, 13), [existing]));
    }

    [Fact]
    public void Create_WhenTouchingExistingBooking_Succeeds()
    {
        var slotId = Guid.NewGuid();
        var existing = Booking.Create(slotId, Guid.NewGuid(), Window(10, 12));

        var next = Booking.Create(slotId, Guid.NewGuid(), Window(12, 13), [existing]);

        Assert.Equal(BookingStatus.Pending, next.Status);
    }

    [Fact]
    public void Create_WhenOverlappingCancelledBooking_Succeeds()
    {
        var slotId = Guid.NewGuid();
        var cancelled = Booking.Create(slotId, Guid.NewGuid(), Window(10, 12));
        cancelled.Cancel();

        var next = Booking.Create(slotId, Guid.NewGuid(), Window(10, 12), [cancelled]);

        Assert.Equal(BookingStatus.Pending, next.Status);
    }

    [Fact]
    public void Lifecycle_ConfirmCheckInCheckOut_IssuesInvoiceAndRaisesCheckedOut()
    {
        var booking = Booking.Create(Guid.NewGuid(), Guid.NewGuid(), Window(10, 12));
        booking.Confirm();
        booking.CheckIn();

        var invoice = booking.CheckOut(new HourlyTariff(Money.Of(40m)));

        Assert.Equal(BookingStatus.CheckedOut, booking.Status);
        Assert.Equal(Money.Of(80m), invoice.Total);
        Assert.Contains(booking.DomainEvents, e => e is CheckedOut);
    }

    [Fact]
    public void CheckIn_WhenPending_ThrowsInvalidOperationException()
    {
        var booking = Booking.Create(Guid.NewGuid(), Guid.NewGuid(), Window(10, 12));

        Assert.Throws<InvalidOperationException>(() => booking.CheckIn());
    }

    [Fact]
    public void Cancel_WhenCheckedIn_ThrowsInvalidOperationException()
    {
        var booking = Booking.Create(Guid.NewGuid(), Guid.NewGuid(), Window(10, 12));
        booking.Confirm();
        booking.CheckIn();

        Assert.Throws<InvalidOperationException>(() => booking.Cancel());
    }
}