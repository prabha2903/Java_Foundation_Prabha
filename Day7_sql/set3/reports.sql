DROP DATABASE IF EXISTS retail_returns_db;
CREATE DATABASE retail_returns_db;
USE retail_returns_db;

CREATE TABLE stores (
    store_id INT AUTO_INCREMENT PRIMARY KEY,
    store_name VARCHAR(100) NOT NULL,
    region VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE employees (
    emp_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    store_id INT NOT NULL,
    manager_id INT NULL,
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (manager_id) REFERENCES employees(emp_id)
) ENGINE=InnoDB;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL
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
    store_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    order_date DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

CREATE TABLE returns (
    return_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    return_qty INT NOT NULL,
    return_reason VARCHAR(100) NOT NULL,
    return_date DATE NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB;

CREATE TABLE refunds (
    refund_id INT AUTO_INCREMENT PRIMARY KEY,
    return_id INT NULL, 
    refund_amount DECIMAL(10, 2) NOT NULL,
    refund_date DATE NOT NULL,
    FOREIGN KEY (return_id) REFERENCES returns(return_id)
) ENGINE=InnoDB;

-- Insert Stores (Store 4 has NO returns)
INSERT INTO stores (store_name, region) VALUES
('Chennai T-Nagar', 'South'),
('Bengaluru Indiranagar', 'South'),
('Mumbai Bandra', 'West'),
('Pune Koregaon', 'West');

-- Insert Employees (Self-referencing manager_id)
INSERT INTO employees (emp_name, store_id, manager_id) VALUES
('Rajesh Menon', 1, NULL),
('Kavitha Nair', 1, 1),
('Suresh Kumar', 2, 1),
('Anita Desai', 3, NULL),
('Vikram Joshi', 3, 4);

-- Insert Customers (Customer 4 has NO orders/returns)
INSERT INTO customers (customer_name, city) VALUES
('Arun Prakash', 'Chennai'),
('Meera Iyer', 'Bengaluru'),
('Rohan Shah', 'Mumbai'),
('Divya Kapoor', 'Pune');

-- Insert Products (Product 4 has NO returns)
INSERT INTO products (product_name, category, unit_price) VALUES
('Smart Watch', 'Electronics', 5000.00),
('Running Shoes', 'Footwear', 3000.00),
('Cotton Jacket', 'Apparel', 2000.00),
('Laptop Backpack', 'Accessories', 1500.00);

-- Insert Orders
INSERT INTO orders (customer_id, store_id, product_id, quantity, order_date) VALUES
(1, 1, 1, 10, '2026-11-05'), 
(2, 2, 2, 20, '2026-11-10'), 
(3, 3, 3, 10, '2026-11-15'), 
(1, 1, 4, 15, '2026-11-20'); 

-- Insert Returns
INSERT INTO returns (order_id, return_qty, return_reason, return_date) VALUES
(1, 2, 'Defective Screen', '2026-11-08'), 
(2, 1, 'Size Mismatch', '2026-11-14'),    
(3, 3, 'Color Faded', '2026-11-18');    

-- Insert Refunds 
INSERT INTO refunds (return_id, refund_amount, refund_date) VALUES
(1, 10000.00, '2026-11-09'),
(2, 3000.00, '2026-11-15'),
(NULL, 500.00, '2026-11-22');

-- TASK 1: TEN BUSINESS QUESTIONS

-- Q1. Products with a return rate above 10 percent
SELECT p.product_name,
       SUM(o.quantity) AS total_sold,
       COALESCE(SUM(r.return_qty), 0) AS total_returned,
       ROUND((COALESCE(SUM(r.return_qty), 0) / SUM(o.quantity)) * 100, 2) AS return_rate_pct
FROM products p
JOIN orders o ON p.product_id = o.product_id
LEFT JOIN returns r ON o.order_id = r.order_id
GROUP BY p.product_id, p.product_name
HAVING return_rate_pct > 10.00;

-- Q2. Customers with returns but no refund
SELECT c.customer_id, c.customer_name, r.return_id, r.return_reason
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN returns r ON o.order_id = r.order_id
LEFT JOIN refunds rf ON r.return_id = rf.return_id
WHERE rf.refund_id IS NULL;

-- Q3. Stores with the highest refund value
SELECT s.store_name, s.region, COALESCE(SUM(rf.refund_amount), 0.00) AS total_refund_value
FROM stores s
LEFT JOIN orders o ON s.store_id = o.store_id
LEFT JOIN returns r ON o.order_id = r.order_id
LEFT JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY s.store_id, s.store_name, s.region
ORDER BY total_refund_value DESC;

-- Q4. Employees and their managers (SELF JOIN)
SELECT e.emp_name AS employee, s.store_name,
       COALESCE(m.emp_name, 'Regional Head') AS manager
FROM employees e
JOIN stores s ON e.store_id = s.store_id
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- Q5. Stores with zero returns (LEFT JOIN)
SELECT s.store_id, s.store_name, s.region
FROM stores s
LEFT JOIN orders o ON s.store_id = o.store_id
LEFT JOIN returns r ON o.order_id = r.order_id
WHERE r.return_id IS NULL;

-- Q6. Return count and returned quantity by reason
SELECT return_reason, COUNT(return_id) AS return_cases, SUM(return_qty) AS units_returned
FROM returns
GROUP BY return_reason
ORDER BY units_returned DESC;

-- Q7. Products never returned (LEFT JOIN)
SELECT p.product_id, p.product_name, p.category
FROM products p
LEFT JOIN orders o ON p.product_id = o.product_id
LEFT JOIN returns r ON o.order_id = r.order_id
WHERE r.return_id IS NULL;

-- Q8. Average refund processing time in days per store
SELECT s.store_name,
       ROUND(AVG(DATEDIFF(rf.refund_date, r.return_date)), 1) AS avg_refund_days
FROM stores s
JOIN orders o ON s.store_id = o.store_id
JOIN returns r ON o.order_id = r.order_id
JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY s.store_id, s.store_name;

-- Q9. Customers with no orders placed yet (RIGHT JOIN)
SELECT c.customer_id, c.customer_name, c.city
FROM orders o
RIGHT JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- Q10. Complete return & refund audit trail per order
SELECT o.order_id, c.customer_name, p.product_name,
       r.return_qty, COALESCE(rf.refund_amount, 0.00) AS refunded_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON o.product_id = p.product_id
JOIN returns r ON o.order_id = r.order_id
LEFT JOIN refunds rf ON r.return_id = rf.return_id;

-- TASK 2: DEMONSTRATE NULL PITFALL WITH NOT IN & FIX WITH NOT EXISTS

-- 2A. PITFALL: Returns 0 rows because refunds.return_id contains a NULL value!
SELECT return_id, order_id, return_reason
FROM returns
WHERE return_id NOT IN (SELECT return_id FROM refunds);

-- 2B. FIX: Correctly returns return_id = 3 using NOT EXISTS
SELECT r.return_id, r.order_id, r.return_reason
FROM returns r
WHERE NOT EXISTS (
    SELECT 1
    FROM refunds rf
    WHERE rf.return_id = r.return_id
);

-- TASK 3: COMPARE STORE REFUND WITH OTHER STORES IN SAME REGION (ANY & ALL)

-- 3A. ALL: Stores whose total refund is greater than ALL other stores in their region
SELECT s1.store_name, s1.region, COALESCE(SUM(rf1.refund_amount), 0) AS store_refund
FROM stores s1
LEFT JOIN orders o1 ON s1.store_id = o1.store_id
LEFT JOIN returns r1 ON o1.order_id = r1.order_id
LEFT JOIN refunds rf1 ON r1.return_id = rf1.return_id
GROUP BY s1.store_id, s1.store_name, s1.region
HAVING COALESCE(SUM(rf1.refund_amount), 0) > ALL (
    SELECT COALESCE(SUM(rf2.refund_amount), 0)
    FROM stores s2
    LEFT JOIN orders o2 ON s2.store_id = o2.store_id
    LEFT JOIN returns r2 ON o2.order_id = r2.order_id
    LEFT JOIN refunds rf2 ON r2.return_id = rf2.return_id
    WHERE s2.region = s1.region AND s2.store_id <> s1.store_id
    GROUP BY s2.store_id
);

-- 3B. ANY: Stores whose total refund is greater than ANY other store in their region
SELECT s1.store_name, s1.region, COALESCE(SUM(rf1.refund_amount), 0) AS store_refund
FROM stores s1
LEFT JOIN orders o1 ON s1.store_id = o1.store_id
LEFT JOIN returns r1 ON o1.order_id = r1.order_id
LEFT JOIN refunds rf1 ON r1.return_id = rf1.return_id
GROUP BY s1.store_id, s1.store_name, s1.region
HAVING COALESCE(SUM(rf1.refund_amount), 0) > ANY (
    SELECT COALESCE(SUM(rf2.refund_amount), 0)
    FROM stores s2
    LEFT JOIN orders o2 ON s2.store_id = o2.store_id
    LEFT JOIN returns r2 ON o2.order_id = r2.order_id
    LEFT JOIN refunds rf2 ON r2.return_id = rf2.return_id
    WHERE s2.region = s1.region AND s2.store_id <> s1.store_id
    GROUP BY s2.store_id
);

-- TASK 4: TWO NESTED SUBQUERIES WITH EXECUTION RESULTS

-- 4A. Nested Subquery 1: Customers who returned products priced above the average product price
SELECT customer_name, city
FROM customers
WHERE customer_id IN (
SELECT o.customer_id
FROM orders o
JOIN returns r ON o.order_id = r.order_id
WHERE o.product_id IN (
SELECT product_id
FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products)
)
);
-- 4B. Nested Subquery 2: Products whose total returned units exceed the average returned units per product
SELECT product_name, category
FROM products
WHERE product_id IN (
SELECT o.product_id
FROM orders o
JOIN returns r ON o.order_id = r.order_id
GROUP BY o.product_id
HAVING SUM(r.return_qty) > (
SELECT AVG(prod_returns)
FROM (
SELECT SUM(r2.return_qty) AS prod_returns
FROM orders o2
JOIN returns r2 ON o2.order_id = r2.order_id
GROUP BY o2.product_id
) AS return_summary
)
);