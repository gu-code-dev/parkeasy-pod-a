using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.Domain.Exceptions;

// Jab kisi slot pe pehle se active booking ho aur naya time usse takraye (overlap kare), tab yeh error throw hota hai.
public sealed class BookingOverlapException : Exception
{
    // Kis slot pe overlap hua
    public Guid SlotId
    {
        get;
    }

    // Kaunsa time window maanga gaya tha
    public TimeRange RequestedWindow
    {
        get;
    }

    public BookingOverlapException(Guid slotId, TimeRange requestedWindow) : base($"Slot '{slotId}' already has an overlapping booking for {requestedWindow.Start:O} - {requestedWindow.End:O}.")    // This is a cuntructor till base and after this base there is a parent constructor which is giving the error message
    {
        SlotId = slotId;
        RequestedWindow = requestedWindow;
    }
}