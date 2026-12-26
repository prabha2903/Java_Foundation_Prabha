CREATE DATABASE IF NOT EXISTS retail_inventory;
USE retail_inventory;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    stock_qty INT NOT NULL CHECK (stock_qty >= 0)
) ENGINE=InnoDB;

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status ENUM('CONFIRMED', 'FAILED') NOT NULL DEFAULT 'CONFIRMED',
    total_amount DECIMAL(12, 2) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE order_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    line_total DECIMAL(12, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

INSERT INTO products (product_id, product_name, category, unit_price, stock_qty) VALUES
(101, 'Wireless Mouse', 'Electronics', 1200.00, 50),
(102, 'Mechanical Keyboard', 'Electronics', 4500.00, 15),
(103, 'USB-C Hub', 'Electronics', 2500.00, 10),
(104, '27-inch Monitor', 'Electronics', 18000.00, 5),
(201, 'Ergonomic Chair', 'Furniture', 12000.00, 8),
(202, 'Standing Desk', 'Furniture', 22000.00, 4),
(203, 'Desk Lamp', 'Furniture', 1500.00, 30),
(204, 'Bookshelf', 'Furniture', 6000.00, 18);

INSERT INTO orders (order_id, customer_name, order_date, status, total_amount) VALUES
(1, 'Arjun Menon', '2026-10-15 10:00:00', 'CONFIRMED', 24000.00),
(2, 'Sneha Reddy', '2026-10-20 14:30:00', 'CONFIRMED', 45000.00),
(3, 'Karan Malhotra', '2026-10-25 16:00:00', 'CONFIRMED', 36000.00),
(4, 'Divya Nair', '2026-11-10 11:15:00', 'CONFIRMED', 30000.00),
(5, 'Rahul Verma', '2026-11-18 13:45:00', 'CONFIRMED', 54000.00),
(6, 'Pooja Sharma', '2026-11-22 17:00:00', 'CONFIRMED', 36000.00),
(7, 'Amitabh Das', '2026-12-05 09:30:00', 'CONFIRMED', 36000.00),
(8, 'Nandini Rao', '2026-12-12 15:20:00', 'CONFIRMED', 63000.00),
(9, 'Vikram Joshi', '2026-12-19 18:10:00', 'CONFIRMED', 44000.00);

INSERT INTO order_items (order_id, product_id, quantity, line_total) VALUES
(1, 101, 20, 24000.00),
(2, 102, 10, 45000.00),
(3, 201, 3, 36000.00),
(4, 101, 25, 30000.00),
(5, 102, 12, 54000.00),
(6, 104, 2, 36000.00),
(7, 101, 30, 36000.00),
(8, 102, 14, 63000.00),
(9, 202, 2, 44000.00),
(9, 103, 4, 10000.00);
