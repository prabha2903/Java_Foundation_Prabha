DROP DATABASE IF EXISTS bank_branch_db;
CREATE DATABASE bank_branch_db;
USE bank_branch_db;

-- 1. Branches Table
CREATE TABLE branches (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL UNIQUE,
    branch_city VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 2. Relationship Managers Table
CREATE TABLE relationship_managers (
    rm_id INT AUTO_INCREMENT PRIMARY KEY,
    rm_name VARCHAR(100) NOT NULL,
    branch_id INT NOT NULL,
    CONSTRAINT fk_rm_branch FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 3. Customers Table
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(150) NOT NULL,
    address VARCHAR(255) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- 4. Accounts Table
CREATE TABLE accounts (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    account_number VARCHAR(20) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    rm_id INT NOT NULL,
    account_type VARCHAR(20) NOT NULL,
    balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    opened_date DATE NOT NULL,
    CONSTRAINT chk_balance CHECK (balance >= 0.00),
    CONSTRAINT chk_account_type CHECK (account_type IN ('Savings', 'Current', 'Fixed Deposit')),
    CONSTRAINT fk_acc_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_acc_branch FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_acc_rm FOREIGN KEY (rm_id) REFERENCES relationship_managers(rm_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;
