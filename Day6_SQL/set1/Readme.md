# Day 6 – Set 1: Retail Sales Reporting

---

## Task 1: Eight Core Reporting Queries & Expected Results

### 1.1 Top-5 Products by Revenue
```sql
SELECT p.product_name, SUM(oi.quantity * p.unit_price) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 5;
```
**Result:**

| product_name | total_revenue |
| :--- | :--- |
| Laptop Pro | 120000.00 |
| Study Desk | 12000.00 |
| Coffee Maker | 9000.00 |
| Office Chair | 8000.00 |
| Wireless Mouse | 5000.00 |

### 1.2 Month-Wise Sales
```sql
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
       SUM(oi.quantity * p.unit_price) AS monthly_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY sales_month
ORDER BY sales_month;
```
**Result:**

| sales_month | monthly_sales |
| :--- | :--- |
| 2026-10 | 70000.00 |
| 2026-11 | 81000.00 |
| 2026-12 | 5000.00 |

### 1.3 Customers with More Than Three Orders (`HAVING`)
```sql
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 3;
```
**Result:**

| customer_id | customer_name | total_orders |
| :--- | :--- | :--- |
| 1 | Arun Kumar | 4 |

### 1.4 Average Basket Value per City
```sql
SELECT c.city, ROUND(AVG(order_totals.basket_value), 2) AS avg_basket_value
FROM customers c
JOIN (
    SELECT o.order_id, o.customer_id, SUM(oi.quantity * p.unit_price) AS basket_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY o.order_id, o.customer_id
) order_totals ON c.customer_id = order_totals.customer_id
GROUP BY c.city;
```
**Result:**

| city | avg_basket_value |
| :--- | :--- |
| Chennai | 28400.00 |
| Bengaluru | 12000.00 |
| Mumbai | 2000.00 |

### 1.5 Orders Without Payment (`LEFT JOIN`)
```sql
SELECT o.order_id, c.customer_name, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN payments pay ON o.order_id = pay.order_id
WHERE pay.payment_id IS NULL;
```
**Result:**

| order_id | customer_name | order_date |
| :--- | :--- | :--- |
| 7 | Sneha Nair | 2026-12-01 |

### 1.6 Customers with No Orders
```sql
SELECT c.customer_id, c.customer_name, c.city
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;
```
**Result:**

| customer_id | customer_name | city |
| :--- | :--- | :--- |
| 5 | Karthik Raja | Coimbatore |

### 1.7 Product-Category Revenue Share
```sql
SELECT p.category,
       SUM(oi.quantity * p.unit_price) AS category_revenue,
       ROUND((SUM(oi.quantity * p.unit_price) * 100.0) /
             (SELECT SUM(oi2.quantity * p2.unit_price)
              FROM order_items oi2 JOIN products p2 ON oi2.product_id = p2.product_id), 2) AS revenue_share_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;
```
**Result:**

| category | category_revenue | revenue_share_pct |
| :--- | :--- | :--- |
| Electronics | 125000.00 | 80.13 |
| Furniture | 20000.00 | 12.82 |
| Appliances | 9000.00 | 5.77 |
| Accessories | 2000.00 | 1.28 |

### 1.8 Day with the Highest Sales
```sql
SELECT o.order_date, SUM(oi.quantity * p.unit_price) AS daily_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY o.order_date
ORDER BY daily_sales DESC
LIMIT 1;
```
**Result:**

| order_date | daily_sales |
| :--- | :--- |
| 2026-11-12 | 72000.00 |

---

## Task 2: String, Date & Math Functions (`UPPER`, `CONCAT`, `DATEDIFF`, `DATE_FORMAT`, `ROUND`)

```sql
SELECT o.order_id,
       CONCAT(UPPER(c.customer_name), ' (', c.city, ')') AS customer_label,
       DATE_FORMAT(o.order_date, '%d-%b-%Y') AS formatted_order_date,
       DATEDIFF(o.shipped_date, o.order_date) AS days_to_ship,
       ROUND(SUM(oi.quantity * p.unit_price), 0) AS rounded_order_total
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY o.order_id, c.customer_name, c.city, o.order_date, o.shipped_date;
```
**Result:**

| order_id | customer_label | formatted_order_date | days_to_ship | rounded_order_total |
| :--- | :--- | :--- | :--- | :--- |
| 1 | ARUN KUMAR (Chennai) | 05-Oct-2026 | 2 | 62000 |
| 2 | ARUN KUMAR (Chennai) | 15-Oct-2026 | 3 | 8000 |
| 3 | ARUN KUMAR (Chennai) | 02-Nov-2026 | 2 | 9000 |
| 4 | ARUN KUMAR (Chennai) | 10-Dec-2026 | 1 | 3000 |
| 5 | PRIYA SHARMA (Bengaluru) | 12-Nov-2026 | 3 | 12000 |
| 6 | VIKRAM SETH (Chennai) | 12-Nov-2026 | 2 | 60000 |
| 7 | SNEHA NAIR (Mumbai) | 01-Dec-2026 | NULL | 2000 |

---

## Task 3: `NULL` Behaviour in `COUNT(*)`, `COUNT(column)`, `SUM`, and `AVG`

### 3.1 `COUNT(*)` vs `COUNT(email)` (`customers` table)
```sql
SELECT COUNT(*) AS total_rows, COUNT(email) AS non_null_emails FROM customers;
```
**Result:**

| total_rows | non_null_emails |
| :--- | :--- |
| 5 | 3 |

* `COUNT(*)` counts all `5` rows including `NULL`s, while `COUNT(email)` skips the `2` `NULL` emails and returns `3`.

### 3.2 `SUM(discount)` vs `AVG(discount)` (`order_items` table)
```sql
SELECT COUNT(*) AS total_items,
       COUNT(discount) AS discounted_items_count,
       SUM(discount) AS total_discount,
       ROUND(AVG(discount), 2) AS avg_of_non_null_discounts,
       ROUND(AVG(COALESCE(discount, 0)), 2) AS avg_including_nulls_as_zero
FROM order_items;
```
**Result:**

| total_items | discounted_items_count | total_discount | avg_of_non_null_discounts | avg_including_nulls_as_zero |
| :--- | :--- | :--- | :--- | :--- |
| 8 | 4 | 3600.00 | 900.00 | 450.00 |

* `SUM(discount)` ignores `NULL`s (`3600.00`). `AVG(discount)` divides `3600.00` by `4` non-null rows (`900.00`), whereas `AVG(COALESCE(discount, 0))` treats `NULL`s as `0` and divides by all `8` rows (`450.00`).

---

## Task 4: Difference Between `WHERE` and `HAVING`

Using **Task 1.3 (Customers with more than 3 orders)**:
* **`WHERE`** filters individual rows **before** `GROUP BY` executes and cannot use aggregate functions.
* **`HAVING`** filters grouped summary rows **after** `GROUP BY` and aggregate functions (`COUNT`, `SUM`, `AVG`) are evaluated.

```sql
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE c.city = 'Chennai'          -- Filters rows BEFORE grouping
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 3;     -- Filters groups AFTER aggregation
```

---

## Task 5: Result Set Documentation Summary
All result sets for **Task 1 (Queries 1.1–1.8)**, **Task 2**, and **Task 3 (3.1–3.2)** are documented directly beneath each query above and verified against `reports.sql`.
