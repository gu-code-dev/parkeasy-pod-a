using ParkEasy.Domain.Enums;

namespace ParkEasy.Application.Lots.DTOs;

public sealed record SlotDto(
    Guid Id,
    string Code,
    SlotType Type,
    int LevelNumber,
    SlotAvailabilityStatus Status);
