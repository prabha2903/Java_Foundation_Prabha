USE bank_core;

-- TASK 4: Monthly statement using CTE, ROW_NUMBER() and LAG() 
WITH MonthlyStatement AS (
    SELECT 
        t.txn_id,
        t.account_id,
        a.holder_name,
        t.txn_date,
        t.txn_type,
        t.amount,
        t.balance_after AS closing_balance,
        t.remarks
    FROM transactions t
    JOIN accounts a ON t.account_id = a.account_id
    WHERE t.txn_date >= '2026-12-01 00:00:00'
      AND t.txn_date < '2027-01-01 00:00:00'
)
SELECT 
    account_id,
    holder_name,
    ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY txn_date, txn_id) AS txn_no,
    txn_date,
    txn_type,
    remarks,
    COALESCE(
        LAG(closing_balance) OVER (PARTITION BY account_id ORDER BY txn_date, txn_id),
        0.00
    ) AS previous_balance,
    amount AS txn_amount,
    closing_balance
FROM MonthlyStatement
ORDER BY account_id, txn_no;
