using ParkEasy.Domain.Enums;

namespace ParkEasy.Domain.Entities;

// Parking lot ke andar ek floor/level ko represent karta hai (e.g. Level 0, Level 1) jismein multiple Slots hote hain.
public sealed class Level
{
    // Is floor ke saare slots (private taaki duplicate code check ho sake)
    private readonly List<Slot> _slots = [];

    // Level ki unique ID
    public Guid Id
    {
        get; private set;
    }

    // Yeh level kis parking Lot ka hissa hai
    public Guid LotId
    {
        get; private set;
    }

    // Floor number (0 = ground, 1 = first, etc.)
    public int Number
    {
        get; private set;
    }

    // Bahar se sirf list dekhne ke liye
    public IReadOnlyCollection<Slot> Slots => _slots.AsReadOnly();

    public Level(Guid lotId, int number)
    {
        if (lotId == Guid.Empty)
        {
            throw new ArgumentException("LotId cannot be empty", nameof(lotId));
        }
        if (number < 0)
        {
            throw new ArgumentOutOfRangeException(nameof(number), "Level number can not be negative");
        }

        Id = Guid.NewGuid();
        LotId = lotId;
        Number = number;
    }

    public Slot AddSlot(string code, SlotType type)
    {
        if (_slots.Any(s => string.Equals(s.Code, code.Trim(), StringComparison.OrdinalIgnoreCase)))
        {
            throw new InvalidOperationException($"Slot '{code}' already exists on level {Number}.");
        }
        var slot = new Slot(Id, code, type);
        _slots.Add(slot);
        return slot;
    }
}