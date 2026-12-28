using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public sealed class VehicleConfiguration : IEntityTypeConfiguration<Vehicle>
{
    public void Configure(EntityTypeBuilder<Vehicle> b)
    {
        b.ToTable("Vehicles");

        b.HasKey(x => x.Id);

        b.Property(x => x.LicensePlate)
            .IsRequired()
            .HasMaxLength(20);

        b.Property(x => x.RequiredSlotType)
            .HasConversion<int>()
            .IsRequired();

        // Ek license plate ek hi baar register hogi.
        b.HasIndex(x => x.LicensePlate)
            .IsUnique()
            .HasDatabaseName("IX_Vehicles_LicensePlate");
    }
}
