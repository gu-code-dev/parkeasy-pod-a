\# Query Plans



\## Query 1: Bookings by Start Time



\### SQL



```sql

SELECT Id, SlotId, StartTime, EndTime

FROM dbo.Bookings

WHERE StartTime >= '2026-12-29'

AND StartTime < '2026-12-30';

```



\### Before indexing



\- Operation: Index Scan

\- Index: IX\_Bookings\_SlotId\_StartTime\_EndTime

\- The existing index starts with SlotId, while the query filters by StartTime.



\### Index added



```sql

CREATE INDEX IX\_Bookings\_StartTime

ON dbo.Bookings (StartTime)

INCLUDE (SlotId, EndTime);

```



The new index allows SQL Server to search directly by StartTime.



\### After indexing



\- Operation: Index Seek

\- Index: IX\_Bookings\_StartTime

\- SQL Server uses the new index to locate the requested date range.



\### Result



The query plan changed from Index Scan to Index Seek.



Both estimated query plans were captured using SET SHOWPLAN\_TEXT ON.

The Bookings table was empty during this comparison, so execution time improvements were not measured.