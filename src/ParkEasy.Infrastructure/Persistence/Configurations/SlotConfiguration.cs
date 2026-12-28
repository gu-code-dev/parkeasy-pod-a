
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public class SlotConfiguration : IEntityTypeConfiguration<Slot>
{
    public void Configure(EntityTypeBuilder<Slot> builder)
    {
        builder.ToTable("Slots");

        // Primary Key
        builder.HasKey(s => s.Id);

        builder.Property(s => s.Id)
            .ValueGeneratedNever();

        // Level ID
        builder.Property(s => s.LevelId)
            .IsRequired();

        // Slot Code
        builder.Property(s => s.Code)
            .IsRequired()
            .HasMaxLength(20);

        // Slot Type
        builder.Property(s => s.Type)
            .IsRequired()
            .HasConversion<string>()
            .HasMaxLength(20);

        // Occupancy Status
        builder.Property(s => s.IsOccupied)
            .IsRequired()
            .HasDefaultValue(false);

        // Unique Slot Code within a Level
        builder.HasIndex(s => new { s.LevelId, s.Code })
            .IsUnique();

        // Optimistic Concurrency
        builder.Property<byte[]>("RowVersion")
            .IsRowVersion();
    }
}