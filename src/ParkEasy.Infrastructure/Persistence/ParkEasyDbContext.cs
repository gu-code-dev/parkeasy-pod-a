using Microsoft.EntityFrameworkCore;

using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence;

public class ParkEasyDbContext : DbContext
{
    public ParkEasyDbContext(DbContextOptions<ParkEasyDbContext> options)
        : base(options)
    {
    }

    public DbSet<Booking> Bookings => Set<Booking>();
    public DbSet<Invoice> Invoices => Set<Invoice>();
    public DbSet<Lot> Lots => Set<Lot>();
    public DbSet<Level> Levels => Set<Level>();
    public DbSet<Slot> Slots => Set<Slot>();
    public DbSet<Vehicle> Vehicles => Set<Vehicle>();
    public DbSet<SensorEvent> SensorEvents => Set<SensorEvent>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.ApplyConfigurationsFromAssembly(
            typeof(ParkEasyDbContext).Assembly);
    }
}