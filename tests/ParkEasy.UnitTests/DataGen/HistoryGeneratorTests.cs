using Microsoft.Extensions.Options;

using ParkEasy.DataGen.Configuration;
using ParkEasy.DataGen.Services;

namespace ParkEasy.UnitTests.DataGen;

public sealed class HistoryGeneratorTests
{
    private static HistoryGenerator CreateGenerator(int seed = 42)
    {
        var options = Options.Create(new DataGenOptions
        {
            Seed = seed,
            Months = 1,
            LotCount = 3,
            SlotsPerLot = 10,
            StartDate = new DateTime(2025, 1, 1)
        });

        return new HistoryGenerator(options);
    }

    [Fact]
    public void Generate_ShouldCreateThreeParkingLots()
    {
        var generator = CreateGenerator();

        var result = generator.Generate();

        Assert.Equal(3, result.Lots.Count);
    }

    [Fact]
    public void Generate_ShouldCreateBookings()
    {
        var generator = CreateGenerator();

        var result = generator.Generate();

        Assert.NotEmpty(result.Bookings);
    }

    [Fact]
    public void Generate_ShouldProduceSameDataForSameSeed()
    {
        var first = CreateGenerator(42).Generate();
        var second = CreateGenerator(42).Generate();

        Assert.Equal(first.Lots.ToArray(), second.Lots.ToArray());

        Assert.Equal(
            first.Bookings.ToArray(),
            second.Bookings.ToArray());

        Assert.Equal(
            first.SensorEvents.ToArray(),
            second.SensorEvents.ToArray());
    }

    [Fact]
    public void Generate_ShouldProduceDifferentDataForDifferentSeeds()
    {
        var first = CreateGenerator(42).Generate();
        var second = CreateGenerator(43).Generate();

        Assert.False(
            first.Bookings.SequenceEqual(second.Bookings));
    }

    [Fact]
    public void Generate_ShouldCreateTwoSensorEventsPerBooking()
    {
        var generator = CreateGenerator();

        var result = generator.Generate();

        Assert.Equal(
            result.Bookings.Count * 2,
            result.SensorEvents.Count);
    }

    [Fact]
    public void Generate_ShouldCreateValidBookingTimes()
    {
        var generator = CreateGenerator();

        var result = generator.Generate();

        Assert.All(result.Bookings, booking =>
        {
            Assert.True(
                booking.ExitTime > booking.EntryTime);
        });
    }

    [Fact]
    public void Generate_ShouldKeepBookingsWithinDateRange()
    {
        var generator = CreateGenerator();

        var result = generator.Generate();

        var startDate = new DateTime(2025, 1, 1);
        var endDate = startDate.AddMonths(1);

        Assert.All(result.Bookings, booking =>
        {
            Assert.True(booking.EntryTime >= startDate);
            Assert.True(booking.EntryTime < endDate);
            Assert.True(booking.ExitTime <= endDate);
        });
    }

    [Fact]
    public void Generate_ShouldPreventOverlappingBookings()
    {
        var generator = CreateGenerator();

        var result = generator.Generate();

        var slotGroups = result.Bookings
            .GroupBy(booking => new
            {
                booking.LotId,
                booking.SlotId
            });

        foreach (var group in slotGroups)
        {
            var bookings = group
                .OrderBy(booking => booking.EntryTime)
                .ToList();

            for (int i = 1; i < bookings.Count; i++)
            {
                Assert.True(
                    bookings[i].EntryTime >=
                    bookings[i - 1].ExitTime);
            }
        }
    }
}