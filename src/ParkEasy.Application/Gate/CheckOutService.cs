using System.Data;

using ParkEasy.Domain.Entities;
using ParkEasy.Domain.Tariffs;
using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.Application.Gate;

public sealed class CheckOutService
{
    private readonly ICheckOutRepository _repository;

    public CheckOutService(ICheckOutRepository repository)
    {
        _repository = repository;
    }

    public async Task<Invoice> CheckOutAsync(
        Guid bookingId,
        Money baseRate,
        DateTimeOffset actualEnd,
        CancellationToken cancellationToken = default)
    {
        if (bookingId == Guid.Empty)
        {
            throw new ArgumentException(
                "Booking ID cannot be empty.",
                nameof(bookingId));
        }

        ArgumentNullException.ThrowIfNull(baseRate);

        return await _repository.ExecuteInTransactionAsync(
            async ct =>
            {
                // Step 1: Retrieve the booking
                var booking = await _repository.GetBookingAsync(
                    bookingId, ct);

                if (booking is null)
                {
                    throw new KeyNotFoundException(
                        $"Booking with ID {bookingId} was not found.");
                }

                // Step 2: Retrieve the parking slot
                var slot = await _repository.GetSlotAsync(
                    booking.SlotId, ct);

                if (slot is null)
                {
                    throw new KeyNotFoundException(
                        $"Slot with ID {booking.SlotId} was not found.");
                }

                // Step 3: Validate checkout time
                if (actualEnd <= booking.StartTime)
                {
                    throw new ArgumentException(
                        "Checkout time must be after booking start time.",
                        nameof(actualEnd));
                }

                // Step 4: Select the appropriate tariff
                var tariff = TariffFactory.Create(
                    slot.Type, baseRate);

                // Step 5: Complete booking and generate invoice
                var invoice = booking.CheckOut(
                    tariff, actualEnd);

                // Step 6: Release the parking slot
                slot.Vacate();

                // Step 7: Register the invoice
                _repository.AddInvoice(invoice);

                // Step 8: Save all changes
                await _repository.SaveChangesAsync(ct);

                return invoice;
            },
            IsolationLevel.ReadCommitted,
            cancellationToken);
    }
}