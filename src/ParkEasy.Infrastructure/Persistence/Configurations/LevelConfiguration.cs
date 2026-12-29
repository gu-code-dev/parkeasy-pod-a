using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public sealed class LevelConfiguration : IEntityTypeConfiguration<Level>
{
    public void Configure(EntityTypeBuilder<Level> b)
    {
        // Database level pe guard: floor number negative nahi ho sakta.
        b.ToTable("Levels", t =>
            t.HasCheckConstraint("CK_Level_NumberNonNegative", "[Number] >= 0"));

        b.HasKey(x => x.Id);

        b.Property(x => x.LotId)
            .IsRequired();

        b.Property(x => x.Number)
            .IsRequired();

        // Ek hi Lot mein duplicate floor number allowed nahi hai.
        b.HasIndex(x => new { x.LotId, x.Number })
            .IsUnique()
            .HasDatabaseName("IX_Levels_LotId_Number");

        // Level delete hone par uske saare Slots delete honge (Cascade).
        b.HasMany(x => x.Slots)
            .WithOne()
            .HasForeignKey(s => s.LevelId)
            .OnDelete(DeleteBehavior.Cascade);

        // Slots read-only wrapper hai, isliye EF Core ko private _slots field use karne bol rahe hain.
        b.Navigation(x => x.Slots)
            .UsePropertyAccessMode(PropertyAccessMode.Field);
    }
}