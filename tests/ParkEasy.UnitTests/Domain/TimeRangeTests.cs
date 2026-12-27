using ParkEasy.Domain.ValueObjects;

namespace ParkEasy.UnitTests.Domain;

public sealed class TimeRangeTests
{
    [Theory]
    [InlineData(10, 0, 12, 0, 10, 0, 12, 0, true)]  // Identical
    [InlineData(10, 0, 12, 0, 11, 30, 13, 0, true)] // Partial overlap
    [InlineData(10, 0, 14, 0, 11, 0, 12, 0, true)]  // Contained
    [InlineData(10, 0, 12, 0, 12, 0, 13, 0, false)] // Touching end
    [InlineData(12, 0, 13, 0, 10, 0, 12, 0, false)] // Touching start
    [InlineData(8, 0, 9, 0, 10, 0, 12, 0, false)]   // Disjoint
    public void Overlaps_WithVariousWindows_ReturnsExpectedResult(
        int startHourA, int startMinA, int endHourA, int endMinA,
        int startHourB, int startMinB, int endHourB, int endMinB,
        bool expected)
    {
        var day = new DateTimeOffset(2026, 12, 26, 0, 0, 0, TimeSpan.Zero);
        var a = new TimeRange(day.AddHours(startHourA).AddMinutes(startMinA), day.AddHours(endHourA).AddMinutes(endMinA));
        var b = new TimeRange(day.AddHours(startHourB).AddMinutes(startMinB), day.AddHours(endHourB).AddMinutes(endMinB));

        Assert.Equal(expected, a.Overlaps(b));
    }

    [Fact]
    public void Duration_AcrossMidnight_ReturnsAccurateTimeSpan()
    {
        var start = new DateTimeOffset(2026, 12, 26, 23, 0, 0, TimeSpan.Zero);
        var end = new DateTimeOffset(2026, 12, 27, 1, 30, 0, TimeSpan.Zero);
        var range = new TimeRange(start, end);

        Assert.Equal(TimeSpan.FromHours(2.5), range.Duration);
    }

    [Theory]
    [InlineData(0)]
    [InlineData(-30)]
    public void Constructor_WhenEndIsNotAfterStart_ThrowsArgumentException(int offsetMinutes)
    {
        var start = new DateTimeOffset(2026, 12, 26, 10, 0, 0, TimeSpan.Zero);
        var end = start.AddMinutes(offsetMinutes);

        Assert.Throws<ArgumentException>(() => new TimeRange(start, end));
    }
}