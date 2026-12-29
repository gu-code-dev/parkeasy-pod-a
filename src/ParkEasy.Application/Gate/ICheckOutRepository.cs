using System.Data;

using ParkEasy.Domain.Entities;

namespace ParkEasy.Application.Gate;

public interface ICheckOutRepository
{
    Task<Booking?> GetBookingAsync(
        Guid bookingId,
        CancellationToken cancellationToken);

    Task<Slot?> GetSlotAsync(
        Guid slotId,
        CancellationToken cancellationToken);

    void AddInvoice(Invoice invoice);

    Task SaveChangesAsync(
        CancellationToken cancellationToken);

    Task<T> ExecuteInTransactionAsync<T>(
        Func<CancellationToken, Task<T>> operation,
        IsolationLevel isolationLevel,
        CancellationToken cancellationToken);
}