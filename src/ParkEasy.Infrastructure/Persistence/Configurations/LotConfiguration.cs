using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public sealed class LotConfiguration : IEntityTypeConfiguration<Lot>
{
    public void Configure(EntityTypeBuilder<Lot> b)
    {
        b.ToTable("Lots");

        b.HasKey(x => x.Id);

        b.Property(x => x.Name)
            .IsRequired()
            .HasMaxLength(150);

        b.Property(x => x.Address)
            .IsRequired()
            .HasMaxLength(300);

        // Lot delete hone par uske saare Levels delete honge (Cascade).
        b.HasMany(x => x.Levels)
            .WithOne()
            .HasForeignKey(l => l.LotId)
            .OnDelete(DeleteBehavior.Cascade);

        // Levels read-only wrapper hai, isliye EF Core ko private _levels field use karne bol rahe hain.
        b.Navigation(x => x.Levels)
            .UsePropertyAccessMode(PropertyAccessMode.Field);
    }
}
