using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public sealed class BookingConfiguration : IEntityTypeConfiguration<Booking>
{
    public void Configure(EntityTypeBuilder<Booking> b)
    {
        // Database level guard: booking end time hamesha start time ke baad hona chahiye.
        b.ToTable("Bookings", t =>
            t.HasCheckConstraint("CK_Booking_EndAfterStart", "[EndTime] > [StartTime]"));

        b.HasKey(x => x.Id);

        b.Property(x => x.SlotId)
            .IsRequired();

        b.Property(x => x.VehicleId)
            .IsRequired();

        b.Property(x => x.StartTime)
            .IsRequired();

        b.Property(x => x.EndTime)
            .IsRequired();

        b.Property(x => x.Status)
            .HasConversion<int>()
            .IsRequired();

        // Window computed property hai (StartTime/EndTime se banti hai), aur DomainEvents sirf in-memory events hain.
        b.Ignore(x => x.Window);
        b.Ignore(x => x.DomainEvents);

        // Composite index: slot aur time range se overlap check fast hota hai (table scan se index seek).
        b.HasIndex(x => new { x.SlotId, x.StartTime, x.EndTime })
            .HasDatabaseName("IX_Bookings_SlotId_StartTime_EndTime");

        // Restrict: slot delete karne se booking history galti se delete na ho.
        b.HasOne<Slot>()
            .WithMany()
            .HasForeignKey(x => x.SlotId)
            .OnDelete(DeleteBehavior.Restrict);

        // Restrict: vehicle delete karne se booking history galti se delete na ho.
        b.HasOne<Vehicle>()
            .WithMany()
            .HasForeignKey(x => x.VehicleId)
            .OnDelete(DeleteBehavior.Restrict);

        // 1-to-1 relation: ek booking ka maximum ek invoice ho sakta hai.
        b.HasOne(x => x.Invoice)
            .WithOne()
            .HasForeignKey<Invoice>(i => i.BookingId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}