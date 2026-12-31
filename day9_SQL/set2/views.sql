USE insurance_db;

CREATE OR REPLACE VIEW vw_policy_due AS
SELECT 
    p.policy_id,
    p.policy_number,
    pr.product_name,
    p.start_date,
    p.end_date AS due_date,
    DATEDIFF(p.end_date, CURDATE()) AS days_until_due,
    p.status,
    c.customer_id,
    c.customer_name,
    c.city
FROM policies p
JOIN customers c ON p.customer_id = c.customer_id
JOIN products pr ON p.product_id = pr.product_id
WHERE p.status = 'ACTIVE'
  AND p.end_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY);

SELECT * FROM vw_policy_due;
