using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Metadata;
using Microsoft.EntityFrameworkCore.Migrations;

using ParkEasy.Domain.Entities;
using ParkEasy.Infrastructure.Persistence;

namespace ParkEasy.IntegrationTests;

public sealed class SchemaConfigurationTests
{
    private static ParkEasyDbContext CreateDbContext()
    {
        DbContextOptions<ParkEasyDbContext> options = new DbContextOptionsBuilder<ParkEasyDbContext>()
            .UseSqlServer("Server=(localdb)\\MSSQLLocalDB;Database=ParkEasyDb_DesignCheck;Trusted_Connection=True;")
            .Options;

        return new ParkEasyDbContext(options);
    }

    [Fact]
    public void Model_ContainsAllExpectedEntitiesAndTables()
    {
        using ParkEasyDbContext db = CreateDbContext();

        Dictionary<Type, string> expectedTables = new()
        {
            [typeof(Lot)] = "Lots",
            [typeof(Level)] = "Levels",
            [typeof(Slot)] = "Slots",
            [typeof(Vehicle)] = "Vehicles",
            [typeof(Booking)] = "Bookings",
            [typeof(Invoice)] = "Invoices",
            [typeof(SensorEvent)] = "SensorEvents"
        };

        foreach ((Type entityType, string expectedTable) in expectedTables)
        {
            IEntityType? metadata = db.Model.FindEntityType(entityType);
            Assert.NotNull(metadata);
            Assert.Equal(expectedTable, metadata.GetTableName());
        }
    }

    [Fact]
    public void Model_HasNoPendingChangesFromMigrations()
    {
        using ParkEasyDbContext db = CreateDbContext();
        Assert.False(db.Database.HasPendingModelChanges());
    }

    [Fact]
    public void Booking_HasCheckConstraintTimeRangeMappingStatusStringAndIgnoredDomainEvents()
    {
        using ParkEasyDbContext db = CreateDbContext();
        IEntityType booking = db.GetService<IDesignTimeModel>().Model.FindEntityType(typeof(Booking))!;

        ICheckConstraint constraint = Assert.Single(
            booking.GetCheckConstraints(),
            c => c.Name == "CK_Bookings_EndTime_After_StartTime");
        Assert.Equal("[EndTime] > [StartTime]", constraint.Sql);

        IProperty statusProperty = booking.FindProperty(nameof(Booking.Status))!;
        Assert.Equal(30, statusProperty.GetMaxLength());
        Assert.Equal("nvarchar(30)", statusProperty.GetColumnType());
        Assert.False(statusProperty.IsNullable);

        IComplexProperty window = booking.FindComplexProperty(nameof(Booking.Window))!;
        IProperty start = window.ComplexType.FindProperty("Start")!;
        IProperty end = window.ComplexType.FindProperty("End")!;
        Assert.Equal("StartTime", start.GetColumnName());
        Assert.Equal("EndTime", end.GetColumnName());
        Assert.False(start.IsNullable);
        Assert.False(end.IsNullable);

        Assert.Null(booking.FindProperty(nameof(Booking.DomainEvents)));
        Assert.Null(booking.FindNavigation(nameof(Booking.DomainEvents)));
    }

    [Fact]
    public void Slot_HasRowVersionConcurrencyToken()
    {
        using ParkEasyDbContext db = CreateDbContext();
        IEntityType slot = db.Model.FindEntityType(typeof(Slot))!;

        IProperty? rowVersion = slot.FindProperty("RowVersion");
        Assert.NotNull(rowVersion);
        Assert.True(rowVersion.IsConcurrencyToken);
        Assert.Equal(ValueGenerated.OnAddOrUpdate, rowVersion.ValueGenerated);
        Assert.Equal("rowversion", rowVersion.GetColumnType());
    }

    [Fact]
    public void Invoice_MapsMoneyAsDecimal18Scale2AndCurrencyMaxLength3()
    {
        using ParkEasyDbContext db = CreateDbContext();
        INavigation totalNav = db.Model.FindEntityType(typeof(Invoice))!.FindNavigation(nameof(Invoice.Total))!;
        IEntityType moneyType = totalNav.TargetEntityType;

        IProperty amount = moneyType.FindProperty("Amount")!;
        IProperty currency = moneyType.FindProperty("Currency")!;

        Assert.Equal("TotalAmount", amount.GetColumnName());
        Assert.Equal(18, amount.GetPrecision());
        Assert.Equal(2, amount.GetScale());
        Assert.Equal("Currency", currency.GetColumnName());
        Assert.Equal(3, currency.GetMaxLength());
    }

    [Fact]
    public void AllForeignKeys_UseRestrictDeleteBehavior()
    {
        using ParkEasyDbContext db = CreateDbContext();

        List<IForeignKey> foreignKeys = db.Model.GetEntityTypes()
            .SelectMany(e => e.GetForeignKeys())
            .Where(fk => !fk.IsOwnership)
            .ToList();

        Assert.NotEmpty(foreignKeys);

        foreach (IForeignKey fk in foreignKeys)
        {
            Assert.Equal(DeleteBehavior.Restrict, fk.DeleteBehavior);
        }
    }

    [Fact]
    public void RequiredUniqueAndCompositeIndexes_AreConfigured()
    {
        using ParkEasyDbContext db = CreateDbContext();

        AssertUniqueIndex(db, typeof(Level), nameof(Level.LotId), nameof(Level.Number));
        AssertUniqueIndex(db, typeof(Slot), nameof(Slot.LevelId), nameof(Slot.Code));
        AssertUniqueIndex(db, typeof(Vehicle), nameof(Vehicle.LicensePlate));
        AssertUniqueIndex(db, typeof(Invoice), nameof(Invoice.BookingId));

        IEntityType sensorEvent = db.Model.FindEntityType(typeof(SensorEvent))!;
        IIndex sensorIndex = Assert.Single(
            sensorEvent.GetIndexes(),
            i => i.GetDatabaseName() == "IX_SensorEvents_SlotId_OccurredAt");
        Assert.Equal(
            new[] { nameof(SensorEvent.SlotId), nameof(SensorEvent.OccurredAt) },
            sensorIndex.Properties.Select(p => p.Name));
    }

    [Fact]
    public void MigrationScript_ContainsOverlapIndexCheckConstraintAndRowVersion()
    {
        using ParkEasyDbContext db = CreateDbContext();
        IMigrator migrator = db.GetService<IMigrator>();
        string sql = migrator.GenerateScript();

        Assert.Contains("CK_Bookings_EndTime_After_StartTime", sql);
        Assert.Contains("[EndTime] > [StartTime]", sql);
        Assert.Contains("CREATE INDEX [IX_Bookings_SlotId_StartTime_EndTime] ON [Bookings] ([SlotId], [StartTime], [EndTime]);", sql);
        Assert.Contains("CREATE INDEX [IX_SensorEvents_SlotId_OccurredAt] ON [SensorEvents] ([SlotId], [OccurredAt]);", sql);
        Assert.Contains("[RowVersion] rowversion", sql);
    }

    private static void AssertUniqueIndex(ParkEasyDbContext db, Type entityType, params string[] expectedProperties)
    {
        IEntityType metadata = db.Model.FindEntityType(entityType)!;
        IIndex? index = metadata.GetIndexes()
            .FirstOrDefault(i => i.IsUnique && i.Properties.Select(p => p.Name).SequenceEqual(expectedProperties));

        Assert.NotNull(index);
    }
}