using FluentValidation;
using ParkEasy.Application.Lots.DTOs;

namespace ParkEasy.Application.Lots;

public sealed class LotService
{
    private readonly ILotRepository _repository;
    private readonly IValidator<LotSearchRequest> _validator;

    public LotService(
        ILotRepository repository,
        IValidator<LotSearchRequest> validator)
    {
        _repository = repository;
        _validator = validator;
    }

    public async Task<PagedResult<LotDto>> SearchAsync(
        LotSearchRequest request,
        CancellationToken cancellationToken = default)
    {
        await _validator.ValidateAndThrowAsync(
            request,
            cancellationToken);

        return await _repository.SearchAsync(
            request,
            cancellationToken);
    }

    public Task<LotDto?> GetByIdAsync(
        Guid lotId,
        CancellationToken cancellationToken = default)
    {
        if (lotId == Guid.Empty)
        {
            throw new ArgumentException(
                "Lot ID cannot be empty.",
                nameof(lotId));
        }

        return _repository.GetByIdAsync(
            lotId,
            cancellationToken);
    }

    public Task<IReadOnlyList<SlotDto>?> GetSlotsAsync(
        Guid lotId,
        CancellationToken cancellationToken = default)
    {
        if (lotId == Guid.Empty)
        {
            throw new ArgumentException(
                "Lot ID cannot be empty.",
                nameof(lotId));
        }

        return _repository.GetSlotsAsync(
            lotId,
            cancellationToken);
    }
}
