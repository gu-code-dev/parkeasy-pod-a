using ParkEasy.Domain.Enums;
using Microsoft.EntityFrameworkCore;
using ParkEasy.Application.Lots;
using ParkEasy.Application.Lots.DTOs;
using ParkEasy.Infrastructure.Persistence;

namespace ParkEasy.Infrastructure.Repositories;

public sealed class LotRepository : ILotRepository
{
    private readonly ParkEasyDbContext _dbContext;

    public LotRepository(ParkEasyDbContext dbContext)
    {
        _dbContext = dbContext;
    }

    public async Task<PagedResult<LotDto>> SearchAsync(
        LotSearchRequest request,
        CancellationToken cancellationToken = default)
    {
        var query = _dbContext.Lots
            .AsNoTracking()
            .AsQueryable();

        // Filter by area.
        if (!string.IsNullOrWhiteSpace(request.Area))
        {
            query = query.Where(lot =>
                lot.Address.Contains(request.Area));
        }

        // Filter by slot type and/or availability.
        if (request.SlotType.HasValue ||
            request.AvailableFrom.HasValue)
        {
            query = query.Where(lot =>
                _dbContext.Levels.Any(level =>
                    level.LotId == lot.Id &&
                    _dbContext.Slots.Any(slot =>
                        slot.LevelId == level.Id &&

                        (!request.SlotType.HasValue ||
                        slot.Type == request.SlotType.Value) &&

                        (
                            !request.AvailableFrom.HasValue ||
                            (
                                ( _dbContext.SensorEvents
                                    .Where(sensor => sensor.SlotId == slot.Id)
                                    .OrderByDescending(sensor => sensor.OccurredAt)
                                    .Select(sensor => (bool?)sensor.IsOccupied)
                                    .FirstOrDefault() ?? slot.IsOccupied
                                ) == false
                                &&
                                !_dbContext.Bookings.Any(booking =>
                                    booking.SlotId == slot.Id &&
                                    booking.StartTime < request.AvailableTo!.Value &&
                                    booking.EndTime > request.AvailableFrom.Value &&
                                    (
                                        booking.Status == BookingStatus.Pending ||
                                        booking.Status == BookingStatus.Confirmed ||
                                        booking.Status == BookingStatus.CheckedIn
                                    ))
                            )
                        )
                    )));
        }

        // Sorting with stable ID tie-breaker.
        if (request.SortBy.Equals(
            "Address", StringComparison.OrdinalIgnoreCase))
        {
            query = request.SortDirection.Equals(
                "desc", StringComparison.OrdinalIgnoreCase)
                ? query.OrderByDescending(lot => lot.Address).ThenBy(lot => lot.Id)
                : query.OrderBy(lot => lot.Address).ThenBy(lot => lot.Id);
        }
        else
        {
            query = request.SortDirection.Equals(
                "desc", StringComparison.OrdinalIgnoreCase)
                ? query.OrderByDescending(lot => lot.Name).ThenBy(lot => lot.Id)
                : query.OrderBy(lot => lot.Name).ThenBy(lot => lot.Id);
        }

        var totalCount = await query.CountAsync(cancellationToken);

        var items = await query
            .Skip((request.Page - 1) * request.PageSize)
            .Take(request.PageSize)
            .Select(lot => new LotDto(
                lot.Id,
                lot.Name,
                lot.Address))
            .ToListAsync(cancellationToken);

        return new PagedResult<LotDto>
        {
            Items = items,
            Page = request.Page,
            PageSize = request.PageSize,
            TotalCount = totalCount
        };
    }

    public async Task<LotDto?> GetByIdAsync(
        Guid lotId,
        CancellationToken cancellationToken = default)
    {
        return await _dbContext.Lots
            .Where(lot => lot.Id == lotId)
            .Select(lot => new LotDto(
                lot.Id,
                lot.Name,
                lot.Address))
            .SingleOrDefaultAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<SlotDto>?> GetSlotsAsync(
        Guid lotId,
        CancellationToken cancellationToken = default)
    {
        var lotExists = await _dbContext.Lots
            .AnyAsync(lot => lot.Id == lotId, cancellationToken);

        if (!lotExists)
        {
            return null;
        }

        var now = DateTimeOffset.UtcNow;

        var slots = await _dbContext.Slots
            .Where(slot => _dbContext.Levels.Any(
                level => level.Id == slot.LevelId && level.LotId == lotId))
            .Select(slot => new
            {
                slot.Id,
                slot.Code,
                slot.Type,
                LevelNumber = _dbContext.Levels
                    .Where(level => level.Id == slot.LevelId)
                    .Select(level => level.Number)
                    .FirstOrDefault(),
                slot.IsOccupied,

                SensorOccupied = _dbContext.SensorEvents
                    .Where(sensor => sensor.SlotId == slot.Id)
                    .OrderByDescending(sensor => sensor.OccurredAt)
                    .Select(sensor => (bool?)sensor.IsOccupied)
                    .FirstOrDefault(),

                HasActiveBooking = _dbContext.Bookings.Any(booking =>
                    booking.SlotId == slot.Id &&
                    booking.StartTime <= now &&
                    booking.EndTime > now &&
                    (booking.Status == BookingStatus.Pending ||
                    booking.Status == BookingStatus.Confirmed ||
                    booking.Status == BookingStatus.CheckedIn))
            })
            .ToListAsync(cancellationToken);

        return slots.Select(slot =>
        {
            var occupied = slot.SensorOccupied ?? slot.IsOccupied;

            var status = occupied
                ? SlotAvailabilityStatus.Busy
                : slot.HasActiveBooking
                    ? SlotAvailabilityStatus.Booked
                    : SlotAvailabilityStatus.Free;

            return new SlotDto(
                slot.Id,
                slot.Code,
                slot.Type,
                slot.LevelNumber,
                status);
        }).ToList();
    }
}
