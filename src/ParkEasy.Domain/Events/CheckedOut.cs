using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.Domain.Events;

// Domain Event: jab gaadi check-out karti hai aur invoice banta hai tab yeh record fire hota hai.
public sealed record CheckedOut(
    // Kaunsi booking check-out hui
    Guid BookingId,
    // Jo bill (invoice) generate hua uski ID
    Guid InvoiceId,
    // Total kitna amount bana
    Money Total,
    // Check-out kis time pe hua
    DateTimeOffset OccurredAt
);