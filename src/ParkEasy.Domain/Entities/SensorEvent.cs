namespace ParkEasy.Domain.Entities;

// Sensor se aane wale occupancy event ko store karne ke liye entity (e.g., slot occupied ya vacated).
public sealed class SensorEvent
{
    // Event ki unique ID
    public Guid Id
    {
        get; private set;
    }

    // Kis slot par event hua
    public Guid SlotId
    {
        get; private set;
    }

    // Event kis time par hua
    public DateTimeOffset OccurredAt
    {
        get; private set;
    }

    // Sensor ne slot occupied report kiya ya free
    public bool IsOccupied
    {
        get; private set;
    }

    // EF Core constructor: database se SensorEvent load karne ke liye
    private SensorEvent()
    {
    }

    public SensorEvent(Guid slotId, DateTimeOffset occurredAt, bool isOccupied)
    {
        if (slotId == Guid.Empty)
        {
            throw new ArgumentException("SlotId cannot be empty.", nameof(slotId));
        }

        Id = Guid.NewGuid();
        SlotId = slotId;
        OccurredAt = occurredAt;
        IsOccupied = isOccupied;
    }
}