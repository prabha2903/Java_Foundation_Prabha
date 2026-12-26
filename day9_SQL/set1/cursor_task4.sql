USE retail_fulfilment_db;

DELIMITER //
DROP PROCEDURE IF EXISTS sp_flag_overdue_orders_cursor //
CREATE PROCEDURE sp_flag_overdue_orders_cursor()
BEGIN
    DECLARE v_done INT DEFAULT FALSE;
    DECLARE v_order_id INT;
    DECLARE v_order_number VARCHAR(30);

    DECLARE cur_overdue CURSOR FOR
        SELECT o.order_id, o.order_number
        FROM orders o
        LEFT JOIN order_followups f ON o.order_id = f.order_id
        WHERE o.status = 'PENDING'
          AND o.order_date < NOW() - INTERVAL 3 DAY
          AND f.followup_id IS NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    OPEN cur_overdue;

    read_loop: LOOP
        FETCH cur_overdue INTO v_order_id, v_order_number;

        IF v_done THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO order_followups (order_id, note)
        VALUES (
            v_order_id,
            CONCAT('Follow-up required: Order ', v_order_number, ' pending for over 3 days.')
        );
    END LOOP;

    CLOSE cur_overdue;
END //

DELIMITER ;

CALL sp_flag_overdue_orders_cursor();
SELECT * FROM order_followups;

TRUNCATE TABLE order_followups;

INSERT INTO order_followups (order_id, note)
SELECT 
    o.order_id,
    CONCAT('Follow-up required: Order ', o.order_number, ' pending for over 3 days.')
FROM orders o
LEFT JOIN order_followups f ON o.order_id = f.order_id
WHERE o.status = 'PENDING'
  AND o.order_date < NOW() - INTERVAL 3 DAY
  AND f.followup_id IS NULL;

SELECT * FROM order_followups;
