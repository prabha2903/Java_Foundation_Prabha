CREATE DATABASE IF NOT EXISTS retail_inventory;
USE retail_inventory;

-- 1. Categories Table
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) not null unique
) engine=InnoDB;

-- 2. Suppliers Table
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(150) not null ,
    supplier_phone VARCHAR(15) not null unique
) engine=InnoDB;

-- 3. Warehouses Table
CREATE TABLE warehouses (
    warehouse_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_name VARCHAR(100) not null unique,
    location VARCHAR(100) DEFAULT 'Chennai'
) engine=InnoDB;

-- 4. Products Table
CREATE TABLE products (
    sku VARCHAR(20) PRIMARY KEY,
    product_name VARCHAR(150) not null,
    category_id INT not null,
    supplier_id INT not null,
    reorder_level INT NOT NULL DEFAULT 10 CHECK (reorder_level >= 0),
    is_discontinued BOOLEAN DEFAULT FALSE,
    CONSTRAINT fk_category FOREIGN KEY (category_id) REFERENCES categories(category_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) engine=InnoDB;

-- 5. Inventory Table
CREATE TABLE inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(20) not null ,
    warehouse_id INT not null,
    quantity INT NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    UNIQUE KEY unique_sku_warehouse (sku, warehouse_id),
    CONSTRAINT fk_sku FOREIGN KEY (sku) REFERENCES products(sku)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) engine=InnoDB;

