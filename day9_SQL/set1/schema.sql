DROP DATABASE IF EXISTS retail_fulfilment_db;
CREATE DATABASE retail_fulfilment_db;
USE retail_fulfilment_db;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    supplier_name VARCHAR(100) NOT NULL,
    cost_price DECIMAL(10, 2) NOT NULL,
    selling_price DECIMAL(10, 2) NOT NULL,
    stock_qty INT NOT NULL DEFAULT 0,
    reorder_level INT NOT NULL DEFAULT 10
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    order_number VARCHAR(30) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status ENUM('PENDING', 'PROCESSING', 'SHIPPED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE order_followups (
    followup_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    note VARCHAR(255) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO customers (customer_name, email) VALUES
('Aarav Sharma', 'aarav@example.com'),
('Priya Nair', 'priya@example.com');

INSERT INTO products (product_name, supplier_name, cost_price, selling_price, stock_qty, reorder_level) VALUES
('Wireless Mouse', 'TechSource India', 350.00, 799.00, 25, 10),
('Mechanical Keyboard', 'KeyCraft Ltd', 1800.00, 3499.00, 6, 10),
('USB-C Hub', 'ConnectPro', 600.00, 1299.00, 4, 8);

INSERT INTO orders (order_number, customer_id, order_date, status) VALUES
('ORD-2026-1001', 1, NOW() - INTERVAL 5 DAY, 'PENDING'),
('ORD-2026-1002', 2, NOW() - INTERVAL 4 DAY, 'PENDING'),
('ORD-2026-1003', 1, NOW() - INTERVAL 1 DAY, 'PENDING'),
('ORD-2026-1004', 2, NOW() - INTERVAL 6 DAY, 'SHIPPED');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 799.00),
(2, 2, 1, 3499.00),
(3, 3, 1, 1299.00),
(4, 1, 1, 799.00);
