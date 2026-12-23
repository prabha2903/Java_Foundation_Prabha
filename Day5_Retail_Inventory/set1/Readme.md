# Day 5 – Retail Inventory Management

## Task 1: Normalisation (3NF) & Anomalies

### Anomalies in Original Spreadsheet:
* **Insert Anomaly:** Cannot add a new supplier unless they supply at least one product.
* **Update Anomaly:** Updating a supplier's phone number requires modifying multiple rows; missing one leads to data inconsistency.
* **Delete Anomaly:** Deleting a discontinued product deletes the supplier's information if they supply no other items.

### 3NF Decomposition:
1. `categories` (`category_id`, `category_name`)
2. `suppliers` (`supplier_id`, `supplier_name`, `supplier_phone`)
3. `warehouses` (`warehouse_id`, `warehouse_name`, `location`)
4. `products` (`sku`, `product_name`, `category_id`, `supplier_id`, `reorder_level`, `is_discontinued`)
5. `inventory` (`inventory_id`, `sku`, `warehouse_id`, `quantity`)

---

## Task 4: UPDATE & DELETE with Before/After SELECT

### 4A. Correct Supplier Phone Number (`supplier_id = 1`)

**Before Updating:**

| supplier_id | supplier_name | supplier_phone |
| :--- | :--- | :--- |
| 1 | Alpha Traders | 9840111111 |

**After Updating:**

| supplier_id | supplier_name | supplier_phone |
| :--- | :--- | :--- |
| 1 | Alpha Traders | 9999988888 |

### 4B. Remove Discontinued SKUs (`is_discontinued = TRUE`)

**Before Deleting:**

| sku | product_name | category_id | supplier_id | reorder_level | is_discontinued |
| :--- | :--- | :--- | :--- | :--- | :--- |
| SKU109 | Old Cricket Bat | 9 | 9 | 8 | 1 |
| SKU110 | Expired Face Wash | 10 | 10 | 15 | 1 |

**After Deleting:**
*0 rows returned (Discontinued SKUs removed from `inventory` and `products`).*

---

## Task 5: System Database Exploration (`information_schema`)

### 1. System Databases Explored:
* `information_schema` (79 metadata views/tables)
* `mysql` (38 user/privilege tables)
* `performance_schema` (112 server metrics tables)
* `sys` (101 human-readable diagnostic views)

### 2. Schema Tables, Engine & Row Count (`retail_inventory`):

| Table Name | Storage Engine | Row Count |
| :--- | :--- | :--- |
| categories | InnoDB | 10 |
| inventory | InnoDB | 8 |
| products | InnoDB | 8 |
| suppliers | InnoDB | 10 |
| warehouses | InnoDB | 10 |


21:06:48	INSERT INTO categories (category_name) VALUES ('Electronics')	Error Code: 1062. Duplicate entry 'Electronics' for key 'categories.category_name'	0.015 sec
