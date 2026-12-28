using ParkEasy.Domain.Entities;

namespace ParkEasy.UnitTests.Domain;

public sealed class SensorEventTests
{
    [Fact]
    public void Create_WithValidInput_GeneratesIdAndStoresFields()
    {
        var slotId = Guid.NewGuid();
        var occurredAt = new DateTimeOffset(2026, 12, 28, 10, 0, 0, TimeSpan.Zero);

        var sensorEvent = SensorEvent.Create(slotId, isOccupied: true, occurredAt);

        Assert.NotEqual(Guid.Empty, sensorEvent.Id);
        Assert.Equal(slotId, sensorEvent.SlotId);
        Assert.True(sensorEvent.IsOccupied);
        Assert.Equal(occurredAt, sensorEvent.OccurredAt);
    }

    [Fact]
    public void Constructor_WithExplicitId_PreservesEventIdForSeeding()
    {
        var id = Guid.NewGuid();
        var slotId = Guid.NewGuid();
        var occurredAt = new DateTimeOffset(2025, 1, 1, 0, 0, 0, TimeSpan.Zero);

        var sensorEvent = new SensorEvent(id, slotId, isOccupied: false, occurredAt);

        Assert.Equal(id, sensorEvent.Id);
        Assert.Equal(slotId, sensorEvent.SlotId);
        Assert.False(sensorEvent.IsOccupied);
        Assert.Equal(occurredAt, sensorEvent.OccurredAt);
    }

    [Fact]
    public void Constructor_WhenIdIsEmpty_ThrowsArgumentException()
    {
        var occurredAt = new DateTimeOffset(2026, 12, 28, 10, 0, 0, TimeSpan.Zero);

        Assert.Throws<ArgumentException>(() =>
            new SensorEvent(Guid.Empty, Guid.NewGuid(), isOccupied: true, occurredAt));
    }

    [Fact]
    public void Constructor_WhenSlotIdIsEmpty_ThrowsArgumentException()
    {
        var occurredAt = new DateTimeOffset(2026, 12, 28, 10, 0, 0, TimeSpan.Zero);

        Assert.Throws<ArgumentException>(() =>
            new SensorEvent(Guid.NewGuid(), Guid.Empty, isOccupied: true, occurredAt));
    }

    [Fact]
    public void Constructor_WhenOccurredAtIsDefault_ThrowsArgumentException()
    {
        Assert.Throws<ArgumentException>(() =>
            new SensorEvent(Guid.NewGuid(), Guid.NewGuid(), isOccupied: true, default));
    }
}
