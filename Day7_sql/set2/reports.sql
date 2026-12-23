DROP DATABASE IF EXISTS bank_loan_db;
CREATE DATABASE bank_loan_db;
USE bank_loan_db;

CREATE TABLE branches (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    guarantor_id INT NULL, -- Self-referencing FK (a customer can guarantee another customer)
    FOREIGN KEY (guarantor_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_number VARCHAR(20) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    loan_type VARCHAR(50) NOT NULL,
    principal_amount DECIMAL(12, 2) NOT NULL,
    overdue_instalments INT NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
) ENGINE=InnoDB;

CREATE TABLE repayments (
    repayment_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    amount_paid DECIMAL(12, 2) NOT NULL,
    payment_date DATE NOT NULL,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
) ENGINE=InnoDB;

-- Insert Branches (Branch 4 has NO loans)
INSERT INTO branches (branch_name, city) VALUES
('Anna Nagar Branch', 'Chennai'),
('Indiranagar Branch', 'Bengaluru'),
('Bandra West Branch', 'Mumbai'),
('RS Puram Branch', 'Coimbatore');

-- Insert Customers (Customer 1 guarantees Customer 2; Customer 5 has NO loans)
INSERT INTO customers (customer_name, city, guarantor_id) VALUES
('Arjun Nair', 'Chennai', NULL),
('Priya Sharma', 'Chennai', 1),   
('Vikram Seth', 'Bengaluru', 2),   
('Sneha Nair', 'Mumbai', NULL),
('Karthik Raja', 'Coimbatore', NULL); -- Customer with NO loans

-- Insert Loans
INSERT INTO loans (loan_number, customer_id, branch_id, loan_type, principal_amount, overdue_instalments, status) VALUES
('LN1001', 1, 1, 'Home Loan', 2500000.00, 0, 'ACTIVE'),
('LN1002', 1, 2, 'Auto Loan', 800000.00, 4, 'ACTIVE'),     
('LN1003', 2, 1, 'Personal Loan', 500000.00, 5, 'ACTIVE'), 
('LN1004', 3, 2, 'Business Loan', 1800000.00, 1, 'ACTIVE'),
('LN1005', 4, 3, 'Home Loan', 3200000.00, 0, 'ACTIVE'),
('LN1006', 2, 3, 'Education Loan', 400000.00, 0, 'CLOSED');

-- Insert Repayments 
INSERT INTO repayments (loan_id, amount_paid, payment_date) VALUES
(1, 25000.00, '2026-12-10'), 
(2, 15000.00, '2026-08-15'), 
(3, 10000.00, '2026-07-20'), 
(4, 30000.00, '2026-11-25'), 
(5, 35000.00, '2026-12-15'); 

-- TASK 1: TEN BUSINESS QUESTIONS (JOINS & AGGREGATIONS)

-- Q1. Loans overdue by more than three instalments with customer & branch details
SELECT l.loan_number, c.customer_name, b.branch_name, l.overdue_instalments
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
INNER JOIN branches b ON l.branch_id = b.branch_id
WHERE l.overdue_instalments > 3;

-- Q2. Customers with loans in more than one branch
SELECT c.customer_id, c.customer_name, COUNT(DISTINCT l.branch_id) AS branch_count
FROM customers c
INNER JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT l.branch_id) > 1;

-- Q3. Guarantors who are also borrowers (SELF JOIN + INNER JOIN)
SELECT DISTINCT g.customer_id AS guarantor_id,
       g.customer_name AS guarantor_name,
       b.customer_name AS guaranteed_borrower
FROM customers b
INNER JOIN customers g ON b.guarantor_id = g.customer_id
INNER JOIN loans l ON g.customer_id = l.customer_id;

-- Q4. Branches with no loans (LEFT JOIN)
SELECT b.branch_id, b.branch_name, b.city
FROM branches b
LEFT JOIN loans l ON b.branch_id = l.branch_id
WHERE l.loan_id IS NULL;

-- Q5. Total loan exposure per branch including zero-loan branches (LEFT JOIN)
SELECT b.branch_name, COALESCE(SUM(l.principal_amount), 0.00) AS total_exposure
FROM branches b
LEFT JOIN loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name
ORDER BY total_exposure DESC;

-- Q6. Active loans with no repayments recorded yet (LEFT JOIN)
SELECT l.loan_number, c.customer_name, l.principal_amount
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
LEFT JOIN repayments r ON l.loan_id = r.loan_id
WHERE r.repayment_id IS NULL;

-- Q7. Customers with no loans at all (RIGHT JOIN)
SELECT c.customer_id, c.customer_name, c.city
FROM loans l
RIGHT JOIN customers c ON l.customer_id = c.customer_id
WHERE l.loan_id IS NULL;

-- Q8. Total repayments collected per loan type (INNER JOIN)
SELECT l.loan_type, COALESCE(SUM(r.amount_paid), 0.00) AS total_collected
FROM loans l
LEFT JOIN repayments r ON l.loan_id = r.loan_id
GROUP BY l.loan_type;

-- Q9. Borrowers and their assigned guarantors (SELF JOIN with LEFT JOIN)
SELECT c.customer_name AS borrower,
       COALESCE(g.customer_name, 'No Guarantor') AS guarantor
FROM customers c
LEFT JOIN customers g ON c.guarantor_id = g.customer_id;

-- Q10. High-value active loans (> 1,000,000) with branch city (INNER JOIN)
SELECT l.loan_number, c.customer_name, b.branch_name, b.city, l.principal_amount
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
INNER JOIN branches b ON l.branch_id = b.branch_id
WHERE l.status = 'ACTIVE' AND l.principal_amount > 1000000.00;

-- TASK 2: CORRELATED & UNCORRELATED SUBQUERIES (EXPOSURE > BRANCH AVERAGE)

SELECT c.customer_name, b.branch_name, l.principal_amount
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
JOIN branches b ON l.branch_id = b.branch_id
WHERE l.principal_amount > (
    SELECT AVG(l2.principal_amount)
    FROM loans l2
    WHERE l2.branch_id = l.branch_id
);

SELECT c.customer_id, c.customer_name, SUM(l.principal_amount) AS total_exposure
FROM customers c
JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(l.principal_amount) > (
    SELECT AVG(branch_avg)
    FROM (
        SELECT AVG(principal_amount) AS branch_avg
        FROM loans
        GROUP BY branch_id
    ) AS branch_averages
);

-- TASK 3: EXISTS & NOT EXISTS (LOAN PRESENT, NO REPAYMENT IN LAST 60 DAYS)

SELECT c.customer_id, c.customer_name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.customer_id = c.customer_id
)
AND NOT EXISTS (
    SELECT 1
    FROM loans l
    JOIN repayments r ON l.loan_id = r.loan_id
    WHERE l.customer_id = c.customer_id
      AND r.payment_date >= DATE_SUB(CURDATE(), INTERVAL 60 DAY)
);

-- TASK 4: NESTED SUBQUERY — BRANCHES WITH HIGHEST LOAN > AVG OF ALL BRANCH MAXIMUMS

SELECT b.branch_name, MAX(l.principal_amount) AS highest_branch_loan
FROM branches b
JOIN loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name
HAVING MAX(l.principal_amount) > (
    SELECT AVG(max_loan)
    FROM (
        SELECT MAX(principal_amount) AS max_loan
        FROM loans
        GROUP BY branch_id
    ) AS branch_max_summary
);

