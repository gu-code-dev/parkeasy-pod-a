namespace ParkEasy.Domain.Enums;

// Booking ki current state track karne ke liye (e.g. Pending -> Confirmed -> CheckedIn -> CheckedOut).
public enum BookingStatus
{
    // Booking abhi bani hai, confirm nahi hui
    Pending = 0,
    // Slot book ho gaya hai
    Confirmed = 1,
    // Gaadi parking mein aa chuki hai
    CheckedIn = 2,
    // Gaadi nikal gayi aur bill ban gaya
    CheckedOut = 3,
    // Booking cancel ho gayi (slot dobara book ho sakta hai)
    Cancelled = 4
}