using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.Domain.Events;

// Domain Event: jab nayi booking banti hai tab yeh record fire hota hai (future mein notifications/logs ke liye).
public sealed record BookingCreated(
    // Nayi booking ki ID
    Guid BookingId,
    // Kaunsa slot book hua
    Guid SlotId,
    // Kaunsi gaadi ke liye book hua
    Guid VehicleId,
    // Kis time range ke liye book hua
    TimeRange Window,
    // Yeh event kis time pe hua
    DateTimeOffset OccurredAt
);