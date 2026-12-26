USE retail_inventory;

-- TASK 2
SELECT 
    p1.product_id,
    p1.product_name,
    p1.category,
    p1.stock_qty,
    (
        SELECT ROUND(AVG(p2.stock_qty), 2)
        FROM products p2
        WHERE p2.category = p1.category
    ) AS category_avg_stock
FROM products p1
WHERE p1.stock_qty < (
    SELECT AVG(p2.stock_qty)
    FROM products p2
    WHERE p2.category = p1.category
)
ORDER BY p1.category, p1.stock_qty ASC;

-- TASK 3
WITH CategoryProductSales AS (
    SELECT 
        p.category,
        p.product_id,
        p.product_name,
        COALESCE(SUM(oi.line_total), 0.00) AS total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY p.category 
            ORDER BY COALESCE(SUM(oi.line_total), 0.00) DESC, p.product_id ASC
        ) AS sales_rank
    FROM products p
    LEFT JOIN order_items oi ON p.product_id = oi.product_id
    LEFT JOIN orders o ON oi.order_id = o.order_id AND o.status = 'CONFIRMED'
    GROUP BY p.category, p.product_id, p.product_name
)
SELECT 
    category,
    sales_rank,
    product_id,
    product_name,
    total_sales
FROM CategoryProductSales
WHERE sales_rank <= 3
ORDER BY category, sales_rank;

-- TASK 4 
WITH MonthlyProductSales AS (
    SELECT 
        p.product_id,
        p.product_name,
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        SUM(oi.line_total) AS monthly_sales
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.status = 'CONFIRMED'
    GROUP BY p.product_id, p.product_name, DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT 
    product_id,
    product_name,
    sales_month,
    monthly_sales,
    LAG(monthly_sales) OVER (PARTITION BY product_id ORDER BY sales_month) AS prev_month_sales,
    monthly_sales - LAG(monthly_sales) OVER (PARTITION BY product_id ORDER BY sales_month) AS mom_change,
    LEAD(monthly_sales) OVER (PARTITION BY product_id ORDER BY sales_month) AS next_month_sales,
    LEAD(monthly_sales) OVER (PARTITION BY product_id ORDER BY sales_month) - monthly_sales AS next_month_diff
FROM MonthlyProductSales
ORDER BY product_id, sales_month;
