namespace ParkEasy.DataGen.Configuration;

public sealed class DataGenOptions
{
    public int Seed { get; set; } = 42;

    public int Months { get; set; } = 12;

    public DateTime StartDate { get; set; } =
        new DateTime(2025, 1, 1);

    public int LotCount { get; set; } = 3;

    public int SlotsPerLot { get; set; } = 100;

    public string OutputDirectory { get; set; } =
        "data/generated";

    public int SensorIntervalMilliseconds { get; set; } = 1000;

    public double SensorReplaySpeed { get; set; } = 1.0;
}