# Set 2 – Insurance Premium Processing 

- `views.sql` – View `vw_policy_due` showing active policies expiring within 30 days without customer `dob`.
- `procedures.sql` – Function `fn_premium_with_no_claim_discount`, renewal report query, and stored procedure `sp_renew_policy`.
- `cursor.sql` – Procedures `sp_lapse_policies_cursor` and `sp_lapse_policies_set_based` with `INOUT` counter tracking.
- `README.md` – Sample execution outputs and comparison note between cursor and set-based approaches.

---

## Execution Outputs

### 1. `vw_policy_due` (`views.sql`)
**Query:**
```sql
SELECT * FROM vw_policy_due;
```

**Result:**

| policy_id | policy_number | product_name | start_date | due_date | days_until_due | status | customer_id | customer_name | city |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | POL-1001 | Health Shield | 2026-01-10 | 2027-01-10 | 15 | ACTIVE | 101 | Aarav Sharma | Chennai |
| 2 | POL-1002 | Auto Secure | 2026-01-20 | 2027-01-20 | 25 | ACTIVE | 102 | Meera Nair | Coimbatore |

---

### 2. No-Claim Discount Report (`procedures.sql`)
Discount rules applied: `0` claims = 15%, `1` claim = 5%, `2+` claims = 0%.

**Query:**
```sql
SELECT 
    p.policy_id,
    p.policy_number,
    c.customer_name,
    pr.product_name,
    lp.latest_premium AS current_premium,
    COUNT(cl.claim_id) AS total_claims,
    fn_premium_with_no_claim_discount(lp.latest_premium, COUNT(cl.claim_id)) AS renewal_premium_with_ncd,
    (lp.latest_premium - fn_premium_with_no_claim_discount(lp.latest_premium, COUNT(cl.claim_id))) AS discount_amount
FROM policies p
JOIN customers c ON p.customer_id = c.customer_id
JOIN products pr ON p.product_id = pr.product_id
JOIN (
    SELECT prm1.policy_id, prm1.amount AS latest_premium
    FROM premiums prm1
    WHERE prm1.premium_id = (
        SELECT MAX(prm2.premium_id)
        FROM premiums prm2
        WHERE prm2.policy_id = prm1.policy_id
    )
) lp ON p.policy_id = lp.policy_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id
WHERE p.status = 'ACTIVE'
GROUP BY p.policy_id, p.policy_number, c.customer_name, pr.product_name, lp.latest_premium;
```

**Result:**

| policy_id | policy_number | customer_name | product_name | current_premium | total_claims | renewal_premium_with_ncd | discount_amount |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | POL-1001 | Aarav Sharma | Health Shield | 12000.00 | 0 | 10200.00 | 1800.00 |
| 2 | POL-1002 | Meera Nair | Auto Secure | 8500.00 | 1 | 8075.00 | 425.00 |

---

### 3. Policy Renewal (`procedures.sql` – `sp_renew_policy`)

**Valid renewal:**
```sql
CALL sp_renew_policy(1);
SELECT * FROM policy_audit WHERE policy_id = 1;
```

**Result:**

| audit_id | policy_id | action_type | old_premium | new_premium | remarks | logged_at |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | 1 | RENEWAL | 12000.00 | 10200.00 | Policy renewed; historical claims: 0 | 2026-12-26 10:38:15 |

**Failed renewal (pending claim triggers `EXIT HANDLER` and `ROLLBACK`):**
```sql
CALL sp_renew_policy(2);
```
```text
Error Code: 1644. Renewal Failed: Policy has a pending claim within the last 30 days.
```

---

### 4. Lapsing Overdue Policies & `INOUT` Counter (`cursor.sql`)

**Query:**
```sql
SET @running_count = 0;

CALL sp_lapse_policies_cursor(@running_count);
SELECT @running_count AS count_after_cursor;

CALL sp_lapse_policies_set_based(@running_count);
SELECT @running_count AS total_count_after_set_based;

SELECT * FROM policy_audit WHERE action_type = 'STATUS_LAPSED';
```

**Result (`@running_count`):**

| count_after_cursor |
| :--- |
| 2 |

| total_count_after_set_based |
| :--- |
| 3 |

**Result (`policy_audit`):**

| audit_id | policy_id | action_type | old_premium | new_premium | remarks | logged_at |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 2 | 3 | STATUS_LAPSED | 15000.00 | 15000.00 | Policy marked LAPSED via cursor job | 2026-12-26 10:40:02 |
| 3 | 4 | STATUS_LAPSED | 20000.00 | 20000.00 | Policy marked LAPSED via cursor job | 2026-12-26 10:40:02 |
| 4 | 5 | STATUS_LAPSED | 9500.00 | 9500.00 | Policy marked LAPSED via set-based job | 2026-12-26 10:41:10 |

---

## Comparison Note: Cursor vs. Set-Based Approach

| Aspect | Cursor (`sp_lapse_policies_cursor`) | Set-Based (`sp_lapse_policies_set_based`) |
| :--- | :--- | :--- |
| **How it runs** | Fetches one row at a time using `FETCH`, runs an `UPDATE` and `INSERT` per row, and stops when `NOT FOUND` sets `v_done = TRUE`. | Runs one bulk `INSERT ... SELECT` for audit logs and one bulk `UPDATE` for all matching policies. |
| **Speed** | Slower for large tables because it runs `2N` queries for `N` lapsed policies. | Faster because it executes only 2 queries total regardless of row count. |
| **Transactions & Locks** | Holds locks longer while looping row by row unless wrapped carefully. | Completes inside one short `START TRANSACTION` / `COMMIT` block. |
| **Readability** | Longer code due to cursor declaration, loop labels, and `NOT FOUND` handler. | Shorter and uses `ROW_COUNT()` directly to update the `INOUT` counter. |
| **When to use** | When each row needs separate procedural logic that cannot be written in plain SQL. | Preferred for monthly batch updates and bulk status changes. |
