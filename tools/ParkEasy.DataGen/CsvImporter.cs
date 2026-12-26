using System.Globalization;

using ParkEasy.DataGen.Models;

namespace ParkEasy.DataGen;

public static class CsvImporter
{
    public static IEnumerable<BookingRecord> ReadBookings(string path)
    {
        int lineNumber = 0;

        foreach (string line in File.ReadLines(path))
        {
            lineNumber++;

            if (lineNumber == 1)
                continue;

            string[] fields = line.Split(',');

            if (fields.Length != 8 ||
                !int.TryParse(fields[0], out int bookingId) ||
                !int.TryParse(fields[1], out int lotId) ||
                !int.TryParse(fields[2], out int slotId) ||
                !DateTime.TryParseExact(fields[4],
                    "yyyy-MM-dd HH:mm:ss",
                    CultureInfo.InvariantCulture,
                    DateTimeStyles.None, out DateTime entry) ||
                !DateTime.TryParseExact(fields[5],
                    "yyyy-MM-dd HH:mm:ss",
                    CultureInfo.InvariantCulture,
                    DateTimeStyles.None, out DateTime exit) ||
                !bool.TryParse(fields[6], out bool isFestival) ||
                !bool.TryParse(fields[7], out bool isRainy) ||
                bookingId <= 0 ||
                lotId <= 0 ||
                slotId <= 0 ||
                (fields[3] != "Car" && fields[3] != "TwoWheeler") ||
                exit <= entry)
            {
                Console.Error.WriteLine(
                    $"Invalid booking at line {lineNumber}. Skipping.");

                continue;
            }

            yield return new BookingRecord(
                bookingId,
                lotId,
                slotId,
                fields[3],
                entry,
                exit,
                isFestival,
                isRainy
            );
        }
    }
}