using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ParkEasy.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class BookingReportingIndex : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(@"
    CREATE INDEX IX_Bookings_StartTime
    ON dbo.Bookings (StartTime)
    INCLUDE (SlotId, EndTime);
");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(@"
    DROP INDEX IX_Bookings_StartTime ON dbo.Bookings;
");
        }
    }
}