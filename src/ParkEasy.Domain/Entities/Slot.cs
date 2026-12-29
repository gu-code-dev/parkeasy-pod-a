using ParkEasy.Domain.Enums;
using ParkEasy.Domain.Exceptions;

namespace ParkEasy.Domain.Entities;

// Ek single parking spot (e.g. "B-12"). Yeh track karta hai ki spot khali hai ya occupied.
public sealed class Slot
{
    // Slot ki unique ID
    public Guid Id
    {
        get; private set;
    }
    // Kis floor (Level) pe yeh slot hai
    public Guid LevelId
    {
        get; private set;
    }
    // Human-readable slot number (e.g. "B-12")
    public string Code
    {
        get; private set;
    }
    // Slot category (Compact, Standard, Large, Ev)
    public SlotType Type
    {
        get; private set;
    }
    // Abhi gaadi khadi hai ya nahi (sirf Occupy/Vacate se change hoga)
    public bool IsOccupied
    {
        get; private set;
    }
    // SQL Server har update pe is value ko automatically change karta hai (optimistic concurrency control ke liye)
    public byte[] RowVersion
    {
        get; private set;
    } = [];

    public Slot(Guid levelId, string code, SlotType type)
    {
        if (levelId == Guid.Empty)
        {
            throw new ArgumentException("LevelId can not be empty.", nameof(levelId));
        }
        if (string.IsNullOrWhiteSpace(code))
        {
            throw new ArgumentException("Slot code is required.", nameof(code));
        }
        Id = Guid.NewGuid();
        LevelId = levelId;
        Code = code.Trim().ToUpperInvariant();
        Type = type;
        IsOccupied = false;
    }

    public void Occupy()
    {
        if (IsOccupied)
        {
            throw new SlotOccupiedException(Id, Code);
        }
        IsOccupied = true;
    }
    public void Vacate()
    {
        IsOccupied = false;
    }
}