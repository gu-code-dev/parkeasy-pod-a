namespace ParkEasy.Domain.Entities;

// Poori parking building / location ko represent karta hai (jiske andar multiple Levels hote hain).
public sealed class Lot
{
    // Lot ke saare floors (AddLevel method se hi add honge)
    private readonly List<Level> _levels = [];

    // Lot ki unique ID
    public Guid Id
    {
        get; private set;
    }
    // Parking lot ka naam (e.g. "City Center Parking")
    public string Name
    {
        get; private set;
    }
    // Parking lot ka address
    public string Address
    {
        get; private set;
    }
    // Read-only list taaki bahar se direct modify na ho
    public IReadOnlyCollection<Level> Levels => _levels.AsReadOnly();

    public Lot(string name, string address)
    {
        if (string.IsNullOrWhiteSpace(name))
        {
            throw new ArgumentException("Lot name is required", nameof(name));
        }
        if (string.IsNullOrWhiteSpace(address))
        {
            throw new ArgumentException("Address can not be empty.", nameof(address));
        }
        Id = Guid.NewGuid();
        Name = name.Trim();
        Address = address.Trim();
    }

    public Level AddLevel(int number)
    {
        if (_levels.Any(l => l.Number == number))
        {
            throw new InvalidOperationException($"Level {number} already exists in a Lot '{Name}'");
        }
        var level = new Level(Id, number);
        _levels.Add(level);
        return level;
    }
}