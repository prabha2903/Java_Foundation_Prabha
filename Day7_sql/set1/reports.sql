DROP DATABASE IF EXISTS logistics_db;
CREATE DATABASE logistics_db;
USE logistics_db;

CREATE TABLE hubs (
    hub_id INT AUTO_INCREMENT PRIMARY KEY,
    hub_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE carriers (
    carrier_id INT AUTO_INCREMENT PRIMARY KEY,
    carrier_name VARCHAR(100) NOT NULL,
    service_tier VARCHAR(30) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE employees (
    emp_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    role VARCHAR(50) NOT NULL,
    hub_id INT NOT NULL,
    supervisor_id INT NULL,
    FOREIGN KEY (hub_id) REFERENCES hubs(hub_id),
    FOREIGN KEY (supervisor_id) REFERENCES employees(emp_id)
) ENGINE=InnoDB;

CREATE TABLE shipments (
    shipment_id INT AUTO_INCREMENT PRIMARY KEY,
    tracking_no VARCHAR(20) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    carrier_id INT NULL,
    origin_hub_id INT NOT NULL,
    dest_hub_id INT NOT NULL,
    shipping_cost DECIMAL(10, 2) NOT NULL,
    expected_date DATE NOT NULL,
    delivered_date DATE NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (carrier_id) REFERENCES carriers(carrier_id),
    FOREIGN KEY (origin_hub_id) REFERENCES hubs(hub_id),
    FOREIGN KEY (dest_hub_id) REFERENCES hubs(hub_id)
) ENGINE=InnoDB;

CREATE TABLE delivery_events (
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    shipment_id INT NOT NULL,
    event_status VARCHAR(50) NOT NULL,
    event_time DATETIME NOT NULL,
    FOREIGN KEY (shipment_id) REFERENCES shipments(shipment_id)
) ENGINE=InnoDB;

-- Insert Hubs (Hub 4 has NO outbound shipments)
INSERT INTO hubs (hub_name, city) VALUES
('Chennai Central Hub', 'Chennai'),
('Bengaluru Tech Hub', 'Bengaluru'),
('Mumbai Port Hub', 'Mumbai'),
('Coimbatore South Hub', 'Coimbatore');

-- Insert Carriers (Carrier 4 has NO shipments)
INSERT INTO carriers (carrier_name, service_tier) VALUES
('BlueDart Express', 'Air'),
('Delhivery Surface', 'Road'),
('DTDC Cargo', 'Express'),
('FedEx Regional', 'Air');

-- Insert Customers (Customer 1 shipped to EVERY hub; Customer 4 has NO shipments)
INSERT INTO customers (customer_name, city) VALUES
('Apex Electronics', 'Chennai'),
('Metro Retail', 'Bengaluru'),
('Global Textiles', 'Mumbai'),
('Star Pharma', 'Hyderabad');

-- Insert Employees (Self-referencing supervisor_id)
INSERT INTO employees (emp_name, role, hub_id, supervisor_id) VALUES
('Rajesh Kumar', 'Regional Manager', 1, NULL),
('Anitha Devi', 'Hub Supervisor', 1, 1),
('Suresh Babu', 'Dispatch Executive', 1, 2),
('Karthik Raja', 'Hub Supervisor', 2, 1),
('Meena Kumari', 'Logistics Coordinator', 2, 4);

-- Insert Shipments
INSERT INTO shipments (tracking_no, customer_id, carrier_id, origin_hub_id, dest_hub_id, shipping_cost, expected_date, delivered_date) VALUES
('TRK1001', 1, 1, 1, 1, 4500.00, '2026-12-05', '2026-12-05'), -- On time
('TRK1002', 1, 2, 1, 2, 6200.00, '2026-12-06', '2026-12-10'), -- Delayed 4 days (> 2 days)
('TRK1003', 1, 3, 2, 3, 5100.00, '2026-12-08', '2026-12-11'), -- Delayed 3 days (> 2 days)
('TRK1004', 1, 1, 3, 4, 7800.00, '2026-12-10', '2026-12-10'), -- Customer 1 covered all 4 dest hubs!
('TRK1005', 2, 2, 1, 3, 5500.00, '2026-12-07', '2026-12-11'), -- Delayed 4 days (> 2 days)
('TRK1006', 2, 1, 2, 1, 4800.00, '2026-12-09', '2026-12-10'), -- Delayed 1 day
('TRK1007', 3, 3, 3, 2, 6900.00, '2026-12-12', NULL),         -- In transit (not delivered)
('TRK1008', 3, NULL, 1, 2, 3200.00, '2026-12-15', NULL);      -- Unassigned carrier

-- Insert Delivery Events
INSERT INTO delivery_events (shipment_id, event_status, event_time) VALUES
(1, 'Delivered', '2026-12-05 14:30:00'),
(2, 'Delivered', '2026-12-10 18:00:00'),
(3, 'Delivered', '2026-12-11 11:15:00'),
(4, 'Delivered', '2026-12-10 16:45:00'),
(5, 'Delivered', '2026-12-11 09:20:00'),
(6, 'Delivered', '2026-12-10 13:10:00'),
(7, 'In Transit', '2026-12-12 08:00:00');

-- TASK 1: TEN BUSINESS QUESTIONS (INNER, LEFT, RIGHT & SELF JOINS)

-- Q1. Shipments delayed by more than 2 days with carrier names (INNER JOIN)
SELECT s.tracking_no, c.carrier_name,
       DATEDIFF(s.delivered_date, s.expected_date) AS delay_days
FROM shipments s
INNER JOIN carriers c ON s.carrier_id = c.carrier_id
WHERE DATEDIFF(s.delivered_date, s.expected_date) > 2;

-- Q2. Hubs with no outbound shipments (LEFT JOIN)
SELECT h.hub_id, h.hub_name, h.city
FROM hubs h
LEFT JOIN shipments s ON h.hub_id = s.origin_hub_id
WHERE s.shipment_id IS NULL;

-- Q3. Employees with their supervisors (SELF JOIN)
SELECT e.emp_name AS employee, e.role,
       COALESCE(sup.emp_name, 'Top Management') AS supervisor
FROM employees e
LEFT JOIN employees sup ON e.supervisor_id = sup.emp_id;

-- Q4. All carriers and their shipment counts, including unused carriers (RIGHT JOIN)
SELECT c.carrier_name, COUNT(s.shipment_id) AS total_shipments
FROM shipments s
RIGHT JOIN carriers c ON s.carrier_id = c.carrier_id
GROUP BY c.carrier_id, c.carrier_name;

-- Q5. Shipments with origin and destination hub names (Multiple INNER JOINS)
SELECT s.tracking_no, h1.hub_name AS origin_hub, h2.hub_name AS dest_hub, s.shipping_cost
FROM shipments s
INNER JOIN hubs h1 ON s.origin_hub_id = h1.hub_id
INNER JOIN hubs h2 ON s.dest_hub_id = h2.hub_id;

-- Q6. Customers with no shipments placed yet (LEFT JOIN)
SELECT cu.customer_id, cu.customer_name, cu.city
FROM customers cu
LEFT JOIN shipments s ON cu.customer_id = s.customer_id
WHERE s.shipment_id IS NULL;

-- Q7. Shipments without an assigned carrier (LEFT JOIN)
SELECT s.tracking_no, cu.customer_name, s.shipping_cost
FROM shipments s
INNER JOIN customers cu ON s.customer_id = cu.customer_id
LEFT JOIN carriers c ON s.carrier_id = c.carrier_id
WHERE c.carrier_id IS NULL;

-- Q8. Shipments that have no delivery events logged yet (RIGHT JOIN)
SELECT s.tracking_no, s.expected_date
FROM delivery_events de
RIGHT JOIN shipments s ON de.shipment_id = s.shipment_id
WHERE de.event_id IS NULL;

-- Q9. Colleagues working at the same hub (SELF JOIN)
SELECT e1.emp_name AS employee_1, e2.emp_name AS employee_2, h.hub_name
FROM employees e1
INNER JOIN employees e2 ON e1.hub_id = e2.hub_id AND e1.emp_id < e2.emp_id
INNER JOIN hubs h ON e1.hub_id = h.hub_id;

SELECT s.tracking_no, cu.customer_name,
       COALESCE(c.carrier_name, 'Unassigned') AS carrier,
       COALESCE(de.event_status, 'Pending Dispatch') AS status
FROM shipments s
INNER JOIN customers cu ON s.customer_id = cu.customer_id
LEFT JOIN carriers c ON s.carrier_id = c.carrier_id
LEFT JOIN delivery_events de ON s.shipment_id = de.shipment_id;

-- TASK 2: IN, EXISTS, ANY, AND ALL SUBQUERIES

SELECT cu.customer_id, cu.customer_name
FROM customers cu
WHERE NOT EXISTS (
    SELECT h.hub_id
    FROM hubs h
    WHERE NOT EXISTS (
        SELECT 1
        FROM shipments s
        WHERE s.customer_id = cu.customer_id
          AND s.dest_hub_id = h.hub_id
    )
);

-- 2B. Carriers whose average delay is above the overall average (ALL)
SELECT c.carrier_name,
       ROUND(AVG(DATEDIFF(s.delivered_date, s.expected_date)), 2) AS avg_delay
FROM carriers c
JOIN shipments s ON c.carrier_id = s.carrier_id
WHERE s.delivered_date IS NOT NULL
GROUP BY c.carrier_id, c.carrier_name
HAVING AVG(DATEDIFF(s.delivered_date, s.expected_date)) > ALL (
    SELECT AVG(DATEDIFF(delivered_date, expected_date))
    FROM shipments
    WHERE delivered_date IS NOT NULL
);

SELECT customer_name
FROM customers
WHERE customer_id IN (
    SELECT s.customer_id
    FROM shipments s
    JOIN carriers c ON s.carrier_id = c.carrier_id
    WHERE c.service_tier = 'Air'
);

SELECT tracking_no, shipping_cost
FROM shipments
WHERE shipping_cost > ANY (
    SELECT s.shipping_cost
    FROM shipments s
    JOIN carriers c ON s.carrier_id = c.carrier_id
    WHERE c.carrier_name = 'DTDC Cargo'
);

-- TASK 3: REWRITE TWO SUBQUERIES AS JOINS

SELECT DISTINCT cu.customer_name
FROM customers cu
INNER JOIN shipments s ON cu.customer_id = s.customer_id
INNER JOIN carriers c ON s.carrier_id = c.carrier_id
WHERE c.service_tier = 'Air';

SELECT h.hub_name
FROM hubs h
LEFT JOIN shipments s ON h.hub_id = s.origin_hub_id
WHERE s.shipment_id IS NULL;

-- TASK 4: NESTED SUBQUERY — SECOND-HIGHEST SHIPPING COST PER HUB

SELECT h.hub_name AS origin_hub,
       (
           SELECT MAX(s2.shipping_cost)
           FROM shipments s2
           WHERE s2.origin_hub_id = h.hub_id
           AND s2.shipping_cost < (
SELECT MAX(s3.shipping_cost)
FROM shipments s3
WHERE s3.origin_hub_id = h.hub_id
)
) AS second_highest_cost
FROM hubs h;