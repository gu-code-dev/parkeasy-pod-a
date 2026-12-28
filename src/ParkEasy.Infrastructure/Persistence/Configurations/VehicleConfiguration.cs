


using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public class VehicleConfiguration : IEntityTypeConfiguration<Vehicle>
{
    public void Configure(EntityTypeBuilder<Vehicle> builder)
    {
        builder.ToTable("Vehicles");

        // Primary Key
        builder.HasKey(v => v.Id);

        builder.Property(v => v.Id)
            .ValueGeneratedNever();

        // License Plate
        builder.Property(v => v.LicensePlate)
            .IsRequired()
            .HasMaxLength(20);

        // Unique License Plate
        builder.HasIndex(v => v.LicensePlate)
            .IsUnique()
            .HasDatabaseName("IX_Vehicles_LicensePlate");
    }
}