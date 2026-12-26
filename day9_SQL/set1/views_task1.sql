USE retail_fulfilment_db;

CREATE OR REPLACE VIEW vw_order_summary AS
SELECT 
    o.order_id,
    o.order_number,
    c.customer_name,
    o.order_date,
    o.status,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_total
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id;

-- 1B. View showing products at or below reorder threshold
CREATE OR REPLACE VIEW vw_low_stock AS
SELECT 
    product_id,
    product_name,
    stock_qty,
    reorder_level,
    (reorder_level - stock_qty) AS units_to_order
FROM products
WHERE stock_qty <= reorder_level;

CREATE OR REPLACE VIEW vw_pending_orders AS
SELECT 
    order_id,
    order_number,
    customer_id,
    order_date,
    status
FROM orders
WHERE status = 'PENDING'
WITH CHECK OPTION;

SELECT * FROM vw_order_summary;
SELECT * FROM vw_low_stock;

UPDATE vw_pending_orders
SET order_date = NOW()
WHERE order_id = 3;

UPDATE vw_pending_orders
SET status = 'SHIPPED'
WHERE order_id = 3;
