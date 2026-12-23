DROP DATABASE IF EXISTS telecom_db;
CREATE DATABASE telecom_db;
USE telecom_db;

CREATE TABLE plans (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    plan_name VARCHAR(100) NOT NULL,
    monthly_fee DECIMAL(10, 2) NOT NULL,
    data_limit_gb DECIMAL(6, 2) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE subscribers (
    subscriber_id INT AUTO_INCREMENT PRIMARY KEY,
    subscriber_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    circle VARCHAR(50) NOT NULL,
    plan_id INT NOT NULL,
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
) ENGINE=InnoDB;

CREATE TABLE call_records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    subscriber_id INT NOT NULL,
    call_date DATE NOT NULL,
    call_minutes INT NOT NULL,
    data_used_gb DECIMAL(6, 2) NOT NULL,
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
) ENGINE=InnoDB;

CREATE TABLE invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    subscriber_id INT NOT NULL,
    bill_month DATE NOT NULL,
    due_date DATE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'UNPAID',
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
) ENGINE=InnoDB;

-- Insert Plans
INSERT INTO plans (plan_name, monthly_fee, data_limit_gb) VALUES
('Basic 299', 299.00, 15.00),
('Super 499', 499.00, 50.00),
('Ultra 799', 799.00, 100.00);

-- Insert Subscribers
INSERT INTO subscribers (subscriber_name, phone_number, circle, plan_id) VALUES
('Arun Kumar', '9840100001', 'Tamil Nadu', 2),
('Priya Sharma', '9840100002', 'Karnataka', 3),
('Vikram Seth', '9840100003', 'Tamil Nadu', 1),
('Sneha Nair', '9840100004', 'Kerala', 2),
('Karthik Raja', '9840100005', 'Tamil Nadu', 3),
('Divya Menon', '9840100006', 'Kerala', 1),
('Ramesh Babu', '9840100007', 'Karnataka', 2),
('Meera Krishnan', '9840100008', 'Tamil Nadu', 1),
('Suresh Raina', '9840100009', 'Maharashtra', 3),
('Ananya Rao', '9840100010', 'Karnataka', 2),
('Rahul Dravid', '9840100011', 'Karnataka', 1),   
('Pooja Hegde', '9840100012', 'Maharashtra', 2); 

INSERT INTO call_records (subscriber_id, call_date, call_minutes, data_used_gb) VALUES
(1, '2026-11-10', 320, 62.50), -- Exceeds Super 499 limit (50 GB)
(2, '2026-11-12', 450, 95.00),
(3, '2026-11-15', 180, 22.00), -- Exceeds Basic 299 limit (15 GB)
(4, '2026-11-18', 210, 40.00),
(5, '2026-11-20', 600, 115.00), -- Exceeds Ultra 799 limit (100 GB)
(6, '2026-12-02', 140, 12.00),
(7, '2026-12-05', 290, 48.00),
(8, '2026-12-08', 95, 14.50),
(9, '2026-12-10', 510, 88.00),
(10, '2026-12-12', 260, 45.00);

INSERT INTO invoices (subscriber_id, bill_month, due_date, amount, status) VALUES
(1, '2026-11-01', '2026-11-20', 599.00, 'UNPAID'),
(2, '2026-11-01', '2026-11-20', 799.00, 'PAID'),
(3, '2026-11-01', '2026-11-25', 399.00, 'UNPAID'), 
(4, '2026-11-01', '2026-11-25', 499.00, 'PAID'),
(5, '2026-11-01', '2026-11-25', 949.00, 'PAID'),
(6, '2026-12-01', '2026-12-20', 299.00, 'UNPAID'), 
(7, '2026-12-01', '2026-12-28', 499.00, 'UNPAID'), 
(8, '2026-12-01', '2026-12-28', 299.00, 'PAID'),
(9, '2026-12-01', '2026-12-28', 799.00, 'PAID'),
(10, '2026-12-01', '2026-12-28', 499.00, 'PAID'),
(11, '2026-12-01', '2026-12-28', 299.00, 'PAID'),
(12, '2026-12-01', '2026-12-28', 499.00, 'PAID');

-- TASK 1: EIGHT CORE TELECOM QUERIES

-- 1.1 Total call minutes per plan
SELECT p.plan_name, COALESCE(SUM(cr.call_minutes), 0) AS total_call_minutes
FROM plans p
LEFT JOIN subscribers s ON p.plan_id = s.plan_id
LEFT JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
GROUP BY p.plan_id, p.plan_name
ORDER BY total_call_minutes DESC;

-- 1.2 Subscribers exceeding their data limit
SELECT s.subscriber_name, s.phone_number, p.plan_name,
       p.data_limit_gb, SUM(cr.data_used_gb) AS total_data_used_gb
FROM subscribers s
JOIN plans p ON s.plan_id = p.plan_id
JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name, s.phone_number, p.plan_name, p.data_limit_gb
HAVING SUM(cr.data_used_gb) > p.data_limit_gb;

-- 1.3 Month-wise revenue
SELECT DATE_FORMAT(bill_month, '%Y-%m') AS billing_month,
       SUM(amount) AS total_revenue
FROM invoices
GROUP BY billing_month
ORDER BY billing_month;

-- 1.4 Invoices overdue by more than 15 days
SELECT invoice_id, subscriber_id, due_date, amount,
       DATEDIFF(CURDATE(), due_date) AS days_overdue
FROM invoices
WHERE status = 'UNPAID'
  AND DATEDIFF(CURDATE(), due_date) > 15;

-- 1.5 Subscribers with no usage
SELECT s.subscriber_id, s.subscriber_name, s.phone_number, s.circle
FROM subscribers s
LEFT JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
WHERE cr.record_id IS NULL;

-- 1.6 ARPU (Average Revenue Per User) by circle
SELECT s.circle,
       COUNT(DISTINCT s.subscriber_id) AS total_subscribers,
       SUM(i.amount) AS total_revenue,
       ROUND(SUM(i.amount) / COUNT(DISTINCT s.subscriber_id), 2) AS arpu
FROM subscribers s
JOIN invoices i ON s.subscriber_id = i.subscriber_id
GROUP BY s.circle
ORDER BY arpu DESC;

-- 1.7 Plan popularity (Subscriber count per plan)
SELECT p.plan_name, COUNT(s.subscriber_id) AS subscriber_count
FROM plans p
LEFT JOIN subscribers s ON p.plan_id = s.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY subscriber_count DESC;

-- 1.8 Top-10 data consumers
SELECT s.subscriber_name, s.circle, SUM(cr.data_used_gb) AS total_data_gb
FROM subscribers s
JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name, s.circle
ORDER BY total_data_gb DESC
LIMIT 10;

-- TASK 2: FORMAT INVOICE NUMBERS & CALCULATE DUE-DATE STATUS

SELECT 
    CONCAT('INV-', DATE_FORMAT(bill_month, '%Y%m'), '-', LPAD(invoice_id, 4, '0')) AS formatted_invoice_no,
    subscriber_id,
    amount,
    status,
    CASE 
        WHEN status = 'PAID' THEN 'Settled'
        WHEN DATEDIFF(CURDATE(), due_date) > 0 THEN CONCAT('Overdue by ', DATEDIFF(CURDATE(), due_date), ' days')
        ELSE CONCAT('Due in ', DATEDIFF(due_date, CURDATE()), ' days')
    END AS due_date_status
FROM invoices;

-- TASK 3: NULL EFFECT ON SUM AND AVG (WITH IFNULL / COALESCE FIX)

SELECT 
    COUNT(s.subscriber_id) AS total_subscribers,
    COUNT(cr.call_minutes) AS active_usage_rows,
    SUM(cr.call_minutes) AS raw_sum_minutes,
    ROUND(AVG(cr.call_minutes), 2) AS avg_ignoring_nulls,
    ROUND(AVG(COALESCE(cr.call_minutes, 0)), 2) AS avg_with_coalesce_zero,
    ROUND(AVG(IFNULL(cr.data_used_gb, 0)), 2) AS avg_data_with_ifnull
FROM subscribers s
LEFT JOIN call_records cr ON s.subscriber_id = cr.subscriber_id;

-- TASK 4: REVENUE PER PLAN AND CIRCLE (JOIN + GROUP BY + AGGREGATE)

SELECT 
    s.circle,
    p.plan_name,
    COUNT(i.invoice_id) AS invoice_count,
    SUM(i.amount) AS total_revenue
FROM invoices i
JOIN subscribers s ON i.subscriber_id = s.subscriber_id
JOIN plans p ON s.plan_id = p.plan_id
GROUP BY s.circle, p.plan_name
ORDER BY s.circle, total_revenue DESC;
