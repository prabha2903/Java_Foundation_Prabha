# Day 5 – Set 2: Bank Branch Accounts

## Task 1: Normalisation (3NF/BCNF) & Keys

### Tables (3NF / BCNF)
1. `branches` (`branch_id`, `branch_name`, `branch_city`)
2. `relationship_managers` (`rm_id`, `rm_name`, `branch_id`)
3. `customers` (`customer_id`, `customer_name`, `address`, `phone`)
4. `accounts` (`account_id`, `account_number`, `customer_id`, `branch_id`, `rm_id`, `account_type`, `balance`, `opened_date`)

### Keys
* **Candidate Keys:** `account_id`, `account_number` (`accounts`); `customer_id`, `phone` (`customers`).
* **Composite Key:** `(branch_id, rm_name)` or `(customer_id, account_id)`.

### ER Diagram
![ER Diagram](set2_ER.png)

---

## Task 2: Data Types Chosen
* `DECIMAL(15,2)` (`balance`): Used for money instead of `FLOAT`/`DOUBLE` to avoid rounding errors.
* `INT AUTO_INCREMENT` (Primary Keys): For sequential ID generation and faster indexing.
* `VARCHAR` (`account_number`, `customer_name`, `address`): Saves space for variable-length text and keeps leading zeros in account numbers.
* `DATE` (`opened_date`): Used for date range filtering (`BETWEEN`).

---

## Task 3: DROP vs TRUNCATE vs DELETE

| Command | Type | Effect on Data/Table | AUTO_INCREMENT | Rollback |
| :--- | :--- | :--- | :--- | :--- |
| `DELETE` | DML | Deletes matching rows (`WHERE`) or all rows | Does not reset | Possible (inside transaction) |
| `TRUNCATE` | DDL | Clears all rows at once | Resets to 1 | Not possible |
| `DROP` | DDL | Deletes both data and table structure | Table removed | Not possible |

---

## Task 4: Last Quarter High-Balance Accounts Output

| account_number | customer_name | account_type | balance | opened_date |
| :--- | :--- | :--- | :--- | :--- |
| ACC1001 | Rahul Dravid | Savings | 75000.00 | 2026-10-15 |
| ACC1002 | Sneha Nair | Current | 150000.00 | 2026-11-05 |
| ACC1003 | Vikram Seth | Fixed Deposit | 250000.00 | 2026-12-01 |
| ACC1005 | Suresh Raina | Savings | 95000.00 | 2026-11-22 |

---

## Task 5: ALTER TABLE Effects

1. **Add Column (`kyc_status`):** Added `kyc_status VARCHAR(20) NOT NULL DEFAULT 'Pending'` to `customers`. Existing records got `'Pending'` by default.
2. **Drop Constraint (`chk_balance`):** Removed `chk_balance` (`balance >= 0.00`) from `accounts`.
3. **Rename Table:** Renamed `relationship_managers` to `branch_rms`. Foreign key reference in `accounts` updated automatically.

**Tables after rename (`SHOW TABLES;`):**
```text
accounts
branch_rms
branches
customers
```
