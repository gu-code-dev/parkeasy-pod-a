using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public sealed class SlotConfiguration : IEntityTypeConfiguration<Slot>
{
    public void Configure(EntityTypeBuilder<Slot> b)
    {
        b.ToTable("Slots");

        b.HasKey(x => x.Id);

        b.Property(x => x.LevelId)
            .IsRequired();

        b.Property(x => x.Code)
            .IsRequired()
            .HasMaxLength(20);

        b.Property(x => x.Type)
            .HasConversion<int>()
            .IsRequired();

        b.Property(x => x.IsOccupied)
            .IsRequired();

        // SQL Server rowversion column: har update pe auto-change hota hai (optimistic concurrency ke liye).
        b.Property(x => x.RowVersion)
            .IsRowVersion();

        // Ek hi Level pe duplicate slot code (e.g. do "B-12") allowed nahi hai.
        b.HasIndex(x => new { x.LevelId, x.Code })
            .IsUnique()
            .HasDatabaseName("IX_Slots_LevelId_Code");
    }
}
