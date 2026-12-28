
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public class InvoiceConfiguration : IEntityTypeConfiguration<Invoice>
{
    public void Configure(EntityTypeBuilder<Invoice> builder)
    {
        builder.ToTable("Invoices");

        // Primary Key
        builder.HasKey(i => i.Id);

        builder.Property(i => i.Id)
            .ValueGeneratedNever();

        // Booking ID
        builder.Property(i => i.BookingId)
            .IsRequired();

        // Invoice Issue Date
        builder.Property(i => i.IssuedAt)
            .IsRequired();

        // One Booking can have only one Invoice
        builder.HasOne<Booking>()
            .WithOne(b => b.Invoice)
            .HasForeignKey<Invoice>(i => i.BookingId)
            .OnDelete(DeleteBehavior.Restrict);

        // Money Value Object
        builder.OwnsOne(i => i.Total, money =>
        {
            money.WithOwner();

            money.Property(m => m.Amount)
                .HasColumnName("TotalAmount")
                .HasPrecision(18, 2)
                .IsRequired();

            money.Property(m => m.Currency)
                .HasColumnName("Currency")
                .HasMaxLength(3)
                .IsRequired();
        });

        // Unique Booking ID
        builder.HasIndex(i => i.BookingId)
            .IsUnique();
    }
}