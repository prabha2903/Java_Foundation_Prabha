# Day 7 – Set 3: Retail Returns and Refunds

## Task 2: `NULL` Pitfall with `NOT IN` vs `NOT EXISTS`
* **Why `NOT IN` Fails:** In SQL three-valued logic, `x NOT IN (1, 2, NULL)` evaluates to `x <> 1 AND x <> 2 AND x <> NULL`, which always yields `UNKNOWN` (never `TRUE`). Because `refunds` has a row with `return_id = NULL`, `NOT IN` returns **0 rows**.
* **How `NOT EXISTS` Fixes It:** `NOT EXISTS` checks row existence using a correlated equality condition (`rf.return_id = r.return_id`). `NULL` rows do not match and are safely ignored, returning `return_id = 3` (`Rohan Shah` – Color Faded).

---

## Task 3: Regional Store Refund Comparison (`ALL` & `ANY`)

| store_name | region | store_refund | Comparison Result |
| :--- | :--- | :--- | :--- |
| Chennai T-Nagar | South | 10000.00 | Greater than `ALL` & `ANY` other South stores (`3000.00`) |

*(In the `West` region, both stores have `0.00` refunded so neither exceeds the other.)*

---

## Task 4: Two Nested Subqueries & Execution Results

### 4A. Customers Who Returned Above-Average Priced Products (`unit_price > 2875.00`)

| customer_name | city |
| :--- | :--- |
| Arun Prakash | Chennai |
| Meera Iyer | Bengaluru |

### 4B. Products Whose Returned Units Exceed Average Returned Units (`> 2.00`)

| product_name | category |
| :--- | :--- |
| Cotton Jacket | Apparel |

---

## Task 5: How the Ten Solutions Change at 100x Data Volume

| Q# | Query Area | Impact at 100x Scale & Required Optimization |
| :--- | :--- | :--- |
| **Q1** | Product return rate (`> 10%`) | Full table scans on `orders` and `returns` slow down; add composite indexes on `(product_id, order_id)` and pre-aggregate daily sales/returns into a summary table. |
| **Q2** | Customers with returns, no refund | `LEFT JOIN ... IS NULL` scans large unindexed `refunds`; add an index on `refunds(return_id)` so MySQL uses an efficient anti-join index lookup. |
| **Q3** | Stores with highest refund value | Multi-table `LEFT JOIN` + `GROUP BY` creates large temporary tables on disk; index `orders(store_id)` and `returns(order_id)` or materialize store-level totals. |
| **Q4** | Employees and managers (Self Join) | Remains fast even at 100x because employee headcount grows slowly compared to transaction tables; keep `manager_id` indexed. |
| **Q5** | Stores with zero returns | Scanning millions of `orders` just to find empty stores becomes wasteful; switch to `NOT EXISTS` with an index on `orders(store_id)` to short-circuit on the first match. |
| **Q6** | Return count by reason | `GROUP BY return_reason` requires a heavy filesort on text strings; normalize `return_reason` into a lookup `reason_id` integer column and index it. |
| **Q7** | Products never returned | Multi-hop `LEFT JOIN` becomes expensive; rewrite using `NOT EXISTS` against an indexed `(product_id)` join path. |
| **Q8** | Average refund days per store | `DATEDIFF()` across millions of rows increases CPU load; index `(return_date, refund_date)` and filter to a recent rolling window (e.g., last 90 days). |
| **Q9** | Customers with no orders | `RIGHT JOIN` on millions of orders slows down; rewrite as `LEFT JOIN` or `NOT EXISTS` with a covering index on `orders(customer_id)`. |
| **Q10** | Full return & refund audit trail | Returning all rows at once causes network and memory bottlenecks; enforce `LIMIT`/`OFFSET` pagination and date-range partitioning on `orders` and `returns`. |
