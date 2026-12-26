CREATE DATABASE IF NOT EXISTS airline_booking;
USE airline_booking;

DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS seats;
DROP TABLE IF EXISTS flights;

CREATE TABLE flights (
    flight_id VARCHAR(10) PRIMARY KEY,
    route VARCHAR(100) NOT NULL,
    departure_time DATETIME NOT NULL
) ENGINE=InnoDB;

CREATE TABLE seats (
    seat_id INT AUTO_INCREMENT PRIMARY KEY,
    flight_id VARCHAR(10) NOT NULL,
    seat_no VARCHAR(5) NOT NULL,
    status ENUM('AVAILABLE', 'BOOKED') NOT NULL DEFAULT 'AVAILABLE',
    UNIQUE KEY uq_flight_seat (flight_id, seat_no),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
) ENGINE=InnoDB;

CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    flight_id VARCHAR(10) NOT NULL,
    seat_no VARCHAR(5) NOT NULL,
    passenger_name VARCHAR(100) NOT NULL,
    fare DECIMAL(10, 2) NOT NULL,
    booked_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
) ENGINE=InnoDB;

INSERT INTO flights (flight_id, route, departure_time) VALUES
('AI-101', 'DEL - BOM', '2026-12-28 08:30:00'),
('6E-204', 'BLR - DEL', '2026-12-28 11:15:00');

INSERT INTO seats (flight_id, seat_no, status) VALUES
('AI-101', '12A', 'AVAILABLE'),
('AI-101', '12B', 'BOOKED'),
('AI-101', '12C', 'BOOKED'),
('AI-101', '14A', 'BOOKED'),
('6E-204', '04A', 'BOOKED'),
('6E-204', '04B', 'BOOKED'),
('6E-204', '04C', 'BOOKED');

INSERT INTO bookings (flight_id, seat_no, passenger_name, fare) VALUES
('AI-101', '12B', 'Vikram Rao', 6500.00),
('AI-101', '12C', 'Ananya Nair', 6500.00),
('AI-101', '14A', 'Karthik Iyer', 4800.00),
('6E-204', '04A', 'Meera Joshi', 7200.00),
('6E-204', '04B', 'Siddharth Sen', 5900.00),
('6E-204', '04C', 'Neha Gupta', 5900.00);
