# Day 8 - Set 2: Airline Seat Booking Notes

## 1. `READ COMMITTED` vs `SERIALIZABLE` (Two Sessions on Seat `12C`)

| Step | `READ COMMITTED` (no lock hint) | `SERIALIZABLE` (bare `SELECT`) | `UPDLOCK, HOLDLOCK` (`usp_BookSeat`) |
|------|---------------------------------|--------------------------------|--------------------------------------|
| T1 | Session A reads `'Available'` (S-lock released right away). | Session A reads `'Available'` (keeps S-lock until commit). | Session A reads `'Available'` (takes U-lock until commit). |
| T2 | Session B also reads `'Available'`. | Session B also reads `'Available'` (S-locks don't block each other). | Session B blocks waiting for A's U-lock. |
| T3 | Both insert bookings and mark seat `'Booked'` (double booking). | Both try `UPDATE` (need X-lock while the other holds S-lock) -> deadlock (Error `1205`). | Session A inserts booking, sets `'Booked'`, and commits. |
| T4 | Two passengers end up on seat `12C`. | Data stays valid, but victim has to retry Error `1205`. | Session B unblocks, sees `'Booked'`, throws error `51002` (no deadlock). |

A `UNIQUE` filtered index on `Bookings(seat_id)` for confirmed bookings is also a good extra safeguard.

## 2. `RANK()` vs `DENSE_RANK()` & Running Revenue (`ranking_report.sql`)

Both flights have tied fares (`7,500.00` on `AI101`; `5,200.00` on `AI204`).

| flight_no | booking_id | full_name | fare_paid | `RANK()` | `DENSE_RANK()` | running_revenue |
|-----------|------------|-----------|-----------|----------|----------------|-----------------|
| AI101 | 101 | Asha | 15000.00 | 1 | 1 | 15000.00 |
| AI101 | 102 | Bala | 7500.00 | **2** | **2** | 22500.00 |
| AI101 | 103 | Chitra | 7500.00 | **2** | **2** | 30000.00 |
| AI101 | 104 | Dev | 5000.00 | **4** *(gap)* | **3** *(no gap)* | 35000.00 |
| AI204 | 201 | Esha | 12000.00 | 1 | 1 | 12000.00 |
| AI204 | 202 | Farhan | 5200.00 | **2** | **2** | 17200.00 |
| AI204 | 203 | Gita | 5200.00 | **2** | **2** | 22400.00 |
| AI204 | 204 | Hari | 4800.00 | **4** *(gap)* | **3** *(no gap)* | 27200.00 |

- `RANK()` skips numbers after a tie (`1, 2, 2, 4`).
- `DENSE_RANK()` leaves no gaps (`1, 2, 2, 3`).
- `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` adds row-by-row even for tied fares (default `RANGE` would add both tied rows at once).
