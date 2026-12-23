Failing-Insert Evidence – Retail Inventory Management

1. Duplicate Key Error (UNIQUE Constraint Violation)

• Objective: Attempt to insert an already existing category name ('Electronics').
• Query:
sql
INSERT INTO categories (category_name) VALUES ('Electronics');
• MySQL Output Log:
text
21:06:48	INSERT INTO categories (category_name) VALUES ('Electronics')	Error Code: 1062. Duplicate entry 'Electronics' for key 'categories.category_name'	0.015 sec

2. Missing Parent Error (FOREIGN KEY Constraint Violation)

• Objective: Attempt to insert a product referencing a non-existent category_id (999).
• Query:
sql
INSERT INTO products (sku, product_name, category_id, supplier_id) VALUES ('SKU999', 'Test Item', 999, 1);

• MySQL Output Log:
text
21:10:37	INSERT INTO products (sku, product_name, category_id, supplier_id) VALUES ('SKU999', 'Test Item', 999, 1)	Error Code: 1452. Cannot add or update a child row: a foreign key constraint fails (`retail_inventory`.`products`, CONSTRAINT `fk_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`) ON DELETE RESTRICT ON UPDATE CASCADE)	0.015 sec

3. Negative Quantity Error (CHECK Constraint Violation)

• Objective: Attempt to insert a negative stock quantity (-5) into the inventory table.
• Query:
sql
INSERT INTO inventory (sku, warehouse_id, quantity) VALUES ('SKU101', 1, -5);
Use code with caution.
• MySQL Output Log:
text
21:14:31	INSERT INTO inventory (sku, warehouse_id, quantity) VALUES ('SKU101', 1, -5)	Error Code: 3819. Check constraint 'inventory_chk_1' is violated.	0.016 sec

4. NULL in a Mandatory Column (NOT NULL Constraint Violation)

• Objective: Attempt to insert NULL into the mandatory product_name column.
• Query:
sql
INSERT INTO products (sku, product_name, category_id, supplier_id) VALUES ('SKU888', NULL, 1, 1);
• MySQL Output Log:
text
21:17:22	INSERT INTO products (sku, product_name, category_id, supplier_id) VALUES ('SKU888', NULL, 1, 1)	Error Code: 1048. Column 'product_name' cannot be null	0.000 sec


