namespace ParkEasy.Domain.Exceptions;

// Jab koi pehle se bhare hue (occupied) slot ko dobara occupy karne ki koshish kare, tab yeh exception aata hai.
public sealed class SlotOccupiedException : Exception
{
    // Kaunsa slot already occupied hai
    public Guid SlotID // Guid is a type representing a 128 bit identifier, used for creating id
    {
        get;
    }

    public SlotOccupiedException(Guid slotId, string? slotCode = null) : base(slotCode is null ? $"Slot'{slotId}' is already occupied." : $"Slot '{slotCode}' ({slotId}) is already occupied.")      // This is a cuntructor till base and after this base there is a parent constructor which is giving the error message
    {
        SlotID = slotId;
    }
}