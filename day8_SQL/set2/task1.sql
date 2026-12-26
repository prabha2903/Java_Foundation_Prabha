USE airline_booking;

DROP PROCEDURE IF EXISTS sp_book_seat;

DELIMITER //
-- TASK 1: Atomic seat booking transaction
CREATE PROCEDURE sp_book_seat(
    IN p_flight_id VARCHAR(10),
    IN p_seat_no VARCHAR(5),
    IN p_passenger_name VARCHAR(100),
    IN p_fare DECIMAL(10, 2)
)
BEGIN
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT status INTO v_status
    FROM seats
    WHERE flight_id = p_flight_id AND seat_no = p_seat_no
    FOR UPDATE;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking failed: Seat does not exist.';
    END IF;

    IF v_status <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking failed: Seat is already BOOKED.';
    END IF;

    INSERT INTO bookings (flight_id, seat_no, passenger_name, fare)
    VALUES (p_flight_id, p_seat_no, p_passenger_name, p_fare);

    UPDATE seats
    SET status = 'BOOKED'
    WHERE flight_id = p_flight_id AND seat_no = p_seat_no;

    COMMIT;
END //

DELIMITER ;

CALL sp_book_seat('AI-101', '12A', 'Rohan Malhotra', 8200.00);

SELECT * FROM seats WHERE flight_id = 'AI-101';
SELECT * FROM bookings WHERE flight_id = 'AI-101';