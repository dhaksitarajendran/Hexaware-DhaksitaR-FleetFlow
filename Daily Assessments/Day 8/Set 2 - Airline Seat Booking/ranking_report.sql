-- Day 8 - Set 2: Airline fare ranking and running revenue report

USE AirlineBookingDB;
GO

-- Query 1: RANK() vs DENSE_RANK() per flight
SELECT f.flight_no,
       b.booking_id,
       p.full_name,
       b.fare_paid,
       RANK()       OVER (PARTITION BY b.flight_id ORDER BY b.fare_paid DESC) AS fare_rank,
       DENSE_RANK() OVER (PARTITION BY b.flight_id ORDER BY b.fare_paid DESC) AS fare_dense_rank
FROM dbo.Bookings AS b
INNER JOIN dbo.Flights    AS f ON b.flight_id    = f.flight_id
INNER JOIN dbo.Passengers AS p ON b.passenger_id = p.passenger_id
ORDER BY f.flight_no, fare_rank, b.booking_id;
GO

-- Query 2: CTE with running total revenue per flight
WITH RankedBookings AS (
    SELECT f.flight_no,
           b.booking_id,
           p.full_name,
           b.fare_paid,
           RANK()       OVER (PARTITION BY b.flight_id ORDER BY b.fare_paid DESC) AS fare_rank,
           DENSE_RANK() OVER (PARTITION BY b.flight_id ORDER BY b.fare_paid DESC) AS fare_dense_rank,
           SUM(b.fare_paid) OVER (
               PARTITION BY b.flight_id
               ORDER BY b.fare_paid DESC, b.booking_id
               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
           ) AS running_revenue
    FROM dbo.Bookings AS b
    INNER JOIN dbo.Flights    AS f ON b.flight_id    = f.flight_id
    INNER JOIN dbo.Passengers AS p ON b.passenger_id = p.passenger_id
)
SELECT flight_no,
       booking_id,
       full_name,
       fare_paid,
       fare_rank,
       fare_dense_rank,
       running_revenue
FROM RankedBookings
ORDER BY flight_no, fare_rank, booking_id;
GO
