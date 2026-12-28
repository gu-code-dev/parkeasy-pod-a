using Microsoft.EntityFrameworkCore;
using ParkEasy.Domain.Entities;
using ParkEasy.Domain.Enums;

namespace ParkEasy.Infrastructure.Persistence;

// DataGen ke lots.csv output se database mein initial Lots, Levels aur Slots seed karta hai.
public static class DbSeeder
{
    private const int SlotsPerLevel = 50;

    private sealed record SeedLotDefinition(string Name, string Type, int Capacity);

    // Default fallback agar DataGen CSV file disk pe na mile (e.g. Docker container ke andar).
    // Yeh data/sample/lots.csv (seed 42) ke exact values se match karta hai.
    private static readonly IReadOnlyList<SeedLotDefinition> DefaultLots =
    [
        new("Office Parking 1", "Office", 100),
        new("Mall Parking 2", "Mall", 100),
        new("Residential Parking 3", "Residential", 100)
    ];

    public static async Task SeedAsync(
        ParkEasyDbContext db,
        string? lotsCsvPath = null,
        CancellationToken cancellationToken = default)
    {
        // Idempotent check: agar pehle se Lots data maujood hai to dubara insert mat karo.
        if (await db.Lots.AnyAsync(cancellationToken))
        {
            return;
        }

        var definitions = LoadLotDefinitions(lotsCsvPath);
        var lots = BuildSeedLots(definitions);

        db.Lots.AddRange(lots);
        await db.SaveChangesAsync(cancellationToken);
    }

    private static IReadOnlyList<SeedLotDefinition> LoadLotDefinitions(string? explicitPath)
    {
        var candidatePaths = explicitPath is not null
            ? new[] { explicitPath }
            :
            [
                Path.Combine("data", "generated", "lots.csv"),
                Path.Combine("data", "sample", "lots.csv")
            ];

        var csvPath = candidatePaths.FirstOrDefault(File.Exists);
        if (csvPath is null)
        {
            return DefaultLots;
        }

        var parsed = ParseLotsCsv(csvPath);
        return parsed.Count > 0 ? parsed : DefaultLots;
    }

    private static List<SeedLotDefinition> ParseLotsCsv(string csvPath)
    {
        var result = new List<SeedLotDefinition>();
        var lines = File.ReadLines(csvPath).Skip(1); // Header skip karo: LotId,Name,Type,Capacity

        foreach (var line in lines)
        {
            if (string.IsNullOrWhiteSpace(line))
            {
                continue;
            }

            var columns = line.Split(',');
            if (columns.Length < 4)
            {
                continue;
            }

            var name = columns[1].Trim();
            var type = columns[2].Trim();

            if (!string.IsNullOrWhiteSpace(name) &&
                !string.IsNullOrWhiteSpace(type) &&
                int.TryParse(columns[3].Trim(), out var capacity) &&
                capacity > 0)
            {
                result.Add(new SeedLotDefinition(name, type, capacity));
            }
        }

        return result;
    }

    private static List<Lot> BuildSeedLots(IReadOnlyList<SeedLotDefinition> definitions)
    {
        var lots = new List<Lot>(definitions.Count);

        foreach (var def in definitions)
        {
            var lot = new Lot(def.Name, $"{def.Type} Zone - ParkEasy Campus");
            var remainingSlots = def.Capacity;
            var levelNumber = 0;

            while (remainingSlots > 0)
            {
                var level = lot.AddLevel(levelNumber);
                var slotsOnThisLevel = Math.Min(SlotsPerLevel, remainingSlots);

                for (var i = 0; i < slotsOnThisLevel; i++)
                {
                    var code = $"L{levelNumber}-{i + 1:000}";
                    level.AddSlot(code, GetSlotType(i));
                }

                remainingSlots -= slotsOnThisLevel;
                levelNumber++;
            }

            lots.Add(lot);
        }

        return lots;
    }

    private static SlotType GetSlotType(int slotIndex) => (slotIndex % 20) switch
    {
        < 4 => SlotType.Compact,   // 20%
        < 14 => SlotType.Standard, // 50%
        < 17 => SlotType.Large,    // 15%
        _ => SlotType.Ev           // 15%
    };
}
