namespace ParkEasy.DataGen;

public class DataGenOptions
{
    public int Seed { get; set; } = 42;
    public DateTime StartDate { get; set; }
    public int Months { get; set; }
    public string OutputDirectory { get; set; } = "data/generated";
    public double FestivalMultiplier { get; set; }
    public double RainProbability { get; set; }
    public double RainTwoWheelerMultiplier { get; set; }
    public List<ParkingLotOptions> Lots { get; set; } = new();
}

public class ParkingLotOptions
{
    public int Id { get; set; }
    public string Name { get; set; } = "";
    public string Type { get; set; } = "";
    public int Capacity { get; set; }
}