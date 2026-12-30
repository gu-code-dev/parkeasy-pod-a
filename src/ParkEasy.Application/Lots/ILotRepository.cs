using ParkEasy.Application.Lots.DTOs;

namespace ParkEasy.Application.Lots;

public interface ILotRepository
{
    Task<PagedResult<LotDto>> SearchAsync(
        LotSearchRequest request,
        CancellationToken cancellationToken = default);

    Task<LotDto?> GetByIdAsync(
        Guid lotId,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<SlotDto>?> GetSlotsAsync(
        Guid lotId,
        CancellationToken cancellationToken = default);
}
