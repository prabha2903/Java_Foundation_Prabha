CREATE DATABASE IF NOT EXISTS insurance_db;
USE insurance_db;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    ssn_masked VARCHAR(15) NOT NULL,       -- Sensitive column
    bank_account_no VARCHAR(30) NOT NULL   -- Sensitive column
);

CREATE TABLE policies (
    policy_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    policy_number VARCHAR(20) UNIQUE NOT NULL,
    policy_type VARCHAR(50) NOT NULL,
    base_premium DECIMAL(10, 2) NOT NULL,
    claim_free_years INT DEFAULT 0,
    renewal_date DATE NOT NULL,
    grace_period_end DATE NOT NULL,
    status ENUM('ACTIVE', 'LAPSED', 'CANCELLED') DEFAULT 'ACTIVE',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE claims (
    claim_id INT PRIMARY KEY AUTO_INCREMENT,
    policy_id INT NOT NULL,
    claim_date DATE NOT NULL,
    claim_amount DECIMAL(10, 2) NOT NULL,
    status ENUM('PENDING', 'APPROVED', 'REJECTED') NOT NULL,
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

CREATE TABLE policy_audit (
    audit_id INT PRIMARY KEY AUTO_INCREMENT,
    policy_id INT NOT NULL,
    action_type VARCHAR(50) NOT NULL,
    old_premium DECIMAL(10, 2),
    new_premium DECIMAL(10, 2),
    remarks VARCHAR(255),
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO customers (full_name, email, phone, ssn_masked, bank_account_no) VALUES
('Aarav Sharma', 'aarav@example.com', '9876543210', 'XXX-XX-1234', 'HDFC000918273'),
('Meera Nair', 'meera@example.com', '9876543211', 'XXX-XX-5678', 'ICIC000827364'),
('Rohan Verma', 'rohan@example.com', '9876543212', 'XXX-XX-9012', 'SBIN000736455');

INSERT INTO policies (customer_id, policy_number, policy_type, base_premium, claim_free_years, renewal_date, grace_period_end, status) VALUES
(1, 'POL-1001', 'Health', 12000.00, 3, DATE_ADD(CURDATE(), INTERVAL 15 DAY), DATE_ADD(CURDATE(), INTERVAL 30 DAY), 'ACTIVE'),
(2, 'POL-1002', 'Auto', 8500.00, 5, DATE_ADD(CURDATE(), INTERVAL 25 DAY), DATE_ADD(CURDATE(), INTERVAL 40 DAY), 'ACTIVE'),
(3, 'POL-1003', 'Home', 15000.00, 0, DATE_SUB(CURDATE(), INTERVAL 45 DAY), DATE_SUB(CURDATE(), INTERVAL 15 DAY), 'ACTIVE'),
(1, 'POL-1004', 'Life', 20000.00, 2, DATE_SUB(CURDATE(), INTERVAL 40 DAY), DATE_SUB(CURDATE(), INTERVAL 10 DAY), 'ACTIVE');

INSERT INTO claims (policy_id, claim_date, claim_amount, status) VALUES
(2, DATE_SUB(CURDATE(), INTERVAL 5 DAY), 3000.00, 'PENDING');
