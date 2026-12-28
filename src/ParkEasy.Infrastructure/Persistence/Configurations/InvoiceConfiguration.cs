using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ParkEasy.Domain.Entities;

namespace ParkEasy.Infrastructure.Persistence.Configurations;

public sealed class InvoiceConfiguration : IEntityTypeConfiguration<Invoice>
{
    public void Configure(EntityTypeBuilder<Invoice> b)
    {
        // Database level guard: bill amount negative nahi ho sakta.
        b.ToTable("Invoices", t =>
            t.HasCheckConstraint("CK_Invoice_TotalNonNegative", "[TotalAmount] >= 0"));

        b.HasKey(x => x.Id);

        b.Property(x => x.BookingId)
            .IsRequired();

        b.Property(x => x.IssuedAt)
            .IsRequired();

        // Ek booking pe sirf ek hi invoice ban sakta hai.
        b.HasIndex(x => x.BookingId)
            .IsUnique()
            .HasDatabaseName("IX_Invoices_BookingId");

        // Money value object ko same Invoices table mein do columns (decimal(18,2) aur currency) mein map kar rahe hain.
        b.OwnsOne(x => x.Total, m =>
        {
            m.Property(p => p.Amount)
                .HasColumnName("TotalAmount")
                .HasPrecision(18, 2)
                .IsRequired();

            m.Property(p => p.Currency)
                .HasColumnName("TotalCurrency")
                .HasMaxLength(3)
                .IsRequired();
        });

        b.Navigation(x => x.Total).IsRequired();
    }
}
