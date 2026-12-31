USE insurance_db;

CREATE TABLE IF NOT EXISTS policy_audit (
    audit_id INT PRIMARY KEY AUTO_INCREMENT,
    policy_id INT NOT NULL,
    action_type VARCHAR(50) NOT NULL,
    old_premium DECIMAL(12, 2),
    new_premium DECIMAL(12, 2),
    remarks VARCHAR(255),
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

DELIMITER $$

-- Task 3
DROP FUNCTION IF EXISTS fn_premium_with_no_claim_discount$$
CREATE FUNCTION fn_premium_with_no_claim_discount(
    p_base_premium DECIMAL(12, 2),
    p_claim_count INT
) 
RETURNS DECIMAL(12, 2)
DETERMINISTIC
NO SQL
BEGIN
    DECLARE v_discount_rate DECIMAL(4, 2) DEFAULT 0.00;

    IF p_claim_count = 0 THEN
        SET v_discount_rate = 0.15;
    ELSEIF p_claim_count = 1 THEN
        SET v_discount_rate = 0.05;
    ELSE
        SET v_discount_rate = 0.00;
    END IF;

    RETURN ROUND(p_base_premium * (1 - v_discount_rate), 2);
END$$

-- Task 2
DROP PROCEDURE IF EXISTS sp_renew_policy$$
CREATE PROCEDURE sp_renew_policy(
    IN p_policy_id INT
)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_start_date DATE;
    DECLARE v_end_date DATE;
    DECLARE v_old_premium DECIMAL(12, 2);
    DECLARE v_new_premium DECIMAL(12, 2);
    DECLARE v_total_claims INT DEFAULT 0;
    DECLARE v_pending_claims INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT status, start_date, end_date
    INTO v_status, v_start_date, v_end_date
    FROM policies
    WHERE policy_id = p_policy_id
    FOR UPDATE;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renewal Failed: Policy ID does not exist.';
    ELSEIF UPPER(v_status) <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renewal Failed: Policy is not ACTIVE.';
    END IF;

    SELECT COUNT(*) INTO v_pending_claims
    FROM claims
    WHERE policy_id = p_policy_id
      AND claim_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY);

    IF v_pending_claims > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renewal Failed: Policy has a pending claim within the last 30 days.';
    END IF;

    SELECT amount INTO v_old_premium
    FROM premiums
    WHERE policy_id = p_policy_id
    ORDER BY paid_date DESC, premium_id DESC
    LIMIT 1;

    IF v_old_premium IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renewal Failed: No prior premium record found for this policy.';
    END IF;

    SELECT COUNT(*) INTO v_total_claims
    FROM claims
    WHERE policy_id = p_policy_id;

    SET v_new_premium = fn_premium_with_no_claim_discount(v_old_premium, v_total_claims);

    UPDATE policies
    SET start_date = DATE_ADD(v_end_date, INTERVAL 1 DAY),
        end_date   = DATE_ADD(v_end_date, INTERVAL 1 YEAR)
    WHERE policy_id = p_policy_id;

    INSERT INTO premiums (policy_id, amount, paid_date)
    VALUES (p_policy_id, v_new_premium, CURDATE());

    INSERT INTO policy_audit (policy_id, action_type, old_premium, new_premium, remarks)
    VALUES (
        p_policy_id,
        'RENEWAL',
        v_old_premium,
        v_new_premium,
        CONCAT('Policy renewed; historical claims: ', v_total_claims)
    );

    COMMIT;
END$$

DELIMITER ;

-- Task 3 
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
