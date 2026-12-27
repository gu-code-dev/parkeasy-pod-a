namespace ParkEasy.Domain.ValueObjects;

// Parking ka start aur end time ek saath store karne ke liye struct (taaki double booking aur duration check ho sake).
public readonly record struct TimeRange   // readonly means you can not change the value after the construction of value of this type, record gives the type generated value based equality 
{
    // Booking kab start hogi
    public DateTimeOffset Start
    {
        get;
    }

    // Booking kab khatam hogi (Start ke baad hi hona chahiye)
    public DateTimeOffset End
    {
        get;
    }

    public TimeRange(DateTimeOffset start, DateTimeOffset end)
    {
        if (end <= start)
        {
            throw new ArgumentException("End time cannot be earlier than start time", nameof(end));
        }
        Start = start;
        End = end;
    }

    public TimeSpan Duration => End - Start;

    public bool Overlaps(TimeRange other) => Start < other.End && other.Start < End;
}