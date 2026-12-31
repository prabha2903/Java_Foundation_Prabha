DROP DATABASE IF EXISTS telecom_db;
CREATE DATABASE telecom_db;
USE telecom_db;

CREATE TABLE plans (
    plan_id INT PRIMARY KEY AUTO_INCREMENT,
    plan_name VARCHAR(50) NOT NULL,
    plan_amount DECIMAL(10, 2) NOT NULL,
    validity_days INT NOT NULL,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE subscribers (
    subscriber_id INT PRIMARY KEY AUTO_INCREMENT,
    msisdn VARCHAR(15) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    account_type ENUM('PREPAID', 'POSTPAID') NOT NULL,
    balance DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    plan_expiry_date DATE NOT NULL,
    id_proof_number VARCHAR(30) NOT NULL,
    email_personal VARCHAR(100) NOT NULL
);

CREATE TABLE recharge_history (
    recharge_id INT PRIMARY KEY AUTO_INCREMENT,
    subscriber_id INT NOT NULL,
    plan_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    recharged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

CREATE TABLE low_balance_notifications (
    notification_id INT PRIMARY KEY AUTO_INCREMENT,
    subscriber_id INT NOT NULL,
    msisdn VARCHAR(15) NOT NULL,
    current_balance DECIMAL(10, 2) NOT NULL,
    message VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
);

INSERT INTO plans (plan_name, plan_amount, validity_days, is_active) VALUES
('Starter 199', 199.00, 28, TRUE),
('Value 399', 399.00, 56, TRUE),
('Annual 1499', 1499.00, 365, TRUE),
('Legacy 99', 99.00, 14, FALSE);

INSERT INTO subscribers (msisdn, full_name, city, account_type, balance, plan_expiry_date, id_proof_number, email_personal) VALUES
('9840011111', 'Karthik Rajan', 'Chennai', 'PREPAID', 24.50, DATE_ADD(CURDATE(), INTERVAL 5 DAY), 'AADHAAR-1111-2222', 'karthik.p@example.com'),
('9840022222', 'Divya Menon', 'Coimbatore', 'PREPAID', 48.00, DATE_ADD(CURDATE(), INTERVAL 12 DAY), 'AADHAAR-3333-4444', 'divya.p@example.com'),
('9840033333', 'Suresh Babu', 'Madurai', 'PREPAID', 150.00, DATE_ADD(CURDATE(), INTERVAL 22 DAY), 'AADHAAR-5555-6666', 'suresh.p@example.com'),
('9840044444', 'Anitha Nair', 'Trichy', 'POSTPAID', 0.00, DATE_ADD(CURDATE(), INTERVAL 30 DAY), 'AADHAAR-7777-8888', 'anitha.p@example.com'),
('9840055555', 'Vikram Das', 'Salem', 'PREPAID', 12.00, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 'AADHAAR-9999-0000', 'vikram.p@example.com');

INSERT INTO recharge_history (subscriber_id, plan_id, amount, recharged_at) VALUES
(1, 1, 199.00, DATE_SUB(NOW(), INTERVAL 23 DAY)),
(2, 2, 399.00, DATE_SUB(NOW(), INTERVAL 44 DAY)),
(3, 1, 199.00, DATE_SUB(NOW(), INTERVAL 6 DAY));
