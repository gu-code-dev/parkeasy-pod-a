namespace ParkEasy.DataGen;

public static class ParkingDemandRules
{
    public static double GetHourlyDemand(string lotType, DateTime time)
    {
        int hour = time.Hour;

        bool isWeekend =
            time.DayOfWeek == DayOfWeek.Saturday ||
            time.DayOfWeek == DayOfWeek.Sunday;

        switch (lotType)
        {
            case "Office":
                if (isWeekend)
                    return 0.10;

                if (hour >= 8 && hour <= 10)
                    return 0.90;

                if (hour >= 11 && hour <= 17)
                    return 0.35;

                return 0.05;

            case "Mall":
                if (hour >= 17 && hour <= 21)
                    return isWeekend ? 0.95 : 0.65;

                if (hour >= 10 && hour < 17)
                    return isWeekend ? 0.60 : 0.35;

                return 0.05;

            case "Residential":
                if (hour >= 18 && hour <= 23)
                    return 0.85;

                if (hour >= 0 && hour <= 6)
                    return 0.10;

                return 0.25;

            default:
                return 0.10;
        }
    }
    public static bool IsFestivalDay(DateTime date)
    {
        DateTime festivalStart = new DateTime(2026, 11, 5);
        DateTime festivalEnd = new DateTime(2026, 11, 11);

        return date.Date >= festivalStart &&
               date.Date <= festivalEnd;
    }

    public static bool IsRainyDay(Random rng, double rainProbability)
    {
        return rng.NextDouble() < rainProbability;
    }

    public static double GetAdjustedDemand(
        double demand,
        string vehicleType,
        bool isFestival,
        bool isRainy,
        DataGenOptions options)
    {
        if (isFestival && vehicleType == "Car")
            demand *= options.FestivalMultiplier;

        if (isRainy && vehicleType == "TwoWheeler")
            demand *= options.RainTwoWheelerMultiplier;

        return demand;
    }
}