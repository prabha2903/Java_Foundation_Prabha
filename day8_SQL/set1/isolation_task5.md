# Task 5: Autocommit & Isolation-Level Experiment Note

## 1. Effect of `autocommit`
- **`SET autocommit = 1` (Default):** Every individual DML statement (`INSERT`, `UPDATE`, `DELETE`) is treated as a standalone transaction and committed immediately upon completion. `ROLLBACK` has no effect once the statement finishes.
- **`SET autocommit = 0`:** A transaction begins implicitly with the first SQL statement. All changes remain uncommitted, locked, and hidden from other sessions until an explicit `COMMIT` or `ROLLBACK` is executed.

---

## 2. Two-Session Experiment: `READ COMMITTED` vs `REPEATABLE READ`

### Experiment A: `READ COMMITTED`

| Step | Session A | Session B |
| :--- | :--- | :--- |
| 1 | `USE bank_core;`<br>`SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;`<br>`START TRANSACTION;`<br>`SELECT balance FROM accounts WHERE account_id = 101;`<br>*Output: `43000.00`* | `USE bank_core;`<br>`START TRANSACTION;` |
| 2 | *(Idle)* | `UPDATE accounts SET balance = 40000.00 WHERE account_id = 101;`<br>`COMMIT;` |
| 3 | `SELECT balance FROM accounts WHERE account_id = 101;`<br>*Output: `40000.00` (Non-Repeatable Read)*<br>`COMMIT;` | *(Idle)* |

### Experiment B: `REPEATABLE READ` (InnoDB Default)

| Step | Session A | Session B |
| :--- | :--- | :--- |
| 1 | `USE bank_core;`<br>`SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;`<br>`START TRANSACTION;`<br>`SELECT balance FROM accounts WHERE account_id = 101;`<br>*Output: `40000.00`* | `USE bank_core;`<br>`START TRANSACTION;` |
| 2 | *(Idle)* | `UPDATE accounts SET balance = 38000.00 WHERE account_id = 101;`<br>`COMMIT;` |
| 3 | `SELECT balance FROM accounts WHERE account_id = 101;`<br>*Output: `40000.00` (Consistent Snapshot)*<br>`COMMIT;` | *(Idle)* |
| 4 | `SELECT balance FROM accounts WHERE account_id = 101;`<br>*Output: `38000.00` (Visible after commit)* | *(Idle)* |

---

## 3. Comparison Summary
- **`READ COMMITTED`:** Takes a fresh read snapshot for every `SELECT` query inside a transaction. Any changes committed by concurrent sessions become visible immediately, causing **non-repeatable reads**.
- **`REPEATABLE READ`:** Uses InnoDB Multi-Version Concurrency Control to establish a single snapshot at the **first `SELECT`** in the transaction. Repeated reads within the same transaction always return identical data, preventing dirty reads and non-repeatable reads.
