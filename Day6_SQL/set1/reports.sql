DROP DATABASE IF EXISTS retail_sales_db;
CREATE DATABASE retail_sales_db;
USE retail_sales_db;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    email VARCHAR(100) 
) ENGINE=InnoDB;

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    shipped_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

CREATE TABLE order_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    discount DECIMAL(10, 2), -- Intentionally allows NULL to test SUM/AVG NULL behavior
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    amount_paid DECIMAL(10, 2) NOT NULL,
    payment_date DATE NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB;

INSERT INTO customers (customer_name, city, email) VALUES
('Arun Kumar', 'Chennai', 'arun@mail.com'),
('Priya Sharma', 'Bengaluru', NULL),
('Vikram Seth', 'Chennai', 'vikram@mail.com'),
('Sneha Nair', 'Mumbai', 'sneha@mail.com'),
('Karthik Raja', 'Coimbatore', NULL); -- Customer with NO orders

INSERT INTO products (product_name, category, unit_price) VALUES
('Laptop Pro', 'Electronics', 60000.00),
('Wireless Mouse', 'Electronics', 1000.00),
('Office Chair', 'Furniture', 8000.00),
('Study Desk', 'Furniture', 12000.00),
('Coffee Maker', 'Appliances', 4500.00),
('Water Bottle', 'Accessories', 500.00);

INSERT INTO orders (customer_id, order_date, shipped_date) VALUES
(1, '2026-10-05', '2026-10-07'),
(1, '2026-10-15', '2026-10-18'),
(1, '2026-11-02', '2026-11-04'),
(1, '2026-12-10', '2026-12-11'), -- Arun has 4 orders (> 3)
(2, '2026-11-12', '2026-11-15'),
(3, '2026-11-12', '2026-11-14'),
(4, '2026-12-01', NULL);          -- Order without payment & not shipped yet

INSERT INTO order_items (order_id, product_id, quantity, discount) VALUES
(1, 1, 1, 2000.00),
(1, 2, 2, NULL),
(2, 3, 1, 500.00),
(3, 5, 2, NULL),
(4, 2, 3, 100.00),
(5, 4, 1, 1000.00),
(6, 1, 1, NULL),
(7, 6, 4, NULL);

INSERT INTO payments (order_id, amount_paid, payment_date) VALUES
(1, 60000.00, '2026-10-05'),
(2, 7500.00, '2026-10-15'),
(3, 9000.00, '2026-11-02'),
(4, 2900.00, '2026-12-10'),
(5, 11000.00, '2026-11-12'),
(6, 60000.00, '2026-11-12');

-- TASK 1: EIGHT CORE REPORTING QUERIES

-- 1. Top-5 products by revenue
SELECT 
    p.product_name,
    SUM(oi.quantity * p.unit_price) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 5;

-- 2. Month-wise sales
SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    SUM(oi.quantity * p.unit_price) AS monthly_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY sales_month
ORDER BY sales_month;

-- 3. Customers with more than three orders (HAVING)
SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 3;

-- 4. Average basket value per city
SELECT 
    c.city,
    ROUND(AVG(order_totals.basket_value), 2) AS avg_basket_value
FROM customers c
JOIN (
    SELECT o.order_id, o.customer_id, SUM(oi.quantity * p.unit_price) AS basket_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY o.order_id, o.customer_id
) order_totals ON c.customer_id = order_totals.customer_id
GROUP BY c.city;

-- 5. Orders without payment (LEFT JOIN)
SELECT 
    o.order_id,
    c.customer_name,
    o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN payments pay ON o.order_id = pay.order_id
WHERE pay.payment_id IS NULL;

-- 6. Customers with no orders
SELECT 
    c.customer_id,
    c.customer_name,
    c.city
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- 7. Product-category revenue share (%)
SELECT 
    p.category,
    SUM(oi.quantity * p.unit_price) AS category_revenue,
    ROUND(
        (SUM(oi.quantity * p.unit_price) * 100.0) / 
        (SELECT SUM(oi2.quantity * p2.unit_price) 
         FROM order_items oi2 JOIN products p2 ON oi2.product_id = p2.product_id), 2
    ) AS revenue_share_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;

-- 8. Day with the highest sales
SELECT 
    o.order_date,
    SUM(oi.quantity * p.unit_price) AS daily_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY o.order_date
ORDER BY daily_sales DESC
LIMIT 1;

-- TASK 2: STRING, DATE & MATH FUNCTIONS (UPPER, CONCAT, DATEDIFF, DATE_FORMAT, ROUND)

SELECT 
    o.order_id,
    CONCAT(UPPER(c.customer_name), ' (', c.city, ')') AS customer_label,
    DATE_FORMAT(o.order_date, '%d-%b-%Y') AS formatted_order_date,
    DATEDIFF(o.shipped_date, o.order_date) AS days_to_ship,
    ROUND(SUM(oi.quantity * p.unit_price), 0) AS rounded_order_total
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY o.order_id, c.customer_name, c.city, o.order_date, o.shipped_date;

-- TASK 3: DEMONSTRATE NULL BEHAVIOUR IN COUNT(*), COUNT(col), SUM, AVG

SELECT 
    COUNT(*) AS total_rows,
    COUNT(email) AS non_null_emails
FROM customers;

SELECT 
    COUNT(*) AS total_items,
    COUNT(discount) AS discounted_items_count,
    SUM(discount) AS total_discount,
    ROUND(AVG(discount), 2) AS avg_of_non_null_discounts,
    ROUND(AVG(COALESCE(discount, 0)), 2) AS avg_including_nulls_as_zero
FROM order_items;
