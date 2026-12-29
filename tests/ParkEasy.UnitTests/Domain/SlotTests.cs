using ParkEasy.Domain.Entities;
using ParkEasy.Domain.Enums;
using ParkEasy.Domain.Exceptions;

namespace ParkEasy.UnitTests.Domain;

public sealed class SlotTests
{
    [Fact]
    public void Occupy_WhenAvailable_MarksSlotOccupied()
    {
        var slot = new Slot(Guid.NewGuid(), "B-12", SlotType.Standard);

        slot.Occupy();

        Assert.True(slot.IsOccupied);
    }

    [Fact]
    public void Occupy_WhenAlreadyOccupied_ThrowsSlotOccupiedException()
    {
        var slot = new Slot(Guid.NewGuid(), "B-12", SlotType.Standard);
        slot.Occupy();

        Assert.Throws<SlotOccupiedException>(() => slot.Occupy());
    }

    [Fact]
    public void Vacate_WhenOccupied_MarksSlotAvailable()
    {
        var slot = new Slot(Guid.NewGuid(), "B-12", SlotType.Standard);
        slot.Occupy();

        slot.Vacate();

        Assert.False(slot.IsOccupied);
    }

    [Fact]
    public void Constructor_InitializesEmptyRowVersion()
    {
        var slot = new Slot(Guid.NewGuid(), "B-12", SlotType.Standard);

        Assert.NotNull(slot.RowVersion);
        Assert.Empty(slot.RowVersion);
    }
}