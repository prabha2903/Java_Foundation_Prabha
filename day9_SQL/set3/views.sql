USE telecom_db;

CREATE OR REPLACE VIEW vw_prepaid_subscribers AS
SELECT 
    subscriber_id,
    msisdn,
    full_name,
    city,
    balance,
    plan_expiry_date
FROM subscribers
WHERE account_type = 'PREPAID';

CREATE OR REPLACE VIEW vw_recharge_summary AS
SELECT 
    s.subscriber_id,
    s.msisdn,
    s.full_name,
    s.city,
    s.balance AS current_balance,
    COUNT(r.recharge_id) AS total_recharges,
    COALESCE(SUM(r.amount), 0.00) AS total_recharged_amount,
    MAX(r.recharged_at) AS last_recharge_date
FROM vw_prepaid_subscribers s
LEFT JOIN recharge_history r ON s.subscriber_id = r.subscriber_id
GROUP BY s.subscriber_id, s.msisdn, s.full_name, s.city, s.balance;

SELECT * FROM vw_prepaid_subscribers;
SELECT * FROM vw_recharge_summary;
