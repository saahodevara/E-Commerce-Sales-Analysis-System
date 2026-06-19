-- ==========================================
-- DATABASE SCHEMA: E-Commerce Sales Analysis System
-- TARGET DATABASE: MySQL 8.0
-- AUTHOR: Senior SQL Developer
-- ==========================================

CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

-- 1. CUSTOMERS TABLE
-- Stores profile and contact information for registered customers.
CREATE TABLE IF NOT EXISTS customers (
    customer_id INT AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    gender CHAR(1),
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    registration_date DATE NOT NULL,
    CONSTRAINT pk_customers PRIMARY KEY (customer_id),
    CONSTRAINT uq_customers_email UNIQUE (email),
    CONSTRAINT uq_customers_phone UNIQUE (phone),
    CONSTRAINT chk_customers_gender CHECK (gender IN ('M', 'F', 'O'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 2. CATEGORIES TABLE
-- Stores product categories (e.g., Electronics, Apparel, etc.) for catalog classification.
CREATE TABLE IF NOT EXISTS categories (
    category_id INT AUTO_INCREMENT,
    category_name VARCHAR(50) NOT NULL,
    CONSTRAINT pk_categories PRIMARY KEY (category_id),
    CONSTRAINT uq_categories_name UNIQUE (category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 3. PRODUCTS TABLE
-- Stores product details including category association, current price, and stock levels.
CREATE TABLE IF NOT EXISTS products (
    product_id INT AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category_id INT,
    price DECIMAL(10, 2) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    CONSTRAINT pk_products PRIMARY KEY (product_id),
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) 
        REFERENCES categories (category_id) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE,
    CONSTRAINT chk_products_price CHECK (price >= 0),
    CONSTRAINT chk_products_stock CHECK (stock_quantity >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 4. ORDERS TABLE
-- Stores transaction headers detailing order date, total transaction amount, and status.
CREATE TABLE IF NOT EXISTS orders (
    order_id INT AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT pk_orders PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) 
        REFERENCES customers (customer_id) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE,
    CONSTRAINT chk_orders_total CHECK (total_amount >= 0),
    CONSTRAINT chk_orders_status CHECK (order_status IN ('Pending', 'Shipped', 'Delivered', 'Cancelled', 'Returned'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 5. ORDER_ITEMS TABLE
-- Stores detailed line items for each order, securing price-at-purchase metrics.
CREATE TABLE IF NOT EXISTS order_items (
    order_item_id INT AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    CONSTRAINT pk_order_items PRIMARY KEY (order_item_id),
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) 
        REFERENCES orders (order_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id) 
        REFERENCES products (product_id) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE,
    CONSTRAINT chk_order_items_quantity CHECK (quantity > 0),
    CONSTRAINT chk_order_items_price CHECK (unit_price >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 6. PAYMENTS TABLE
-- Tracks payment status, method, date, and amount paid for each order.
CREATE TABLE IF NOT EXISTS payments (
    payment_id INT AUTO_INCREMENT,
    order_id INT NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    payment_date DATETIME DEFAULT NULL,
    amount_paid DECIMAL(10, 2) NOT NULL,
    CONSTRAINT pk_payments PRIMARY KEY (payment_id),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) 
        REFERENCES orders (order_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT chk_payments_amount CHECK (amount_paid >= 0),
    CONSTRAINT chk_payments_method CHECK (payment_method IN ('Credit Card', 'Debit Card', 'PayPal', 'UPI', 'Net Banking', 'Cash on Delivery')),
    CONSTRAINT chk_payments_status CHECK (payment_status IN ('Pending', 'Completed', 'Failed', 'Refunded'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 7. SHIPPING TABLE
-- Manages shipment information, mapping addresses, delivery date, and shipment status.
CREATE TABLE IF NOT EXISTS shipping (
    shipping_id INT AUTO_INCREMENT,
    order_id INT NOT NULL,
    shipping_address VARCHAR(255) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    delivery_date DATE DEFAULT NULL,
    delivery_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    CONSTRAINT pk_shipping PRIMARY KEY (shipping_id),
    CONSTRAINT uq_shipping_order UNIQUE (order_id),
    CONSTRAINT fk_shipping_order FOREIGN KEY (order_id) 
        REFERENCES orders (order_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT chk_shipping_status CHECK (delivery_status IN ('Pending', 'Shipped', 'Delivered', 'Failed', 'Returned'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ==========================================
-- INDEX CREATION FOR PERFORMANCE OPTIMIZATION
-- ==========================================

-- Index for customer search & analytics queries linking orders to customer geography
CREATE INDEX idx_customers_city_state ON customers (state, city);

-- Index for scanning product categories
CREATE INDEX idx_products_category_id ON products (category_id);

-- Indexes on Orders table for sorting and filtering by customer, date, and status
CREATE INDEX idx_orders_customer_id ON orders (customer_id);
CREATE INDEX idx_orders_date ON orders (order_date);
CREATE INDEX idx_orders_status ON orders (order_status);

-- Indexes on Order Items table for scanning product sales
CREATE INDEX idx_order_items_product_id ON order_items (product_id);
CREATE INDEX idx_order_items_order_id ON order_items (order_id);

-- Index on Payments to find orders by payment status
CREATE INDEX idx_payments_status ON payments (payment_status);

-- Index on Shipping to monitor delays and tracking status
CREATE INDEX idx_shipping_status ON shipping (delivery_status);
