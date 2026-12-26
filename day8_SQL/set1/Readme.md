# Rollback & Savepoint Execution Evidence

## Task 1: Atomic Transfer Validation & Execution
**Command:**
```sql
CALL sp_transfer_funds(101, 102, 5000.00, FALSE);
SELECT * FROM accounts WHERE account_id IN (101, 102);
```
**Output:**
```text
+------------+--------------+----------+--------+

| account_id | holder_name  | balance  | status |
+------------+--------------+----------+--------+

|        101 | Aarav Sharma | 45000.00 | ACTIVE |
|        102 | Priya Patel  | 25000.00 | ACTIVE |
+------------+--------------+----------+--------+
```

---

## Task 2: Deliberate Failure After Debit & Rollback Verification
**Command:**
```sql
CALL sp_transfer_funds(101, 102, 10000.00, TRUE);
```
**Error Output:**
```text
ERROR 1644 (45000): System failure after debit! Rolling back transaction.
```
**Verification Query & Output:**
```sql
SELECT * FROM accounts WHERE account_id IN (101, 102);
```
```text
+------------+--------------+----------+--------+

| account_id | holder_name  | balance  | status |
+------------+--------------+----------+--------+

|        101 | Aarav Sharma | 45000.00 | ACTIVE |
|        102 | Priya Patel  | 25000.00 | ACTIVE |
+------------+--------------+----------+--------+
```
**Conclusion:** Account 101 remained at `45000.00` and Account 102 remained at `25000.00`. The debit was completely rolled back.

---

## Task 3: Savepoint & Rollback to Savepoint (Fee Reversal)
**Verification Query & Output (After `ROLLBACK TO SAVEPOINT after_transfer` and `COMMIT`):**
```sql
SELECT * FROM accounts WHERE account_id IN (101, 102);
```
```text
+------------+--------------+----------+--------+

| account_id | holder_name  | balance  | status |
+------------+--------------+----------+--------+

|        101 | Aarav Sharma | 43000.00 | ACTIVE |
|        102 | Priya Patel  | 27000.00 | ACTIVE |
+------------+--------------+----------+--------+
```
```sql
SELECT * FROM transactions WHERE account_id = 101 ORDER BY txn_id;
```
```text
+--------+------------+----------+----------+---------------+---------------------+----------------------+

| txn_id | account_id | txn_type | amount   | balance_after | txn_date            | remarks              |
+--------+------------+----------+----------+---------------+---------------------+----------------------+

|      1 |        101 | CREDIT   | 50000.00 |      50000.00 | 2026-12-01 09:00:00 | Opening Deposit      |
|      3 |        101 | DEBIT    |  5000.00 |      45000.00 | 2026-12-24 16:30:00 | Transfer to Acc 102  |
|      5 |        101 | DEBIT    |  2000.00 |      43000.00 | 2026-12-24 16:31:00 | NEFT Transfer to 102 |
+--------+------------+----------+----------+---------------+---------------------+----------------------+
```
**Conclusion:** The `2000.00` transfer was retained, while the `50.00` fee debit and its transaction log entry were undone.
