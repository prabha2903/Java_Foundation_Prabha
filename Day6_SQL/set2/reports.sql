DROP DATABASE IF EXISTS insurance_db;
CREATE DATABASE insurance_db;
USE insurance_db;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    dob DATE NOT NULL,
    city VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE agents (
    agent_id INT AUTO_INCREMENT PRIMARY KEY,
    agent_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE policies (
    policy_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_number VARCHAR(20) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    agent_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id)
) ENGINE=InnoDB;

CREATE TABLE premiums (
    premium_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_id INT NOT NULL,
    amount DECIMAL(12, 2) NOT NULL,
    paid_date DATE NOT NULL,
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
) ENGINE=InnoDB;

CREATE TABLE claims (
    claim_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_id INT NOT NULL,
    claim_amount DECIMAL(12, 2) NOT NULL,
    claim_date DATE NOT NULL,
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
) ENGINE=InnoDB;

INSERT INTO customers (customer_name, dob, city) VALUES
('Arjun Nair', '1998-05-10', 'Chennai'),      -- Age ~28 (18-30)
('Meera Krishnan', '1985-08-20', 'Bengaluru'), -- Age ~41 (31-50)
('Rajesh Verma', '1970-02-15', 'Mumbai'),     -- Age ~56 (51+)
('Divya Menon', '1992-11-30', 'Kochi');       -- Age ~34 (31-50)

INSERT INTO agents (agent_name) VALUES
('Vikram'), ('Ananya'), ('Karthik'), ('Sneha'), ('Rohan'), ('Pooja');

INSERT INTO products (product_name) VALUES
('Health Shield'),
('Term Life Plus'),
('Auto Secure'),
('Home Protect');

INSERT INTO policies (policy_number, customer_id, product_id, agent_id, start_date, end_date, status) VALUES
('POL10004521', 1, 1, 1, '2026-01-10', '2027-01-10', 'ACTIVE'), -- Expiring within 30 days from Dec 23, 2026
('POL10004522', 1, 2, 2, '2026-10-15', '2027-10-15', 'ACTIVE'), -- Customer 1 has 2 active policies
('POL10004523', 2, 1, 3, '2026-01-15', '2027-01-15', 'ACTIVE'), -- Expiring within 30 days
('POL10004524', 3, 3, 4, '2026-11-05', '2027-11-05', 'ACTIVE'),
('POL10004525', 4, 4, 5, '2026-11-20', '2027-11-20', 'ACTIVE'),
('POL10004526', 2, 2, 6, '2026-12-01', '2027-12-01', 'ACTIVE');

INSERT INTO premiums (policy_id, amount, paid_date) VALUES
(1, 15000.00, '2026-01-10'),
(2, 25000.00, '2026-10-15'),
(3, 20000.00, '2026-01-15'),
(4, 12000.00, '2026-11-05'),
(5, 18000.00, '2026-11-20'),
(6, 30000.00, '2026-12-01');

INSERT INTO claims (policy_id, claim_amount, claim_date) VALUES
(1, 12000.00, '2026-06-12'),
(3, 14000.00, '2026-09-18'),
(4, 4000.00, '2026-12-05');  

-- TASK 1: EIGHT CORE REPORTING QUERIES

-- 1.1 Policies expiring in the next 30 days 
SELECT p.policy_number, c.customer_name, pr.product_name, p.end_date
FROM policies p
JOIN customers c ON p.customer_id = c.customer_id
JOIN products pr ON p.product_id = pr.product_id
WHERE p.status = 'ACTIVE'
  AND p.end_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY);

-- 1.2 Premium per product
SELECT pr.product_name, SUM(pm.amount) AS total_premium
FROM products pr
JOIN policies p ON pr.product_id = p.product_id
JOIN premiums pm ON p.policy_id = pm.policy_id
GROUP BY pr.product_id, pr.product_name
ORDER BY total_premium DESC;

-- 1.3 Customers with more than one active policy
SELECT c.customer_id, c.customer_name, COUNT(p.policy_id) AS active_policies
FROM customers c
JOIN policies p ON c.customer_id = p.customer_id
WHERE p.status = 'ACTIVE'
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(p.policy_id) > 1;

-- 1.4 Claim ratio per product (%)
SELECT pr.product_name,
       SUM(pm.amount) AS total_premium,
       COALESCE(SUM(cl.claim_amount), 0.00) AS total_claims,
       ROUND((COALESCE(SUM(cl.claim_amount), 0) / SUM(pm.amount)) * 100, 2) AS claim_ratio_pct
FROM products pr
JOIN policies p ON pr.product_id = p.product_id
JOIN premiums pm ON p.policy_id = pm.policy_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id
GROUP BY pr.product_id, pr.product_name;

-- 1.5 Policies without claims (LEFT JOIN)
SELECT p.policy_number, c.customer_name, pr.product_name
FROM policies p
JOIN customers c ON p.customer_id = c.customer_id
JOIN products pr ON p.product_id = pr.product_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id
WHERE cl.claim_id IS NULL;

-- 1.6 Average premium by age band
SELECT 
    CASE 
        WHEN FLOOR(DATEDIFF(CURDATE(), c.dob) / 365.25) BETWEEN 18 AND 30 THEN '18-30'
        WHEN FLOOR(DATEDIFF(CURDATE(), c.dob) / 365.25) BETWEEN 31 AND 50 THEN '31-50'
        ELSE '51+'
    END AS age_band,
    ROUND(AVG(pm.amount), 2) AS avg_premium
FROM customers c
JOIN policies p ON c.customer_id = p.customer_id
JOIN premiums pm ON p.policy_id = pm.policy_id
GROUP BY age_band
ORDER BY age_band;

-- 1.7 Monthly new policies
SELECT DATE_FORMAT(start_date, '%Y-%m') AS policy_month,
       COUNT(policy_id) AS new_policies
FROM policies
GROUP BY policy_month
ORDER BY policy_month;

-- 1.8 Top-5 agents by premium
SELECT a.agent_name, SUM(pm.amount) AS total_premium
FROM agents a
JOIN policies p ON a.agent_id = p.agent_id
JOIN premiums pm ON p.policy_id = pm.policy_id
GROUP BY a.agent_id, a.agent_name
ORDER BY total_premium DESC
LIMIT 5;

-- TASK 2: AGE BANDS & MASKED POLICY NUMBERS (DATE_ADD, DATEDIFF, CASE, CONCAT, SUBSTRING)

SELECT 
    CONCAT('XXXX-XXXX-', SUBSTRING(p.policy_number, -4)) AS masked_policy_no,
    c.customer_name,
    FLOOR(DATEDIFF(CURDATE(), c.dob) / 365.25) AS age,
    CASE 
        WHEN FLOOR(DATEDIFF(CURDATE(), c.dob) / 365.25) <= 30 THEN 'Young Adult (18-30)'
        WHEN FLOOR(DATEDIFF(CURDATE(), c.dob) / 365.25) <= 50 THEN 'Mid-Career (31-50)'
        ELSE 'Senior (51+)'
    END AS age_band,
    DATE_ADD(p.end_date, INTERVAL 1 DAY) AS renewal_due_date
FROM policies p
JOIN customers c ON p.customer_id = c.customer_id;

-- TASK 3: PRODUCTS WITH CLAIM RATIO ABOVE 60% (GROUP BY + HAVING)

SELECT pr.product_name,
       SUM(pm.amount) AS total_premium,
       COALESCE(SUM(cl.claim_amount), 0.00) AS total_claims,
       ROUND((COALESCE(SUM(cl.claim_amount), 0) / SUM(pm.amount)) * 100, 2) AS claim_ratio_pct
FROM products pr
JOIN policies p ON pr.product_id = p.product_id
JOIN premiums pm ON p.policy_id = pm.policy_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id
GROUP BY pr.product_id, pr.product_name
HAVING claim_ratio_pct > 60.00;

-- TASK 4: DEMONSTRATE INNER, LEFT, AND CROSS JOINS

SELECT p.policy_number, c.customer_name, pm.amount
FROM policies p
INNER JOIN customers c ON p.customer_id = c.customer_id
INNER JOIN premiums pm ON p.policy_id = pm.policy_id;

SELECT p.policy_number, cl.claim_amount
FROM policies p
LEFT JOIN claims cl ON p.policy_id = cl.policy_id;

SELECT a.agent_name, pr.product_name
FROM agents a
CROSS JOIN products pr
LIMIT 8;
