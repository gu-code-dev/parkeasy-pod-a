using System.Globalization;

using ParkEasy.DataGen.Models;

namespace ParkEasy.DataGen.Services;

public sealed class CsvImporter
{
    public (
        List<ParkingBooking> Bookings,
        List<string> Errors
    ) ImportBookings(string filePath)
    {
        var bookings = new List<ParkingBooking>();
        var errors = new List<string>();
        var bookingIds = new HashSet<Guid>();

        if (!File.Exists(filePath))
        {
            errors.Add($"File not found: {filePath}");

            return (bookings, errors);
        }

        using var reader = new StreamReader(filePath);

        string? header = reader.ReadLine();

        const string expectedHeader =
            "BookingId,LotId,SlotId,VehicleNumber," +
            "VehicleType,EntryTime,ExitTime," +
            "IsFestival,IsRainy,DurationMinutes";

        if (header != expectedHeader)
        {
            errors.Add("Invalid CSV header.");

            return (bookings, errors);
        }

        int lineNumber = 1;

        string? line;

        while ((line = reader.ReadLine()) != null)
        {
            lineNumber++;

            string[] columns = line.Split(',');

            if (columns.Length != 10)
            {
                errors.Add(
                    $"Line {lineNumber}: Invalid column count."
                );

                continue;
            }

            if (!Guid.TryParse(columns[0], out Guid bookingId) ||
                !Guid.TryParse(columns[1], out Guid lotId) ||
                !Guid.TryParse(columns[2], out Guid slotId))
            {
                errors.Add(
                    $"Line {lineNumber}: Invalid GUID."
                );

                continue;
            }

            if (bookingId == Guid.Empty ||
                lotId == Guid.Empty ||
                slotId == Guid.Empty)
            {
                errors.Add(
                    $"Line {lineNumber}: Empty GUID."
                );

                continue;
            }

            if (string.IsNullOrWhiteSpace(columns[3]) ||
                string.IsNullOrWhiteSpace(columns[4]))
            {
                errors.Add(
                    $"Line {lineNumber}: Missing vehicle details."
                );

                continue;
            }

            if (!DateTime.TryParseExact(
                    columns[5],
                    "O",
                    CultureInfo.InvariantCulture,
                    DateTimeStyles.RoundtripKind,
                    out DateTime entryTime) ||

                !DateTime.TryParseExact(
                    columns[6],
                    "O",
                    CultureInfo.InvariantCulture,
                    DateTimeStyles.RoundtripKind,
                    out DateTime exitTime))
            {
                errors.Add(
                    $"Line {lineNumber}: Invalid date or time."
                );

                continue;
            }

            if (exitTime <= entryTime)
            {
                errors.Add(
                    $"Line {lineNumber}: Exit must be after entry."
                );

                continue;
            }

            if (!bool.TryParse(columns[7], out bool isFestival) ||
                !bool.TryParse(columns[8], out bool isRainy))
            {
                errors.Add(
                    $"Line {lineNumber}: Invalid boolean value."
                );

                continue;
            }

            if (!double.TryParse(
                    columns[9],
                    NumberStyles.Float,
                    CultureInfo.InvariantCulture,
                    out double duration) ||

                !double.IsFinite(duration) ||

                Math.Abs(
                    duration - (exitTime - entryTime).TotalMinutes
                ) > 0.01)
            {
                errors.Add(
                    $"Line {lineNumber}: Invalid duration."
                );

                continue;
            }

            if (!bookingIds.Add(bookingId))
            {
                errors.Add(
                    $"Line {lineNumber}: Duplicate booking ID."
                );

                continue;
            }

            bookings.Add(new ParkingBooking(
                bookingId,
                lotId,
                slotId,
                columns[3],
                columns[4],
                entryTime,
                exitTime,
                isFestival,
                isRainy
            ));
        }

        return (bookings, errors);
    }

    // Read sensor events without loading the entire CSV into memory.

    public IEnumerable<SensorEvent> ReadSensorEvents(string filePath)
    {
        if (!File.Exists(filePath))
        {
            throw new FileNotFoundException(
                "Sensor CSV file not found.",
                filePath
            );
        }

        using var lines = File.ReadLines(filePath).GetEnumerator();

        const string expectedHeader =
            "EventId,LotId,SlotId,Timestamp,IsOccupied";

        if (!lines.MoveNext() || lines.Current != expectedHeader)
        {
            throw new InvalidDataException(
                "Invalid sensor CSV header."
            );
        }

        int lineNumber = 1;

        DateTime? previousTimestamp = null;

        while (lines.MoveNext())
        {
            lineNumber++;

            string[] columns = lines.Current.Split(',');

            // Validate sensor event fields.

            if (columns.Length != 5 ||
                !Guid.TryParse(columns[0], out Guid eventId) ||
                !Guid.TryParse(columns[1], out Guid lotId) ||
                !Guid.TryParse(columns[2], out Guid slotId) ||

                !DateTime.TryParseExact(
                    columns[3],
                    "O",
                    CultureInfo.InvariantCulture,
                    DateTimeStyles.RoundtripKind,
                    out DateTime timestamp) ||

                !bool.TryParse(
                    columns[4],
                    out bool isOccupied))
            {
                throw new InvalidDataException(
                    $"Line {lineNumber}: Invalid sensor event."
                );
            }

            // Reject empty IDs.

            if (eventId == Guid.Empty ||
                lotId == Guid.Empty ||
                slotId == Guid.Empty)
            {
                throw new InvalidDataException(
                    $"Line {lineNumber}: Empty GUID."
                );
            }

            // Verify chronological ordering.

            if (previousTimestamp.HasValue &&
                timestamp < previousTimestamp.Value)
            {
                throw new InvalidDataException(
                    $"Line {lineNumber}: Events are not chronological."
                );
            }

            previousTimestamp = timestamp;

            // Return one sensor event at a time.

            yield return new SensorEvent(
                eventId,
                lotId,
                slotId,
                timestamp,
                isOccupied
            );
        }
    }
}