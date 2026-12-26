USE retail_inventory;

DROP PROCEDURE IF EXISTS sp_reserve_order;

DELIMITER //

-- TASK 1
CREATE PROCEDURE sp_reserve_order(
    IN p_customer_name VARCHAR(100),
    IN p_product_id INT,
    IN p_qty INT
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10, 2);
    DECLARE v_line_total DECIMAL(12, 2);
    DECLARE v_new_order_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT stock_qty, unit_price INTO v_stock, v_price
    FROM products
    WHERE product_id = p_product_id
    FOR UPDATE;

    IF v_stock IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order failed: Product not found.';
    END IF;

    IF v_stock < p_qty THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order failed: Insufficient stock. Rolling back transaction.';
    END IF;

    SET v_line_total = v_price * p_qty;

    UPDATE products
    SET stock_qty = stock_qty - p_qty
    WHERE product_id = p_product_id;

    INSERT INTO orders (customer_name, status, total_amount)
    VALUES (p_customer_name, 'CONFIRMED', v_line_total);

    SET v_new_order_id = LAST_INSERT_ID();

    INSERT INTO order_items (order_id, product_id, quantity, line_total)
    VALUES (v_new_order_id, p_product_id, p_qty, v_line_total);

    COMMIT;
END //

DELIMITER ;

SELECT product_id, product_name, stock_qty FROM products WHERE product_id = 104;

CALL sp_reserve_order('Meera Krishnan', 104, 2);
SELECT product_id, product_name, stock_qty FROM products WHERE product_id = 104;

CALL sp_reserve_order('Suresh Iyer', 104, 10);

SELECT product_id, product_name, stock_qty FROM products WHERE product_id = 104;
SELECT * FROM orders WHERE customer_name = 'Suresh Iyer';
