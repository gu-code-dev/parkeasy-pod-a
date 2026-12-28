using Microsoft.EntityFrameworkCore;
using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence;

// EF Core ka main bridge jo C# domain entities ko SQL Server tables se jodta hai.
public sealed class ParkEasyDbContext : DbContext
{
    public ParkEasyDbContext(DbContextOptions<ParkEasyDbContext> options)
        : base(options)
    {
    }

    public DbSet<Lot> Lots => Set<Lot>();
    public DbSet<Level> Levels => Set<Level>();
    public DbSet<Slot> Slots => Set<Slot>();
    public DbSet<Vehicle> Vehicles => Set<Vehicle>();
    public DbSet<Booking> Bookings => Set<Booking>();
    public DbSet<Invoice> Invoices => Set<Invoice>();
    public DbSet<SensorEvent> SensorEvents => Set<SensorEvent>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        // Persistence/Configurations ke andar ki saari IEntityTypeConfiguration<T> classes automatically apply ho jayengi.
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(ParkEasyDbContext).Assembly);
        base.OnModelCreating(modelBuilder);
    }
}
