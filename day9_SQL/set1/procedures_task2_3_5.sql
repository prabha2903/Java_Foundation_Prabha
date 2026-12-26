USE retail_fulfilment_db;

DELIMITER //

-- Task 2 & Task 5
DROP PROCEDURE IF EXISTS sp_place_order //
CREATE PROCEDURE sp_place_order (
    IN p_customer_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    OUT p_order_number VARCHAR(30)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10, 2);
    DECLARE v_order_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Task 5 
    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order quantity must be greater than zero.';
    END IF;

    START TRANSACTION;
    SELECT stock_qty, selling_price
    INTO v_stock, v_price
    FROM products
    WHERE product_id = p_product_id
    FOR UPDATE;

    IF v_stock IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Requested product does not exist.';
    END IF;

    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient stock available to fulfil this order.';
    END IF;

    SET p_order_number = CONCAT('ORD-', DATE_FORMAT(NOW(), '%Y%m%d'), '-', FLOOR(1000 + RAND() * 9000));

    INSERT INTO orders (order_number, customer_id, status)
    VALUES (p_order_number, p_customer_id, 'PENDING');

    SET v_order_id = LAST_INSERT_ID();
    INSERT INTO order_items (order_id, product_id, quantity, unit_price)
    VALUES (v_order_id, p_product_id, p_quantity, v_price);

    UPDATE products
    SET stock_qty = stock_qty - p_quantity
    WHERE product_id = p_product_id;

    COMMIT;
END //

-- Task 3
DROP FUNCTION IF EXISTS fn_order_total_with_tax //
CREATE FUNCTION fn_order_total_with_tax (
    p_order_id INT,
    p_tax_rate DECIMAL(5, 2)
)
RETURNS DECIMAL(12, 2)
READS SQL DATA
BEGIN
    DECLARE v_subtotal DECIMAL(12, 2);

    SELECT COALESCE(SUM(quantity * unit_price), 0.00)
    INTO v_subtotal
    FROM order_items
    WHERE order_id = p_order_id;

    RETURN ROUND(v_subtotal * (1 + (p_tax_rate / 100)), 2);
END //

DELIMITER ;

CALL sp_place_order(1, 1, 3, @new_order_no);
SELECT @new_order_no AS generated_order_number;

SELECT 
    order_id,
    order_number,
    status,
    fn_order_total_with_tax(order_id, 18.00) AS total_with_18pct_tax
FROM orders;

--  Task 5
CALL sp_place_order(1, 3, 500, @failed_order_no);
