USE telecom_db;

DELIMITER $$

-- Task 4 
DROP PROCEDURE IF EXISTS sp_notify_low_balance_cursor$$
CREATE PROCEDURE sp_notify_low_balance_cursor()
BEGIN
    DECLARE v_done INT DEFAULT FALSE;
    DECLARE v_subscriber_id INT;
    DECLARE v_msisdn VARCHAR(15);
    DECLARE v_balance DECIMAL(10, 2);

    DECLARE cur_low_bal CURSOR FOR
        SELECT subscriber_id, msisdn, balance
        FROM subscribers
        WHERE account_type = 'PREPAID'
          AND balance < 50.00;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    OPEN cur_low_bal;

    notify_loop: LOOP
        FETCH cur_low_bal INTO v_subscriber_id, v_msisdn, v_balance;
        IF v_done THEN
            LEAVE notify_loop;
        END IF;

        INSERT INTO low_balance_notifications (subscriber_id, msisdn, current_balance, message)
        VALUES (
            v_subscriber_id,
            v_msisdn,
            v_balance,
            CONCAT('Low balance alert: Your balance is ', v_balance, ' units. Please recharge soon.')
        );
    END LOOP;

    CLOSE cur_low_bal;
END$$

-- Task 4
DROP PROCEDURE IF EXISTS sp_notify_low_balance_set_based$$
CREATE PROCEDURE sp_notify_low_balance_set_based()
BEGIN
    INSERT INTO low_balance_notifications (subscriber_id, msisdn, current_balance, message)
    SELECT 
        subscriber_id,
        msisdn,
        balance,
        CONCAT('Low balance alert: Your balance is ', balance, ' units. Please recharge soon.')
    FROM subscribers
    WHERE account_type = 'PREPAID'
      AND balance < 50.00;
END$$

DELIMITER ;

TRUNCATE TABLE low_balance_notifications;

SET @t1 = NOW(6);
CALL sp_notify_low_balance_cursor();
SET @t2 = NOW(6);

TRUNCATE TABLE low_balance_notifications;

SET @t3 = NOW(6);
CALL sp_notify_low_balance_set_based();
SET @t4 = NOW(6);

SELECT 
    TIMESTAMPDIFF(MICROSECOND, @t1, @t2) AS cursor_duration_microseconds,
    TIMESTAMPDIFF(MICROSECOND, @t3, @t4) AS set_based_duration_microseconds;

SELECT * FROM low_balance_notifications;
