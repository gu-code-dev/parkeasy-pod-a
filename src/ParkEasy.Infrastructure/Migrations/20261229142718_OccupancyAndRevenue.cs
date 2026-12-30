using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ParkEasy.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class OccupancyAndRevenue : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(@"
    CREATE VIEW dbo.vw_LiveOccupancy AS
    SELECT
        l.Id AS LotId,
        l.Name AS LotName,
        lv.Number AS LevelNumber,
        s.Type AS SlotType,
        COUNT(*) AS TotalSlots,
        SUM(CASE WHEN s.IsOccupied = 1 THEN 1 ELSE 0 END)
            AS OccupiedSlots
    FROM dbo.Lots l
    JOIN dbo.Levels lv ON lv.LotId = l.Id
    JOIN dbo.Slots s ON s.LevelId = lv.Id
    GROUP BY l.Id, l.Name, lv.Number, s.Type;
");
            migrationBuilder.Sql(@"
    CREATE PROCEDURE dbo.sp_DailyRevenue
        @LotId UNIQUEIDENTIFIER,
        @Date DATE
    AS
    BEGIN
        SET NOCOUNT ON;

        SELECT
            COALESCE(SUM(i.TotalAmount), 0) AS DailyRevenue
        FROM dbo.Invoices i
        JOIN dbo.Bookings b ON i.BookingId = b.Id
        JOIN dbo.Slots s ON b.SlotId = s.Id
        JOIN dbo.Levels lv ON s.LevelId = lv.Id
        WHERE lv.LotId = @LotId
            AND i.IssuedAt >= @Date
            AND i.IssuedAt < DATEADD(DAY, 1, @Date);
    END;
");
            migrationBuilder.Sql(@"
    CREATE FUNCTION dbo.fn_TariffFor
    (
        @SlotType NVARCHAR(20),
        @Minutes INT
    )
    RETURNS DECIMAL(18,2)
    AS
    BEGIN
        RETURN
            CASE
                WHEN @Minutes IS NULL OR @Minutes <= 0 THEN NULL
                WHEN @SlotType IN ('Compact', 'Standard')
                    THEN CEILING(@Minutes / 60.0) * 40
                WHEN @SlotType = 'Large'
                    THEN 200
                WHEN @SlotType = 'Ev'
                    THEN CEILING(@Minutes / 60.0) * 40 + 50
                ELSE NULL
            END;
    END;
");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql("DROP VIEW dbo.vw_LiveOccupancy;");
            migrationBuilder.Sql("DROP PROCEDURE dbo.sp_DailyRevenue;");
            migrationBuilder.Sql("DROP FUNCTION dbo.fn_TariffFor;");
        }
    }
}