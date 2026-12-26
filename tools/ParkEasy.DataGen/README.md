# ParkEasy Data Generator and Sensor Simulator

## Overview

The ParkEasy Data Generator creates synthetic parking
history and sensor events for testing, analytics,
and machine learning.

Implemented as part of GitHub Issue #5.

## Features

- Generate 12 months of synthetic parking history.
- Generate Office, Mall, and Residential parking data.
- Deterministic data generation using a configurable seed.
- Weekday office arrival peaks at 10 AM.
- Saturday evening mall arrival peaks.
- Residential evening and overnight demand.
- Festival car demand increased by 30%.
- Rainy-day two-wheeler demand reduced by 50%.
- Prevention of overlapping parking slot bookings.
- CSV generation and validation.
- Asynchronous sensor event replay.
- Memory-efficient sensor CSV streaming.
- LINQ-based parking statistics.
- Hourly occupancy charts.
- Configurable simulation using the Options pattern.

## Technology Stack

- C#
- .NET 10
- LINQ
- Dependency Injection
- Options Pattern
- Async Streams
- xUnit

## Project Structure

```text
ParkEasy.DataGen/
├── Configuration/
│   └── DataGenOptions.cs
├── Models/
│   ├── ParkingLotData.cs
│   ├── ParkingBooking.cs
│   └── SensorEvent.cs
├── Services/
│   ├── HistoryGenerator.cs
│   ├── CsvWriter.cs
│   ├── CsvImporter.cs
│   ├── SensorSimulator.cs
│   └── SummaryService.cs
├── appsettings.json
├── ParkEasy.DataGen.csproj
├── Program.cs
└── README.md
```

## Prerequisites

- .NET 10 SDK
- Git
- PowerShell or another compatible terminal

Run all commands from the repository root.

## Available Commands

### Generate Parking History

```powershell
dotnet run --project tools/ParkEasy.DataGen -- generate --seed 42 --out data/generated
```

### Display Help

```powershell
dotnet run --project tools/ParkEasy.DataGen -- help
```

### Replay Sensor Events

Generate the dataset before running the simulator.

```powershell
dotnet run --project tools/ParkEasy.DataGen -- simulate
```

Press Ctrl+C to stop the simulation.

### Accelerated Sensor Simulation

```powershell
$env:DataGen__SensorReplaySpeed = "3600"

dotnet run --project tools/ParkEasy.DataGen -- simulate

Remove-Item Env:DataGen__SensorReplaySpeed
```

A replay speed of 3600 means that one historical hour
is replayed in approximately one second.

### Import and Validate Bookings

```powershell
dotnet run --project tools/ParkEasy.DataGen -- import data/generated/bookings.csv
```

### Display Parking Summary

```powershell
dotnet run --project tools/ParkEasy.DataGen -- summary
```

## Configuration

Configuration is managed through appsettings.json.

| Property | Default |
|---|---|
| Seed | 42 |
| Months | 12 |
| StartDate | 2025-01-01 |
| LotCount | 3 |
| SlotsPerLot | 100 |
| OutputDirectory | data/generated |
| SensorReplaySpeed | 1.0 |

The generate command supports overriding the seed
and output directory through command-line arguments.

The simulator reads sensor_events.csv from the
configured output directory.

## Generated CSV Files

| File | Description |
|---|---|
| lots.csv | Parking lot details |
| bookings.csv | Historical parking bookings |
| sensor_events.csv | Parking entry and exit events |

Large generated datasets are excluded from Git.

Small sample datasets are available in data/sample/.

## Verified Results

Using seed 42 and the default 12-month configuration:

| Metric | Result |
|---|---:|
| Parking lots | 3 |
| Parking slots | 300 |
| Bookings | 233296 |
| Sensor events | 466592 |
| Average parking duration | 300.08 minutes |
| Festival bookings | 4897 |
| Rainy-day bookings | 37915 |

## Parking Demand Patterns

| Parking type | Verified arrival peak |
|---|---|
| Office on weekdays | 10:00 |
| Mall on Saturdays | 18:00 |
| Residential | 18:00 |

## Peak Hourly Occupancy

| Parking type | Peak hour | Occupancy |
|---|---|---:|
| Office | 11:00 | 67.03% |
| Mall | 18:00 | 68.64% |
| Residential | 21:00 | 90.85% |
| Combined | 20:00 | 60.10% |

Arrival demand and occupancy are different measurements
because vehicles may remain parked for several hours.

## Automated Testing

Run DataGen-specific unit tests:

```powershell
dotnet test tests/ParkEasy.UnitTests/ParkEasy.UnitTests.csproj --filter "FullyQualifiedName~ParkEasy.UnitTests.DataGen"
```

Verified test results:

| Test class | Passed |
|---|---:|
| HistoryGeneratorTests | 8 |
| CsvTests | 4 |
| SensorSimulatorTests | 4 |
| SensorStreamingTests | 6 |
| Total | 22 |

## Design Decisions and Limitations

- Data is synthetic and does not represent actual
  parking observations.
- Festival dates are configured in the generator
  for the simulated 2025 Diwali week.
- Festival and rain multipliers modify arrival
  probabilities, not guaranteed booking counts.
- Sensor replay streams chronological CSV records
  without loading the entire file into memory.
- History generation and booking import currently
  retain collections in memory.
- CSV parsing supports the generated unquoted
  CSV format.
- Occupancy calculations use the observed dataset
  date range.

## Related Issue

GitHub Issue #5 - Parking History Generator
and Sensor Simulator.

## AI Assistance

ChatGPT was used to assist with implementation,
debugging, test development, and documentation.