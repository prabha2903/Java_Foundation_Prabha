USE telecom_db;

DELIMITER $$

-- Task 3
DROP FUNCTION IF EXISTS fn_validity_days_left$$
CREATE FUNCTION fn_validity_days_left(
    p_expiry_date DATE
)
RETURNS INT
DETERMINISTIC
NO SQL
BEGIN
    DECLARE v_days INT;
    SET v_days = DATEDIFF(p_expiry_date, CURDATE());
    RETURN IF(v_days > 0, v_days, 0);
END$$

-- Tasks 2 & 5
DROP PROCEDURE IF EXISTS sp_recharge$$
CREATE PROCEDURE sp_recharge(
    IN p_subscriber_id INT,
    IN p_plan_id INT,
    IN p_amount DECIMAL(10, 2),
    OUT p_new_balance DECIMAL(10, 2)
)
BEGIN
    DECLARE v_account_type VARCHAR(20);
    DECLARE v_current_balance DECIMAL(10, 2);
    DECLARE v_expiry_date DATE;
    DECLARE v_plan_amount DECIMAL(10, 2);
    DECLARE v_validity_days INT;
    DECLARE v_is_active BOOLEAN;

    -- Task 5
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_new_balance = NULL;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT account_type, balance, plan_expiry_date
    INTO v_account_type, v_current_balance, v_expiry_date
    FROM subscribers
    WHERE subscriber_id = p_subscriber_id
    FOR UPDATE;

    IF v_account_type IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Recharge Error: Subscriber not found.';
    ELSEIF v_account_type <> 'PREPAID' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Recharge Error: Postpaid numbers cannot use prepaid recharge.';
    END IF;

    SELECT plan_amount, validity_days, is_active
    INTO v_plan_amount, v_validity_days, v_is_active
    FROM plans
    WHERE plan_id = p_plan_id;

    IF v_plan_amount IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Recharge Error: Invalid plan ID.';
    ELSEIF v_is_active = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Recharge Error: Selected plan is inactive.';
    END IF;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Recharge Error: Recharge amount must be greater than zero.';
    ELSEIF p_amount <> v_plan_amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Recharge Error: Amount does not match selected plan price.';
    END IF;

    SET p_new_balance = v_current_balance + p_amount;

    UPDATE subscribers
    SET balance = p_new_balance,
        plan_expiry_date = DATE_ADD(GREATEST(v_expiry_date, CURDATE()), INTERVAL v_validity_days DAY)
    WHERE subscriber_id = p_subscriber_id;

    INSERT INTO recharge_history (subscriber_id, plan_id, amount)
    VALUES (p_subscriber_id, p_plan_id, p_amount);

    COMMIT;
END$$

DELIMITER ;

-- Task 3 
SELECT 
    subscriber_id,
    msisdn,
    full_name,
    balance,
    plan_expiry_date,
    fn_validity_days_left(plan_expiry_date) AS validity_days_left,
    CASE 
        WHEN fn_validity_days_left(plan_expiry_date) = 0 THEN 'EXPIRED'
        WHEN fn_validity_days_left(plan_expiry_date) <= 7 THEN 'EXPIRING SOON'
        ELSE 'ACTIVE'
    END AS validity_status
FROM vw_prepaid_subscribers;

SET @updated_bal = 0;
CALL sp_recharge(1, 1, 199.00, @updated_bal);
SELECT @updated_bal AS new_balance_after_recharge;
