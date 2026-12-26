USE airline_booking;
-- TASK 3
SELECT 
    flight_id,
    passenger_name,
    seat_no,
    fare,
    RANK() OVER (PARTITION BY flight_id ORDER BY fare DESC) AS fare_rank,
    DENSE_RANK() OVER (PARTITION BY flight_id ORDER BY fare DESC) AS fare_dense_rank
FROM bookings
ORDER BY flight_id, fare DESC, passenger_name;

-- TASK 4
WITH FlightPassengerRanks AS (
    SELECT 
        booking_id,
        flight_id,
        passenger_name,
        seat_no,
        fare,
        RANK() OVER (PARTITION BY flight_id ORDER BY fare DESC) AS fare_rank,
        DENSE_RANK() OVER (PARTITION BY flight_id ORDER BY fare DESC) AS fare_dense_rank
    FROM bookings
)
SELECT 
    flight_id,
    passenger_name,
    seat_no,
    fare,
    fare_rank,
    fare_dense_rank,
    SUM(fare) OVER (
        PARTITION BY flight_id 
        ORDER BY fare DESC, booking_id ASC
    ) AS running_flight_revenue
FROM FlightPassengerRanks
ORDER BY flight_id, fare DESC, booking_id ASC;

-- TASK 5
SELECT 
    b1.booking_id,
    b1.flight_id,
    b1.passenger_name,
    b1.seat_no,
    b1.fare,
    (
        SELECT ROUND(AVG(b2.fare), 2)
        FROM bookings b2
        WHERE b2.flight_id = b1.flight_id
    ) AS flight_avg_fare
FROM bookings b1
WHERE b1.fare > (
    SELECT AVG(b2.fare)
    FROM bookings b2
    WHERE b2.flight_id = b1.flight_id
)
ORDER BY b1.flight_id, b1.fare DESC;
