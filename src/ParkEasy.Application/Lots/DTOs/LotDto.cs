namespace ParkEasy.Application.Lots.DTOs;

public sealed record LotDto(
    Guid Id,
    string Name,
    string Address);
