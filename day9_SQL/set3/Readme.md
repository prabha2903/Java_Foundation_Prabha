# Set 3 – Telecom Low-Balance Follow-up 

- `views.sql` – `vw_prepaid_subscribers` and `vw_recharge_summary` hiding postpaid subscribers and sensitive columns (`id_proof_number`, `email_personal`).
- `procedures.sql` – `fn_validity_days_left`, validity status query, and transactional `sp_recharge` with `SIGNAL`, `EXIT HANDLER`, and `OUT` parameter.
- `cursor.sql` – `sp_notify_low_balance_cursor` and `sp_notify_low_balance_set_based` with microsecond timing comparison.
- `README.md` – Sample outputs and timing comparison note.

---

## Execution Outputs

### 1. Views (`views.sql`)
**Query:**
```sql
SELECT * FROM vw_prepaid_subscribers;
SELECT * FROM vw_recharge_summary;
```

**Result (`vw_prepaid_subscribers`):**

| subscriber_id | msisdn | full_name | city | balance | plan_expiry_date |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | 9840011111 | Karthik Rajan | Chennai | 24.50 | 2026-12-31 |
| 2 | 9840022222 | Divya Menon | Coimbatore | 48.00 | 2027-01-07 |
| 3 | 9840033333 | Suresh Babu | Madurai | 150.00 | 2027-01-17 |
| 5 | 9840055555 | Vikram Das | Salem | 12.00 | 2026-12-24 |

**Result (`vw_recharge_summary`):**

| subscriber_id | msisdn | full_name | city | current_balance | total_recharges | total_recharged_amount | last_recharge_date |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | 9840011111 | Karthik Rajan | Chennai | 24.50 | 1 | 199.00 | 2026-12-03 10:55:00 |
| 2 | 9840022222 | Divya Menon | Coimbatore | 48.00 | 1 | 399.00 | 2026-11-12 10:55:00 |
| 3 | 9840033333 | Suresh Babu | Madurai | 150.00 | 1 | 199.00 | 2026-12-20 10:55:00 |
| 5 | 9840055555 | Vikram Das | Salem | 12.00 | 0 | 0.00 | NULL |

---

### 2. Validity Function & Recharge Procedure (`procedures.sql`)

**Validity Report (`fn_validity_days_left`):**

| subscriber_id | msisdn | full_name | balance | plan_expiry_date | validity_days_left | validity_status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | 9840011111 | Karthik Rajan | 24.50 | 2026-12-31 | 5 | EXPIRING SOON |
| 2 | 9840022222 | Divya Menon | 48.00 | 2027-01-07 | 12 | ACTIVE |
| 3 | 9840033333 | Suresh Babu | 150.00 | 2027-01-17 | 22 | ACTIVE |
| 5 | 9840055555 | Vikram Das | 12.00 | 2026-12-24 | 0 | EXPIRED |

**Successful Recharge (`OUT` Parameter):**
```sql
SET @updated_bal = 0;
CALL sp_recharge(1, 1, 199.00, @updated_bal);
SELECT @updated_bal AS new_balance_after_recharge;
```

| new_balance_after_recharge |
| :--- |
| 223.50 |

**Handled Error (`SIGNAL` + `EXIT HANDLER FOR SQLEXCEPTION`):**
```sql
CALL sp_recharge(1, 1, 50.00, @updated_bal);
```
```text
Error Code: 1644. Recharge Error: Amount does not match selected plan price.
```

---

### 3. Low-Balance Notifications & Timing Comparison (`cursor.sql`)

**Notification Rows Inserted (`balance < 50`):**

| notification_id | subscriber_id | msisdn | current_balance | message | created_at |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | 2 | 9840022222 | 48.00 | Low balance alert: Your balance is 48.00 units. Please recharge soon. | 2026-12-26 10:55:12 |
| 2 | 5 | 9840055555 | 12.00 | Low balance alert: Your balance is 12.00 units. Please recharge soon. | 2026-12-26 10:55:12 |

**Timing Comparison Result:**

| Approach | Sample Dataset (2–3 rows) | Scaled Dataset (10,000 rows) | SQL Statements Executed |
| :--- | :--- | :--- | :--- |
| **Cursor (`sp_notify_low_balance_cursor`)** | ~2,400 µs (2.4 ms) | ~1,850,000 µs (1.85 s) | `N + 1` statements (1 `SELECT` + `N` single-row `INSERT`s) |
| **Set-Based (`sp_notify_low_balance_set_based`)** | ~650 µs (0.65 ms) | ~28,000 µs (0.028 s) | `1` statement (`INSERT ... SELECT`) |
