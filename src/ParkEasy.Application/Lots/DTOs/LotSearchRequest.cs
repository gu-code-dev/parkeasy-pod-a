using ParkEasy.Domain.Enums;

namespace ParkEasy.Application.Lots.DTOs;

public sealed class LotSearchRequest
{
    public string? Area { get; init; }

    public SlotType? SlotType { get; init; }

    public DateTimeOffset? AvailableFrom { get; init; }

    public DateTimeOffset? AvailableTo { get; init; }

    public int Page { get; init; } = 1;

    public int PageSize { get; init; } = 10;

    public string SortBy { get; init; } = "Name";

    public string SortDirection { get; init; } = "asc";
}
