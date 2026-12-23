USE retail_inventory;

-- Task 3 
INSERT INTO categories (category_name) VALUES 
('Electronics'), ('Groceries'), ('Clothing'), ('Furniture'), ('Stationery'),
('Toys'), ('Footwear'), ('Kitchen'), ('Sports'), ('Beauty');

INSERT INTO suppliers (supplier_name, supplier_phone) VALUES 
('Alpha Traders', '9840111111'),
('Metro Distributors', '9840222222'),
('Apex Supplies', '9840333333'),
('Global Exports', '9840444444'),
('Prime Wholesale', '9840555555'),
('Star Enterprises', '9840666666'),
('Royal Agencies', '9840777777'),
('Vanguard Goods', '9840888888'),
('Zenith Corp', '9840999999'),
('Omega Logistics', '9840101010');

INSERT INTO warehouses (warehouse_name, location) VALUES 
('WH-North', 'Chennai'),
('WH-South', 'Madurai'),
('WH-West', 'Coimbatore'),
('WH-Central', 'Trichy'),
('WH-East', 'Salem'),
('WH-Metro1', 'Bengaluru'),
('WH-Metro2', 'Hyderabad'),
('WH-Port', 'Kochi'),
('WH-Hub1', 'Pune'),
('WH-Hub2', 'Mumbai');

INSERT INTO products (sku, product_name, category_id, supplier_id, reorder_level, is_discontinued) VALUES 
('SKU101', 'Wireless Mouse', 1, 1, 15, FALSE),
('SKU102', 'Basmati Rice 5kg', 2, 2, 20, FALSE),
('SKU103', 'Cotton T-Shirt', 3, 3, 25, FALSE),
('SKU104', 'Office Chair', 4, 4, 5, FALSE),
('SKU105', 'A4 Paper Rim', 5, 5, 30, FALSE),
('SKU106', 'Remote Car', 6, 6, 10, FALSE),
('SKU107', 'Running Shoes', 7, 7, 12, FALSE),
('SKU108', 'Non-Stick Pan', 8, 8, 10, FALSE),
('SKU109', 'Old Cricket Bat', 9, 9, 8, TRUE),
('SKU110', 'Expired Face Wash', 10, 10, 15, TRUE);

INSERT INTO inventory (sku, warehouse_id, quantity) VALUES 
('SKU101', 1, 50),
('SKU102', 2, 100),
('SKU103', 3, 75),
('SKU104', 4, 12),
('SKU105', 5, 200),
('SKU106', 6, 30),
('SKU107', 7, 45),
('SKU108', 8, 25),
('SKU109', 9, 10),
('SKU110', 10, 5);

-- Task 4

SELECT * FROM suppliers WHERE supplier_id = 1;

UPDATE suppliers 
SET supplier_phone = '9999988888' 
WHERE supplier_id = 1;

SELECT * FROM suppliers WHERE supplier_id = 1;

SELECT * FROM products WHERE is_discontinued = TRUE;

SET SQL_SAFE_UPDATES = 0;
DELETE FROM inventory 
WHERE sku IN (SELECT sku FROM products WHERE is_discontinued = TRUE);

DELETE FROM products 
WHERE is_discontinued = TRUE;

SET SQL_SAFE_UPDATES = 1;

SHOW DATABASES;
SHOW TABLES FROM information_schema;
SHOW TABLES FROM mysql;
SHOW TABLES FROM performance_schema;
SHOW TABLES FROM sys;

INSERT INTO products (sku, product_name, category_id, supplier_id) VALUES ('SKU999', 'Test Item', 999, 1);

INSERT INTO inventory (sku, warehouse_id, quantity) VALUES ('SKU101', 1, -5);
INSERT INTO products (sku, product_name, category_id, supplier_id) VALUES ('SKU888', NULL, 1, 1);


ANALYZE TABLE categories, suppliers, warehouses, products, inventory;

SELECT TABLE_NAME AS 'Table Name', 
ENGINE AS 'Storage Engine', TABLE_ROWS AS 'Row Count'
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'retail_inventory'
ORDER BY TABLE_NAME;

INSERT INTO categories (category_name) VALUES ('Electronics');
