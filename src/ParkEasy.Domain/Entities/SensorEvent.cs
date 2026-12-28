namespace ParkEasy.Domain.Entities;

// Parking sensor se aane wala occupancy event (kab koi slot occupied ya free hua).
public sealed class SensorEvent
{
    // Event ki unique ID
    public Guid Id
    {
        get; private set;
    }
    // Kis slot se yeh sensor reading aayi
    public Guid SlotId
    {
        get; private set;
    }
    // Sensor ke hisaab se slot occupied hai (true) ya khali (false)
    public bool IsOccupied
    {
        get; private set;
    }
    // Yeh event kis time pe hua
    public DateTimeOffset OccurredAt
    {
        get; private set;
    }

    // Single unambiguous constructor: EF Core materialization aur DataGen seeding (existing EventId ke saath) dono ke liye.
    public SensorEvent(Guid id, Guid slotId, bool isOccupied, DateTimeOffset occurredAt)
    {
        if (id == Guid.Empty)
        {
            throw new ArgumentException("Event Id cannot be empty.", nameof(id));
        }
        if (slotId == Guid.Empty)
        {
            throw new ArgumentException("SlotId cannot be empty.", nameof(slotId));
        }
        if (occurredAt == default)
        {
            throw new ArgumentException("OccurredAt timestamp is required.", nameof(occurredAt));
        }

        Id = id;
        SlotId = slotId;
        IsOccupied = isOccupied;
        OccurredAt = occurredAt;
    }

    // Runtime pe naya sensor event banane ke liye helper (khud nayi Guid generate karta hai).
    public static SensorEvent Create(Guid slotId, bool isOccupied, DateTimeOffset occurredAt) =>
        new(Guid.NewGuid(), slotId, isOccupied, occurredAt);
}
