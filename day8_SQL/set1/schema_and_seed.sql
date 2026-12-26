CREATE DATABASE IF NOT EXISTS bank_core;
USE bank_core;

DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS accounts;

CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    holder_name VARCHAR(100) NOT NULL,
    balance DECIMAL(15, 2) NOT NULL CHECK (balance >= 0),
    status ENUM('ACTIVE', 'FROZEN', 'CLOSED') NOT NULL DEFAULT 'ACTIVE'
) ENGINE=InnoDB;

CREATE TABLE transactions (
    txn_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    txn_type ENUM('DEBIT', 'CREDIT', 'FEE') NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    balance_after DECIMAL(15, 2) NOT NULL,
    txn_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    remarks VARCHAR(255),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
) ENGINE=InnoDB;

INSERT INTO accounts (account_id, holder_name, balance, status) VALUES
(101, 'Aarav Sharma', 50000.00, 'ACTIVE'),
(102, 'Priya Patel', 20000.00, 'ACTIVE'),
(103, 'Rohan Verma', 10000.00, 'FROZEN');

INSERT INTO transactions (account_id, txn_type, amount, balance_after, txn_date, remarks) VALUES
(101, 'CREDIT', 50000.00, 50000.00, '2026-12-01 09:00:00', 'Opening Deposit'),
(102, 'CREDIT', 20000.00, 20000.00, '2026-12-01 09:05:00', 'Opening Deposit');
