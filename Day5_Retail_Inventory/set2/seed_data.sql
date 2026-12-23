
USE bank_branch_db;

-- 1. Insert Branches
INSERT INTO branches (branch_name, branch_city) VALUES
('Anna Nagar Branch', 'Chennai'),
('T Nagar Branch', 'Chennai'),
('RS Puram Branch', 'Coimbatore'),
('KK Nagar Branch', 'Madurai');

-- 2. Insert Relationship Managers
INSERT INTO relationship_managers (rm_name, branch_id) VALUES
('Arun Kumar', 1),
('Priya Sharma', 2),
('Karthik Raja', 3),
('Divya Menon', 4);

-- 3. Insert Customers
INSERT INTO customers (customer_name, address, phone) VALUES
('Rahul Dravid', '12 Anna Nagar, Chennai', '9840111111'),
('Sneha Nair', '45 T Nagar, Chennai', '9840222222'),
('Vikram Seth', '78 RS Puram, Coimbatore', '9840333333'),
('Ananya Rao', '22 KK Nagar, Madurai', '9840444444'),
('Suresh Raina', '90 Adyar, Chennai', '9840555555'),
('Meera Krishnan', '34 Velachery, Chennai', '9840666666');

-- 4. Insert Accounts (Includes Last Quarter Dates: Oct 2026 - Dec 2026)
INSERT INTO accounts (account_number, customer_id, branch_id, rm_id, account_type, balance, opened_date) VALUES
('ACC1001', 1, 1, 1, 'Savings', 75000.00, '2026-10-15'),
('ACC1002', 2, 2, 2, 'Current', 150000.00, '2026-11-05'),
('ACC1003', 3, 3, 3, 'Fixed Deposit', 250000.00, '2026-12-01'),
('ACC1004', 4, 4, 4, 'Savings', 12000.00, '2026-06-20'),
('ACC1005', 5, 1, 1, 'Savings', 95000.00, '2026-11-22'),
('ACC1006', 6, 2, 2, 'Current', 4500.00, '2026-08-10');

UPDATE accounts SET balance = balance + 5000.00 WHERE account_number = 'ACC1001';
DELETE FROM accounts WHERE account_number = 'ACC1006';

SELECT a.account_number,c.customer_name, a.account_type,a.balance,a.opened_date
FROM accounts a
JOIN customers c ON a.customer_id = c.customer_id
WHERE a.opened_date BETWEEN '2026-10-01' AND '2026-12-31'
  AND a.balance > 50000.00
  AND a.account_type IN ('Savings', 'Current', 'Fixed Deposit')
  AND (a.account_number LIKE 'ACC10%' OR c.address LIKE '%Chennai%');
  
ALTER TABLE customers 
ADD COLUMN kyc_status VARCHAR(20) NOT NULL DEFAULT 'Pending';
DESCRIBE customers;

ALTER TABLE accounts 
DROP CHECK chk_balance;
SHOW CREATE TABLE accounts;

ALTER TABLE relationship_managers 
RENAME TO branch_rms;
SHOW TABLES;