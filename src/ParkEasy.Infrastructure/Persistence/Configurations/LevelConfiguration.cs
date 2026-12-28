

using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public class LevelConfiguration : IEntityTypeConfiguration<Level>
{
    public void Configure(EntityTypeBuilder<Level> builder)
    {
        builder.ToTable("Levels");

        // Primary Key
        builder.HasKey(l => l.Id);

        builder.Property(l => l.Id)
            .ValueGeneratedNever();

        // Lot ID - Foreign Key
        builder.Property(l => l.LotId)
            .IsRequired();

        builder.HasOne<Lot>()
            .WithMany()
            .HasForeignKey(l => l.LotId)
            .OnDelete(DeleteBehavior.Restrict);

        // Level Number
        builder.Property(l => l.Number)
            .IsRequired();

        // One Level can have multiple Slots
        builder.HasMany(l => l.Slots)
            .WithOne()
            .HasForeignKey(s => s.LevelId)
            .OnDelete(DeleteBehavior.Restrict);

        // Unique level number within a parking lot
        builder.HasIndex(l => new { l.LotId, l.Number })
            .IsUnique();
    }
}