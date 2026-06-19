-- ==========================================
-- SQL QUERY SCRIPTS: E-Commerce Sales Analysis System
-- TARGET DATABASE: MySQL 8.0
-- AUTHOR: Senior SQL Developer
-- ==========================================

USE ecommerce_db;

-- ==========================================
-- PART 5 – GENERAL QUERY COVERAGE
-- ==========================================

-- ------------------------------------------
-- A. BEGINNER QUERIES
-- ------------------------------------------

-- 1. SELECT and WHERE: Get all female customers in California (CA)
SELECT customer_id, first_name, last_name, email, city, state
FROM customers
WHERE gender = 'F' AND state = 'CA';

-- 2. ORDER BY and LIMIT: Retrieve the 5 most expensive products
SELECT product_id, product_name, price, stock_quantity
FROM products
ORDER BY price DESC
LIMIT 5;

-- 3. DISTINCT: Get unique shipping states in the system
SELECT DISTINCT state
FROM shipping
ORDER BY state;

-- 4. LIKE: Find customers with email addresses ending in '@email.com'
SELECT customer_id, first_name, last_name, email
FROM customers
WHERE email LIKE '%@email.com';

-- 5. BETWEEN: Find orders placed between June 1, 2025 and December 31, 2025
SELECT order_id, customer_id, order_date, total_amount
FROM orders
WHERE order_date BETWEEN '2025-06-01 00:00:00' AND '2025-12-31 23:59:59'
ORDER BY order_date;

-- 6. IN: List products in Electronics (ID 1), Clothing (ID 2), or Home (ID 3)
SELECT product_id, product_name, category_id, price
FROM products
WHERE category_id IN (1, 2, 3)
ORDER BY category_id, price DESC;

-- 7. Aggregate Functions: Find count of customers, average price, and total stock
SELECT 
    COUNT(*) AS total_customers,
    ROUND(AVG(price), 2) AS average_product_price,
    SUM(stock_quantity) AS total_inventory_items
FROM products;


-- ------------------------------------------
-- B. INTERMEDIATE QUERIES
-- ------------------------------------------

-- 1. INNER JOIN: Combine Orders, Customers, and Shipping to list active customer delivery locations
SELECT 
    o.order_id, 
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    o.order_date,
    s.city AS shipping_city,
    s.state AS shipping_state,
    s.delivery_status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN shipping s ON o.order_id = s.order_id
WHERE o.order_status = 'Delivered';

-- 2. LEFT JOIN: Find all categories and count of products in each (including categories with 0 products)
SELECT 
    c.category_id, 
    c.category_name, 
    COUNT(p.product_id) AS product_count
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
ORDER BY product_count DESC;

-- 3. RIGHT JOIN: Check for shipping addresses mapped to orders, displaying all order headers
SELECT 
    o.order_id, 
    o.order_date, 
    o.order_status, 
    s.shipping_id, 
    s.shipping_address
FROM shipping s
RIGHT JOIN orders o ON s.order_id = o.order_id;

-- 4. GROUP BY & HAVING: List categories with an average product price greater than $100
SELECT 
    c.category_name, 
    ROUND(AVG(p.price), 2) AS avg_price,
    COUNT(p.product_id) AS product_count
FROM categories c
INNER JOIN products p ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
HAVING AVG(p.price) > 100
ORDER BY avg_price DESC;

-- 5. Subquery (Independent): Retrieve products that have a price higher than the overall average price
SELECT product_id, product_name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

-- 6. Correlated Subquery: Find products with prices higher than the average price of their specific category
SELECT p1.product_id, p1.product_name, p1.category_id, p1.price
FROM products p1
WHERE p1.price > (
    SELECT AVG(p2.price) 
    FROM products p2 
    WHERE p2.category_id = p1.category_id
)
ORDER BY p1.category_id, p1.price DESC;


-- ------------------------------------------
-- C. ADVANCED QUERIES
-- ------------------------------------------

-- 1. Window Functions (ROW_NUMBER, RANK, DENSE_RANK): Rank products by price within each category
SELECT 
    p.product_name,
    c.category_name,
    p.price,
    ROW_NUMBER() OVER (PARTITION BY p.category_id ORDER BY p.price DESC) AS price_row_num,
    RANK() OVER (PARTITION BY p.category_id ORDER BY p.price DESC) AS price_rank,
    DENSE_RANK() OVER (PARTITION BY p.category_id ORDER BY p.price DESC) AS price_dense_rank
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id;

-- 2. Window Functions (LEAD & LAG): Display order details along with the previous and next order values for John Doe (ID 1)
SELECT 
    order_id,
    order_date,
    total_amount,
    LAG(total_amount, 1) OVER (ORDER BY order_date) AS previous_order_amount,
    LEAD(total_amount, 1) OVER (ORDER BY order_date) AS next_order_amount
FROM orders
WHERE customer_id = 1;

-- 3. CASE Statement: Classify products based on current stock levels
SELECT 
    product_name, 
    stock_quantity,
    CASE 
        WHEN stock_quantity = 0 THEN 'Out of Stock'
        WHEN stock_quantity < 15 THEN 'Critical Stock'
        WHEN stock_quantity < 50 THEN 'Low Stock'
        ELSE 'In Stock'
    END AS inventory_status
FROM products
ORDER BY stock_quantity;


-- ==========================================
-- PART 6 – BUSINESS ANALYSIS QUERIES
-- ==========================================

-- Q1: Top 10 customers by spending (Excluding cancelled orders)
SELECT 
    c.customer_id, 
    c.first_name, 
    c.last_name, 
    c.email, 
    ROUND(SUM(o.total_amount), 2) AS total_spending
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status != 'Cancelled'
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
ORDER BY total_spending DESC
LIMIT 10;

-- Q2: Top 10 selling products (Based on quantity sold)
SELECT 
    p.product_id, 
    p.product_name, 
    c.category_name,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
GROUP BY p.product_id, p.product_name, c.category_name
ORDER BY total_quantity_sold DESC, total_revenue DESC
LIMIT 10;

-- Q3: Monthly sales trend (Excluding cancelled/returned orders)
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    COUNT(order_id) AS total_orders,
    ROUND(SUM(total_amount), 2) AS monthly_revenue
FROM orders
WHERE order_status NOT IN ('Cancelled', 'Returned')
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;

-- Q4: Category-wise revenue (Delivered or Shipped orders)
SELECT 
    c.category_id, 
    c.category_name, 
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS category_revenue,
    SUM(oi.quantity) AS items_sold
FROM categories c
INNER JOIN products p ON c.category_id = p.category_id
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status IN ('Delivered', 'Shipped')
GROUP BY c.category_id, c.category_name
ORDER BY category_revenue DESC;

-- Q5: State-wise revenue (Based on customer address)
SELECT 
    c.state, 
    COUNT(DISTINCT c.customer_id) AS active_customers,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(o.total_amount), 2) AS state_revenue
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status NOT IN ('Cancelled', 'Returned')
GROUP BY c.state
ORDER BY state_revenue DESC;

-- Q6: Average order value (AOV) (Completed orders only)
SELECT 
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM orders
WHERE order_status IN ('Delivered', 'Shipped');

-- Q7: Customer purchase frequency (Orders per customer)
SELECT 
    c.customer_id, 
    c.first_name, 
    c.last_name, 
    COUNT(o.order_id) AS purchase_count,
    ROUND(SUM(o.total_amount), 2) AS overall_spending
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY purchase_count DESC, overall_spending DESC;

-- Q8: Most used payment method (Based on payment transactions)
SELECT 
    payment_method, 
    COUNT(payment_id) AS transaction_count,
    ROUND(SUM(amount_paid), 2) AS total_processed
FROM payments
WHERE payment_status = 'Completed'
GROUP BY payment_method
ORDER BY transaction_count DESC;

-- Q9: Running revenue total (Cumulative sales over time)
SELECT 
    order_id, 
    order_date, 
    total_amount,
    ROUND(SUM(total_amount) OVER (ORDER BY order_date, order_id), 2) AS cumulative_revenue
FROM orders
WHERE order_status NOT IN ('Cancelled', 'Returned')
ORDER BY order_date;

-- Q10: Second highest selling category by revenue
WITH RankedCategories AS (
    SELECT 
        c.category_name,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS category_revenue,
        DENSE_RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS rank_index
    FROM categories c
    INNER JOIN products p ON c.category_id = p.category_id
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    INNER JOIN orders o ON oi.order_id = o.order_id
    WHERE o.order_status NOT IN ('Cancelled', 'Returned')
    GROUP BY c.category_id, c.category_name
)
SELECT category_name, category_revenue
FROM RankedCategories
WHERE rank_index = 2;

-- Q11: Customers with no orders (Prospects / Sign-ups who haven't converted)
SELECT 
    c.customer_id, 
    c.first_name, 
    c.last_name, 
    c.email, 
    c.registration_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Q12: Products never purchased (Dead stock analysis)
SELECT 
    p.product_id, 
    p.product_name, 
    c.category_name, 
    p.price, 
    p.stock_quantity
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.order_item_id IS NULL;

-- Q13: Revenue growth percentage Month-over-Month (MoM)
WITH MonthlyRev AS (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS order_month,
        SUM(total_amount) AS monthly_revenue
    FROM orders
    WHERE order_status NOT IN ('Cancelled', 'Returned')
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
),
GrowthCalc AS (
    SELECT 
        order_month,
        monthly_revenue,
        LAG(monthly_revenue, 1) OVER (ORDER BY order_month) AS previous_month_revenue
    FROM MonthlyRev
)
SELECT 
    order_month,
    ROUND(monthly_revenue, 2) AS current_month_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(((monthly_revenue - previous_month_revenue) / previous_month_revenue) * 100, 2) AS mom_growth_pct
FROM GrowthCalc;

-- Q14: Highest order amount in each month
WITH RankedOrders AS (
    SELECT 
        order_id,
        customer_id,
        order_date,
        total_amount,
        DATE_FORMAT(order_date, '%Y-%m') AS order_month,
        ROW_NUMBER() OVER (PARTITION BY DATE_FORMAT(order_date, '%Y-%m') ORDER BY total_amount DESC) AS rank_index
    FROM orders
    WHERE order_status NOT IN ('Cancelled', 'Returned')
)
SELECT 
    r.order_month,
    r.order_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    r.total_amount AS highest_amount,
    r.order_date
FROM RankedOrders r
INNER JOIN customers c ON r.customer_id = c.customer_id
WHERE r.rank_index = 1
ORDER BY r.order_month;

-- Q15: Top customer in each state by spending
WITH StateSpending AS (
    SELECT 
        c.state,
        c.customer_id,
        c.first_name,
        c.last_name,
        ROUND(SUM(o.total_amount), 2) AS total_spent,
        ROW_NUMBER() OVER (PARTITION BY c.state ORDER BY SUM(o.total_amount) DESC) AS rank_index
    FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status NOT IN ('Cancelled', 'Returned')
    GROUP BY c.state, c.customer_id, c.first_name, c.last_name
)
SELECT state, customer_id, first_name, last_name, total_spent
FROM StateSpending
WHERE rank_index = 1
ORDER BY total_spent DESC;


-- ==========================================
-- PART 7 – ADVANCED ANALYTICS REPORTS
-- ==========================================

-- 1. RFM Analysis (Recency, Frequency, Monetary)
-- snapshot date defined as '2026-06-20' matching current metadata context
WITH CustomerRFM AS (
    SELECT 
        customer_id,
        DATEDIFF('2026-06-20', MAX(order_date)) AS recency,
        COUNT(order_id) AS frequency,
        SUM(total_amount) AS monetary
    FROM orders
    WHERE order_status NOT IN ('Cancelled', 'Returned')
    GROUP BY customer_id
),
RFMScores AS (
    SELECT 
        customer_id,
        recency,
        frequency,
        monetary,
        -- Recency: Smaller recency is better, so rank in ascending order
        6 - NTILE(5) OVER (ORDER BY recency ASC) AS R,
        -- Frequency: Higher count is better
        NTILE(5) OVER (ORDER BY frequency ASC) AS F,
        -- Monetary: Higher spent is better
        NTILE(5) OVER (ORDER BY monetary ASC) AS M
    FROM CustomerRFM
)
SELECT 
    r.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    r.recency,
    r.frequency,
    r.monetary,
    r.R, r.F, r.M,
    CONCAT(r.R, r.F, r.M) AS rfm_cell,
    CASE 
        WHEN CONCAT(r.R, r.F) IN ('55', '54', '45') THEN 'Champions'
        WHEN CONCAT(r.R, r.F) IN ('44', '35', '34') THEN 'Loyal Customers'
        WHEN CONCAT(r.R, r.F) IN ('53', '52', '43', '42') THEN 'Recent Customers'
        WHEN CONCAT(r.R, r.F) IN ('33', '32', '23', '22') THEN 'Need Attention'
        WHEN CONCAT(r.R, r.F) IN ('11', '12', '21') THEN 'Lost / At Risk'
        ELSE 'About to Sleep'
    END AS customer_rfm_segment
FROM RFMScores r
INNER JOIN customers c ON r.customer_id = c.customer_id
ORDER BY r.monetary DESC;

-- 2. New vs Repeat Customer Orders Analysis
WITH CustomerOrderRank AS (
    SELECT 
        customer_id,
        order_id,
        order_date,
        total_amount,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS order_seq
    FROM orders
    WHERE order_status NOT IN ('Cancelled', 'Returned')
)
SELECT 
    CASE WHEN order_seq = 1 THEN 'New Customer Order' ELSE 'Repeat Customer Order' END AS order_type,
    COUNT(order_id) AS count_orders,
    ROUND(SUM(total_amount), 2) AS gross_revenue,
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM CustomerOrderRank
GROUP BY CASE WHEN order_seq = 1 THEN 'New Customer Order' ELSE 'Repeat Customer Order' END;

-- 3. Core Revenue Metrics Dashboard
SELECT 
    COUNT(DISTINCT order_id) AS total_completed_orders,
    ROUND(SUM(total_amount), 2) AS gross_sales_revenue,
    ROUND(AVG(total_amount), 2) AS average_basket_value,
    (SELECT COUNT(DISTINCT customer_id) FROM orders WHERE order_status != 'Cancelled') AS purchasing_customers,
    (SELECT COUNT(*) FROM products) AS total_catalog_sku,
    (SELECT SUM(stock_quantity) FROM products) AS inventory_remaining_qty
FROM orders
WHERE order_status NOT IN ('Cancelled', 'Returned');

-- 4. Product Sales Performance Metrics (Sales velocity & contributions)
SELECT 
    p.product_id,
    p.product_name,
    p.price AS current_catalog_price,
    COALESCE(SUM(oi.quantity), 0) AS total_qty_sold,
    COALESCE(ROUND(SUM(oi.quantity * oi.unit_price), 2), 0.00) AS revenue_generated,
    p.stock_quantity AS current_inventory,
    CASE 
        WHEN p.stock_quantity = 0 THEN 'OUT OF STOCK'
        WHEN COALESCE(SUM(oi.quantity), 0) > p.stock_quantity THEN 'FAST MOVING (Restock Needed)'
        ELSE 'HEALTHY'
    END AS velocity_status
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id AND o.order_status = 'Delivered'
GROUP BY p.product_id, p.product_name, p.price, p.stock_quantity
ORDER BY revenue_generated DESC;

-- 5. Inventory and Reorder Forecast
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    p.stock_quantity AS current_stock,
    p.price,
    CASE 
        WHEN p.stock_quantity <= 5 THEN 'REORDER CRITICAL'
        WHEN p.stock_quantity <= 15 THEN 'REORDER WARNING'
        ELSE 'OK'
    END AS reorder_indicator,
    ROUND(p.stock_quantity * p.price, 2) AS asset_valuation
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
ORDER BY current_stock ASC;


-- ==========================================
-- PART 5 (Cont.) – DATABASE OBJECTS
-- ==========================================

-- 1. VIEWS

-- View: vw_customer_order_summary
-- Summarizes customer spend profiles, order frequency, and average purchase size.
CREATE OR REPLACE VIEW vw_customer_order_summary AS
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.city,
    c.state,
    COUNT(o.order_id) AS total_orders_placed,
    COALESCE(ROUND(SUM(o.total_amount), 2), 0.00) AS total_spending,
    COALESCE(ROUND(AVG(o.total_amount), 2), 0.00) AS average_order_value,
    MAX(o.order_date) AS last_order_timestamp
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.order_status != 'Cancelled'
GROUP BY c.customer_id, c.first_name, c.last_name, c.email, c.city, c.state;

-- View: vw_product_sales_performance
-- Combines products, categories, and sales to track demand.
CREATE OR REPLACE VIEW vw_product_sales_performance AS
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    p.price AS current_price,
    COALESCE(SUM(oi.quantity), 0) AS total_units_sold,
    COALESCE(ROUND(SUM(oi.quantity * oi.unit_price), 2), 0.00) AS total_sales_revenue,
    p.stock_quantity AS remaining_stock
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id AND o.order_status NOT IN ('Cancelled', 'Returned')
GROUP BY p.product_id, p.product_name, c.category_name, p.price, p.stock_quantity;


-- 2. STORED PROCEDURES

DELIMITER $$

-- Procedure to fetch the full transaction detail for a given customer
CREATE PROCEDURE sp_get_customer_order_history(IN p_customer_id INT)
BEGIN
    SELECT 
        o.order_id,
        o.order_date,
        o.order_status,
        o.total_amount,
        p.payment_method,
        p.payment_status,
        s.delivery_status,
        s.delivery_date
    FROM orders o
    LEFT JOIN payments p ON o.order_id = p.order_id
    LEFT JOIN shipping s ON o.order_id = s.order_id
    WHERE o.customer_id = p_customer_id
    ORDER BY o.order_date DESC;
END$$

-- Procedure to safely update inventory quantities
CREATE PROCEDURE sp_update_stock_on_order(
    IN p_product_id INT, 
    IN p_quantity INT
)
BEGIN
    DECLARE v_current_stock INT;
    
    SELECT stock_quantity INTO v_current_stock 
    FROM products 
    WHERE product_id = p_product_id;
    
    IF v_current_stock >= p_quantity THEN
        UPDATE products 
        SET stock_quantity = stock_quantity - p_quantity
        WHERE product_id = p_product_id;
    ELSE
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Insufficient inventory stock to complete request.';
    END IF;
END$$

DELIMITER ;


-- 3. FUNCTIONS

DELIMITER $$

-- Scalar function to calculate customer tier discount at checkout
CREATE FUNCTION fn_calculate_discount(
    p_total_amount DECIMAL(10,2),
    p_customer_id INT
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total_spending DECIMAL(10,2);
    DECLARE v_discount DECIMAL(10,2) DEFAULT 0.00;
    
    -- Sum historical spending for the customer
    SELECT COALESCE(SUM(total_amount), 0.00) INTO v_total_spending
    FROM orders
    WHERE customer_id = p_customer_id AND order_status = 'Delivered';
    
    -- Determine discount rate
    IF v_total_spending >= 1000.00 THEN
        SET v_discount = p_total_amount * 0.15; -- 15% discount for Gold tier
    ELSEIF v_total_spending >= 400.00 THEN
        SET v_discount = p_total_amount * 0.08; -- 8% discount for Silver tier
    ELSEIF v_total_spending > 0 THEN
        SET v_discount = p_total_amount * 0.03; -- 3% discount for Bronze tier
    END IF;
    
    RETURN ROUND(v_discount, 2);
END$$

DELIMITER ;


-- 4. TRIGGERS

DELIMITER $$

-- Trigger: Automatically updates stock level and throws error if stock falls below zero
CREATE TRIGGER tr_after_insert_order_item
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    DECLARE v_current_stock INT;
    
    -- Verify inventory
    SELECT stock_quantity INTO v_current_stock 
    FROM products 
    WHERE product_id = NEW.product_id;
    
    IF v_current_stock < NEW.quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Trigger Exception: Stock constraint violated. Insufficient inventory.';
    ELSE
        UPDATE products 
        SET stock_quantity = stock_quantity - NEW.quantity
        WHERE product_id = NEW.product_id;
    END IF;
END$$

DELIMITER ;


-- 5. ACID TRANSACTION EXECUTION
-- Simulates checkout pipeline for placing a new order securely using transaction logic.

DELIMITER $$

-- Place order transaction script (safely rolls back if item stock is insufficient)
CREATE PROCEDURE sp_transactional_checkout(
    IN p_customer_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_shipping_address VARCHAR(255),
    IN p_city VARCHAR(50),
    IN p_state VARCHAR(50),
    IN p_payment_method VARCHAR(30)
)
BEGIN
    DECLARE v_product_price DECIMAL(10,2);
    DECLARE v_total_amount DECIMAL(10,2);
    DECLARE v_new_order_id INT;
    
    -- Exit handler to rollback on SQL warning/error
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    
    -- 1. Fetch unit price
    SELECT price INTO v_product_price 
    FROM products 
    WHERE product_id = p_product_id;
    
    -- Calculate totals
    SET v_total_amount = v_product_price * p_quantity;
    
    -- 2. Insert order header
    INSERT INTO orders (customer_id, order_date, order_status, total_amount)
    VALUES (p_customer_id, NOW(), 'Pending', v_total_amount);
    
    SET v_new_order_id = LAST_INSERT_ID();
    
    -- 3. Insert order item (This triggers tr_after_insert_order_item to update inventory and check stock)
    INSERT INTO order_items (order_id, product_id, quantity, unit_price)
    VALUES (v_new_order_id, p_product_id, p_quantity, v_product_price);
    
    -- 4. Record payment (Assumed completed for COD or card integration)
    INSERT INTO payments (order_id, payment_method, payment_status, payment_date, amount_paid)
    VALUES (v_new_order_id, p_payment_method, 'Completed', NOW(), v_total_amount);
    
    -- 5. Schedule shipping
    INSERT INTO shipping (order_id, shipping_address, city, state, delivery_date, delivery_status)
    VALUES (v_new_order_id, p_shipping_address, p_city, p_state, NULL, 'Pending');
    
    COMMIT;
END$$

DELIMITER ;
