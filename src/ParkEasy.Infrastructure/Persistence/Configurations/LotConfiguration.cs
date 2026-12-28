
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public class LotConfiguration : IEntityTypeConfiguration<Lot>
{
    public void Configure(EntityTypeBuilder<Lot> builder)
    {
        builder.ToTable("Lots");

        // Primary Key
        builder.HasKey(l => l.Id);

        builder.Property(l => l.Id)
            .ValueGeneratedNever();

        // Parking Lot Name
        builder.Property(l => l.Name)
            .IsRequired()
            .HasMaxLength(150);

        // Parking Lot Address
        builder.Property(l => l.Address)
            .IsRequired()
            .HasMaxLength(300);

        // One Lot can have multiple Levels
        builder.HasMany(l => l.Levels)
            .WithOne()
            .HasForeignKey(level => level.LotId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}