using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public sealed class BookingConfiguration : IEntityTypeConfiguration<Booking>
{
    public void Configure(EntityTypeBuilder<Booking> b)
    {
        b.ToTable("Bookings", table =>
        {
            // End time must be after start time
            table.HasCheckConstraint(
                "CK_Bookings_EndTime_After_StartTime",
                "[EndTime] > [StartTime]");
        });

        // Primary Key
        b.HasKey(x => x.Id);

        b.Property(x => x.SlotId)
            .IsRequired();

        b.Property(x => x.VehicleId)
            .IsRequired();

        // Booking Status (stored as string to match InitialCreate schema)
        b.Property(x => x.Status)
            .HasConversion<string>()
            .HasMaxLength(30)
            .IsRequired();

        // Booking Time Window (TimeRange readonly record struct -> ComplexProperty)
        b.ComplexProperty(x => x.Window, window =>
        {
            window.Property(w => w.Start)
                .HasColumnName("StartTime")
                .IsRequired();

            window.Property(w => w.End)
                .HasColumnName("EndTime")
                .IsRequired();
        });

        // DomainEvents in-memory collection hai, DB column nahi
        b.Ignore(x => x.DomainEvents);

        // Foreign keys aur delete rules
        b.HasOne<Slot>()
            .WithMany()
            .HasForeignKey(x => x.SlotId)
            .OnDelete(DeleteBehavior.Restrict);

        b.HasOne<Vehicle>()
            .WithMany()
            .HasForeignKey(x => x.VehicleId)
            .OnDelete(DeleteBehavior.Restrict);

        // Invoice one-to-one relationship
        b.HasOne(x => x.Invoice)
            .WithOne()
            .HasForeignKey<Invoice>(i => i.BookingId)
            .OnDelete(DeleteBehavior.Restrict);

        // Note: Composite overlap-search index IX_Bookings_SlotId_StartTime_EndTime
        // (SlotId, StartTime, EndTime) is managed in the EF Core migration because
        // StartTime/EndTime belong to the TimeRange ComplexProperty.
    }
}