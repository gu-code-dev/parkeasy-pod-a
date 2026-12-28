using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public sealed class SensorEventConfiguration : IEntityTypeConfiguration<SensorEvent>
{
    public void Configure(EntityTypeBuilder<SensorEvent> builder)
    {
        builder.ToTable("SensorEvents");

        // Primary Key
        builder.HasKey(e => e.Id);

        builder.Property(e => e.Id)
            .ValueGeneratedNever();

        // Slot Foreign Key
        builder.Property(e => e.SlotId)
            .IsRequired();

        builder.Property(e => e.OccurredAt)
            .IsRequired();

        builder.Property(e => e.IsOccupied)
            .IsRequired();

        builder.HasOne<Slot>()
            .WithMany()
            .HasForeignKey(e => e.SlotId)
            .OnDelete(DeleteBehavior.Restrict);

        // Composite index for slot sensor history queries
        builder.HasIndex(e => new { e.SlotId, e.OccurredAt })
            .HasDatabaseName("IX_SensorEvents_SlotId_OccurredAt");
    }
}