using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public sealed class SensorEventConfiguration : IEntityTypeConfiguration<SensorEvent>
{
    public void Configure(EntityTypeBuilder<SensorEvent> b)
    {
        b.ToTable("SensorEvents");

        b.HasKey(x => x.Id);

        b.Property(x => x.SlotId)
            .IsRequired();

        b.Property(x => x.IsOccupied)
            .IsRequired();

        b.Property(x => x.OccurredAt)
            .IsRequired();

        // Composite index: kisi slot ki latest occupancy readings time ke order mein fast milengi.
        b.HasIndex(x => new { x.SlotId, x.OccurredAt })
            .HasDatabaseName("IX_SensorEvents_SlotId_OccurredAt");

        // Restrict: slot delete karne se sensor telemetry history delete na ho.
        b.HasOne<Slot>()
            .WithMany()
            .HasForeignKey(x => x.SlotId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}