using System.Data;

using Microsoft.EntityFrameworkCore;

using ParkEasy.Application.Gate;
using ParkEasy.Domain.Entities;
using ParkEasy.Infrastructure.Persistence;

namespace ParkEasy.Infrastructure.Repositories;

public sealed class CheckOutRepository : ICheckOutRepository
{
    private readonly ParkEasyDbContext _dbContext;

    public CheckOutRepository(ParkEasyDbContext dbContext)
    {
        _dbContext = dbContext;
    }

    public async Task<Booking?> GetBookingAsync(
        Guid bookingId,
        CancellationToken cancellationToken)
    {
        return await _dbContext.Bookings
            .SingleOrDefaultAsync(
                booking => booking.Id == bookingId,
                cancellationToken);
    }

    public async Task<Slot?> GetSlotAsync(
        Guid slotId,
        CancellationToken cancellationToken)
    {
        return await _dbContext.Slots
            .SingleOrDefaultAsync(
                slot => slot.Id == slotId,
                cancellationToken);
    }

    public void AddInvoice(Invoice invoice)
    {
        _dbContext.Invoices.Add(invoice);
    }

    public async Task SaveChangesAsync(
        CancellationToken cancellationToken)
    {
        await _dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task<T> ExecuteInTransactionAsync<T>(
        Func<CancellationToken, Task<T>> operation,
        IsolationLevel isolationLevel,
        CancellationToken cancellationToken)
    {
        // Begin database transaction
        await using var transaction =
            await _dbContext.Database.BeginTransactionAsync(
                isolationLevel,
                cancellationToken);

        try
        {
            // Execute checkout business operations
            var result = await operation(cancellationToken);

            // Commit only when all operations succeed
            await transaction.CommitAsync(cancellationToken);

            return result;
        }
        catch
        {
            // Roll back database changes on failure
            await transaction.RollbackAsync(
                CancellationToken.None);

            // Propagate the original exception
            throw;
        }
    }
}