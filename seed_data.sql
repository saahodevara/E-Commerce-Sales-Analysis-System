-- ==========================================
-- SAMPLE DATA SEEDING: E-Commerce Sales Analysis System
-- TARGET DATABASE: MySQL 8.0
-- AUTHOR: Senior SQL Developer
-- ==========================================

USE ecommerce_db;

-- Disable constraints temporarily to ensure clean, error-free inserts
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE shipping;
TRUNCATE TABLE payments;
TRUNCATE TABLE order_items;
TRUNCATE TABLE orders;
TRUNCATE TABLE products;
TRUNCATE TABLE categories;
TRUNCATE TABLE customers;
SET FOREIGN_KEY_CHECKS = 1;

-- ==========================================
-- 1. INSERTING 30 CUSTOMERS
-- ==========================================
INSERT INTO customers (customer_id, first_name, last_name, email, phone, gender, city, state, registration_date) VALUES
(1, 'John', 'Doe', 'john.doe@email.com', '123-456-7890', 'M', 'New York', 'NY', '2024-01-10'),
(2, 'Jane', 'Smith', 'jane.smith@email.com', '234-567-8901', 'F', 'Los Angeles', 'CA', '2024-02-15'),
(3, 'Bob', 'Johnson', 'bob.johnson@email.com', '345-678-9012', 'M', 'Chicago', 'IL', '2024-03-20'),
(4, 'Alice', 'Brown', 'alice.brown@email.com', '456-789-0123', 'F', 'Houston', 'TX', '2024-04-12'),
(5, 'Charlie', 'Green', 'charlie.green@email.com', NULL, 'O', 'Phoenix', 'AZ', '2024-05-18'), -- Null phone
(6, 'David', 'White', 'david.white@email.com', '567-890-1234', 'M', 'Philadelphia', 'PA', '2024-06-22'),
(7, 'Eva', 'Black', 'eva.black@email.com', '678-901-2345', 'F', 'San Antonio', 'TX', '2024-07-05'),
(8, 'Frank', 'Harris', 'frank.harris@email.com', '789-012-3456', 'M', 'San Diego', 'CA', '2024-08-11'),
(9, 'Grace', 'Martin', 'grace.martin@email.com', '890-012-4567', NULL, 'Dallas', 'TX', '2024-09-30'), -- Null gender
(10, 'Henry', 'Clark', 'henry.clark@email.com', '901-234-5678', 'M', 'San Jose', 'CA', '2024-10-04'),
(11, 'Ivy', 'Lewis', 'ivy.lewis@email.com', '012-345-6789', 'F', 'Austin', 'TX', '2024-11-12'),
(12, 'Jack', 'Walker', 'jack.walker@email.com', '321-654-0987', 'M', 'Jacksonville', 'FL', '2024-12-01'),
(13, 'Karen', 'Hall', 'karen.hall@email.com', '432-765-1098', 'F', 'Fort Worth', 'TX', '2025-01-15'),
(14, 'Leo', 'Allen', 'leo.allen@email.com', '543-876-2109', 'M', 'Columbus', 'OH', '2025-02-20'),
(15, 'Mia', 'Young', 'mia.young@email.com', '654-987-3210', 'F', 'Charlotte', 'NC', '2025-03-10'),
(16, 'Nathan', 'King', 'nathan.king@email.com', '765-098-4321', 'M', 'San Francisco', 'CA', '2025-04-05'),
(17, 'Olivia', 'Wright', 'olivia.wright@email.com', '876-109-5432', 'F', 'Indianapolis', 'IN', '2025-04-18'),
(18, 'Paul', 'Scott', 'paul.scott@email.com', '987-210-6543', 'M', 'Seattle', 'WA', '2025-05-22'),
(19, 'Quincy', 'Adams', 'quincy.adams@email.com', NULL, 'M', 'Denver', 'CO', '2025-06-14'), -- Null phone
(20, 'Rachel', 'Baker', 'rachel.baker@email.com', '109-321-7654', 'F', 'Boston', 'MA', '2025-07-01'),
(21, 'Sam', 'Carter', 'sam.carter@email.com', '210-432-8765', 'O', 'El Paso', 'TX', '2025-08-09'),
(22, 'Tina', 'Davis', 'tina.davis@email.com', '321-543-9876', 'F', 'Detroit', 'MI', '2025-09-12'),
(23, 'Victor', 'Evans', 'victor.evans@email.com', '432-654-0987', 'M', 'Nashville', 'TN', '2025-10-05'),
(24, 'Wendy', 'Fisher', 'wend.fisher@email.com', '543-765-1098', 'F', 'Memphis', 'TN', '2025-11-20'),
(25, 'Xavier', 'Garcia', 'xavier.garcia@email.com', '654-876-2109', 'M', 'Portland', 'OR', '2025-12-01'),
(26, 'Yvonne', 'Hill', 'yvonne.hill@email.com', '765-987-3210', 'F', 'Oklahoma City', 'OK', '2025-12-15'),
(27, 'Zachary', 'Jackson', 'zach.jack@email.com', '876-098-4321', 'M', 'Las Vegas', 'NV', '2026-01-10'),
(28, 'Amelia', 'Miller', 'amelia.m@email.com', '987-109-5432', 'F', 'Baltimore', 'MD', '2026-02-14'),
(29, 'Benjamin', 'Nelson', 'ben.nelson@email.com', '098-210-6543', 'M', 'Milwaukee', 'WI', '2026-03-01'), -- Edge case: Customer with no orders
(30, 'Chloe', 'Perez', 'chloe.perez@email.com', '109-321-0987', 'F', 'Albuquerque', 'NM', '2026-04-05'); -- Edge case: Customer with no orders

-- ==========================================
-- 2. INSERTING 30 CATEGORIES
-- ==========================================
INSERT INTO categories (category_id, category_name) VALUES
(1, 'Electronics'),
(2, 'Clothing'),
(3, 'Home & Kitchen'),
(4, 'Beauty & Personal Care'),
(5, 'Books'),
(6, 'Sports & Outdoors'),
(7, 'Toys & Games'),
(8, 'Automotive'),
(9, 'Tools & Home Improvement'),
(10, 'Grocery & Gourmet Food'),
(11, 'Office Products'),
(12, 'Pet Supplies'),
(13, 'Patio, Lawn & Garden'),
(14, 'Jewelry'),
(15, 'Musical Instruments'),
(16, 'Shoes'),
(17, 'Software'),
(18, 'Health & Household'),
(19, 'Baby'),
(20, 'Video Games'),
(21, 'Industrial & Scientific'),
(22, 'Movies & TV'),
(23, 'Collectibles & Fine Art'),
(24, 'Watches'),
(25, 'Luggage & Travel Gear'),
(26, 'Furniture'),
(27, 'Art, Crafts & Sewing'),
(28, 'Cell Phones & Accessories'),
(29, 'Smart Home'), -- Category with no products
(30, 'Gift Cards'); -- Category with no products

-- ==========================================
-- 3. INSERTING 30 PRODUCTS
-- ==========================================
INSERT INTO products (product_id, product_name, category_id, price, stock_quantity) VALUES
(1, 'iPhone 15 Pro', 1, 999.99, 50),
(2, 'Samsung Galaxy S24', 1, 899.99, 40),
(3, 'Sony WH-1000XM5 Headphones', 1, 399.99, 30),
(4, 'Men\'s Leather Jacket', 2, 199.99, 25),
(5, 'Running Shoes', 16, 120.00, 80),
(6, 'Ceramic Cookware Set', 3, 249.99, 15),
(7, 'Air Fryer XL', 3, 99.99, 35),
(8, 'Anti-Aging Face Serum', 4, 45.00, 100),
(9, 'Matte Lipstick Set', 4, 22.00, 150),
(10, 'SQL Database Design Guide', 5, 54.99, 60),
(11, 'Sci-Fi Fiction Novel', 5, 14.99, 200),
(12, 'Eco-Friendly Yoga Mat', 6, 29.99, 120),
(13, '4-Person Camping Tent', 6, 150.00, 10),
(14, 'Lego Star Wars Millenium Falcon', 7, 79.99, 45),
(15, 'Catan Board Game', 7, 49.99, 50),
(16, 'Magnetic Car Phone Mount', 8, 15.99, 300),
(17, '20V Cordless Drill Kit', 9, 89.99, 20),
(18, 'Organic Dark Roast Coffee Beans', 10, 18.99, 500),
(19, 'Ergonomic Office Chair', 11, 189.99, 12),
(20, 'Premium Dog Chew Toys Set', 12, 12.99, 150),
(21, 'Solar Garden Pathway Lights', 13, 34.99, 90),
(22, '14k Gold Pendant Necklace', 14, 299.99, 8),
(23, 'Acoustic Guitar Bundle', 15, 199.99, 15),
(24, 'Men\'s Waterproof Leather Boots', 16, 149.99, 30),
(25, 'Total Antivirus 1-Year Subscription', 17, 29.99, 1000),
(26, 'Daily Multivitamin Gummies', 18, 19.99, 250),
(27, 'Organic Cotton Baby Swaddle', 19, 24.99, 75),
(28, 'PlayStation 5 Console Slim', 20, 499.99, 5),
(29, 'RGB Mechanical Keyboard', 1, 129.99, 0), -- Out of stock product
(30, 'Smart Wi-Fi Thermostat', 28, 249.99, 20); -- Product never purchased

-- ==========================================
-- 4. INSERTING 30 ORDERS
-- ==========================================
INSERT INTO orders (order_id, customer_id, order_date, order_status, total_amount) VALUES
(1, 1, '2025-01-15 10:30:00', 'Delivered', 1399.98),
(2, 2, '2025-01-20 14:15:00', 'Delivered', 199.99),
(3, 3, '2025-02-10 09:00:00', 'Delivered', 99.99),
(4, 4, '2025-02-14 18:45:00', 'Delivered', 45.00),
(5, 1, '2025-02-28 11:20:00', 'Delivered', 54.99), -- Repeat customer
(6, 5, '2025-03-05 13:10:00', 'Delivered', 249.99),
(7, 6, '2025-03-12 16:00:00', 'Delivered', 150.00),
(8, 7, '2025-04-10 15:30:00', 'Delivered', 79.99),
(9, 8, '2025-04-20 12:00:00', 'Cancelled', 15.99), -- Cancelled order
(10, 9, '2025-05-02 08:30:00', 'Delivered', 18.99),
(11, 10, '2025-05-15 14:40:00', 'Delivered', 189.99),
(12, 2, '2025-06-01 10:15:00', 'Delivered', 240.00), -- Repeat customer
(13, 11, '2025-06-20 17:00:00', 'Delivered', 12.99),
(14, 12, '2025-07-04 11:30:00', 'Delivered', 34.99),
(15, 13, '2025-07-15 13:45:00', 'Returned', 299.99), -- Returned order
(16, 14, '2025-08-12 09:15:00', 'Delivered', 199.99),
(17, 15, '2025-08-25 15:20:00', 'Delivered', 149.99),
(18, 1, '2025-09-05 16:30:00', 'Delivered', 29.99), -- Repeat customer
(19, 16, '2025-09-18 10:00:00', 'Delivered', 19.99),
(20, 17, '2025-10-02 12:45:00', 'Delivered', 24.99),
(21, 18, '2025-10-15 14:00:00', 'Delivered', 499.99),
(22, 19, '2025-11-05 11:15:00', 'Delivered', 89.99),
(23, 20, '2025-11-12 15:30:00', 'Delivered', 49.99),
(24, 2, '2025-12-05 16:20:00', 'Delivered', 899.99), -- Repeat customer
(25, 21, '2025-12-20 09:45:00', 'Delivered', 22.00),
(26, 22, '2026-01-10 13:00:00', 'Delivered', 14.99),
(27, 23, '2026-02-15 11:00:00', 'Delivered', 29.99),
(28, 24, '2026-03-20 14:30:00', 'Shipped', 999.99), -- Shipped but not delivered yet
(29, 25, '2026-04-12 10:15:00', 'Shipped', 399.99), -- Shipped but not delivered yet
(30, 26, '2026-05-18 16:00:00', 'Pending', 199.99); -- Pending order, no items matched (abandoned cart edge case)

-- ==========================================
-- 5. INSERTING 30 ORDER ITEMS
-- ==========================================
-- Maps order lines. Order 1 has 2 items, Order 30 has 0 items.
INSERT INTO order_items (order_item_id, order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 1, 999.99), -- iPhone for Order 1
(2, 1, 3, 1, 399.99), -- Headphones for Order 1
(3, 2, 4, 1, 199.99),
(4, 3, 7, 1, 99.99),
(5, 4, 8, 1, 45.00),
(6, 5, 10, 1, 54.99),
(7, 6, 6, 1, 249.99),
(8, 7, 13, 1, 150.00),
(9, 8, 14, 1, 79.99),
(10, 9, 16, 1, 15.99),
(11, 10, 18, 1, 18.99),
(12, 11, 19, 1, 189.99),
(13, 12, 5, 2, 120.00), -- 2 pairs of running shoes
(14, 13, 20, 1, 12.99),
(15, 14, 21, 1, 34.99),
(16, 15, 22, 1, 299.99),
(17, 16, 23, 1, 199.99),
(18, 17, 24, 1, 149.99),
(19, 18, 25, 1, 29.99),
(20, 19, 26, 1, 19.99),
(21, 20, 27, 1, 24.99),
(22, 21, 28, 1, 499.99),
(23, 22, 17, 1, 89.99),
(24, 23, 15, 1, 49.99),
(25, 24, 2, 1, 899.99),
(26, 25, 9, 1, 22.00),
(27, 26, 11, 1, 14.99),
(28, 27, 12, 1, 29.99),
(29, 28, 1, 1, 999.99),
(30, 29, 3, 1, 399.99);

-- ==========================================
-- 6. INSERTING 30 PAYMENTS
-- ==========================================
-- Each order has exactly one payment tracking event.
INSERT INTO payments (payment_id, order_id, payment_method, payment_status, payment_date, amount_paid) VALUES
(1, 1, 'Credit Card', 'Completed', '2025-01-15 10:35:00', 1399.98),
(2, 2, 'PayPal', 'Completed', '2025-01-20 14:20:00', 199.99),
(3, 3, 'UPI', 'Completed', '2025-02-10 09:05:00', 99.99),
(4, 4, 'Debit Card', 'Completed', '2025-02-14 18:50:00', 45.00),
(5, 5, 'Credit Card', 'Completed', '2025-02-28 11:25:00', 54.99),
(6, 6, 'Net Banking', 'Completed', '2025-03-05 13:15:00', 249.99),
(7, 7, 'UPI', 'Completed', '2025-03-12 16:05:00', 150.00),
(8, 8, 'Credit Card', 'Completed', '2025-04-10 15:35:00', 79.99),
(9, 9, 'Credit Card', 'Failed', '2025-04-20 12:05:00', 0.00), -- Failed payment
(10, 10, 'UPI', 'Completed', '2025-05-02 08:35:00', 18.99),
(11, 11, 'Debit Card', 'Completed', '2025-05-15 14:45:00', 189.99),
(12, 12, 'Credit Card', 'Completed', '2025-06-01 10:20:00', 240.00),
(13, 13, 'PayPal', 'Completed', '2025-06-20 17:05:00', 12.99),
(14, 14, 'UPI', 'Completed', '2025-07-04 11:35:00', 34.99),
(15, 15, 'Credit Card', 'Refunded', '2025-07-20 10:00:00', 299.99), -- Refunded after return
(16, 16, 'Net Banking', 'Completed', '2025-08-12 09:20:00', 199.99),
(17, 17, 'UPI', 'Completed', '2025-08-25 15:25:00', 149.99),
(18, 18, 'Credit Card', 'Completed', '2025-09-05 16:35:00', 29.99),
(19, 19, 'PayPal', 'Completed', '2025-09-18 10:05:00', 19.99),
(20, 20, 'UPI', 'Completed', '2025-10-02 12:50:00', 24.99),
(21, 21, 'Credit Card', 'Completed', '2025-10-15 14:05:00', 499.99),
(22, 22, 'Debit Card', 'Completed', '2025-11-05 11:20:00', 89.99),
(23, 23, 'UPI', 'Completed', '2025-11-12 15:35:00', 49.99),
(24, 24, 'Credit Card', 'Completed', '2025-12-05 16:25:00', 899.99),
(25, 25, 'Cash on Delivery', 'Completed', '2025-12-22 14:00:00', 22.00), -- COD completed at delivery
(26, 26, 'UPI', 'Completed', '2026-01-10 13:05:00', 14.99),
(27, 27, 'PayPal', 'Completed', '2026-02-15 11:05:00', 29.99),
(28, 28, 'Credit Card', 'Completed', '2026-03-20 14:35:00', 999.99),
(29, 29, 'UPI', 'Completed', '2026-04-12 10:20:00', 399.99),
(30, 30, 'Credit Card', 'Pending', NULL, 0.00); -- Pending payment

-- ==========================================
-- 7. INSERTING 30 SHIPPING RECORDS
-- ==========================================
-- Links shipping to orders. Shows real-world shipping lifecycles.
INSERT INTO shipping (shipping_id, order_id, shipping_address, city, state, delivery_date, delivery_status) VALUES
(1, 1, '123 Broadway', 'New York', 'NY', '2025-01-18', 'Delivered'),
(2, 2, '456 Sunset Blvd', 'Los Angeles', 'CA', '2025-01-23', 'Delivered'),
(3, 3, '789 Michigan Ave', 'Chicago', 'IL', '2025-02-14', 'Delivered'),
(4, 4, '101 Pine St', 'Houston', 'TX', '2025-02-17', 'Delivered'),
(5, 5, '123 Broadway', 'New York', 'NY', '2025-03-03', 'Delivered'),
(6, 6, '202 Maple St', 'Phoenix', 'AZ', '2025-03-08', 'Delivered'),
(7, 7, '303 Cedar Rd', 'Philadelphia', 'PA', '2025-03-16', 'Delivered'),
(8, 8, '404 Oak Ln', 'San Antonio', 'TX', '2025-04-14', 'Delivered'),
(9, 9, '505 Spruce St', 'San Diego', 'CA', NULL, 'Failed'), -- Failed shipment due to order cancellation
(10, 10, '606 Walnut Dr', 'Dallas', 'TX', '2025-05-06', 'Delivered'),
(11, 11, '707 Cherry Ave', 'San Jose', 'CA', '2025-05-19', 'Delivered'),
(12, 12, '456 Sunset Blvd', 'Los Angeles', 'CA', '2025-06-05', 'Delivered'),
(13, 13, '808 Elm Pl', 'Austin', 'TX', '2025-06-24', 'Delivered'),
(14, 14, '909 Hickory St', 'Jacksonville', 'FL', '2025-07-08', 'Delivered'),
(15, 15, '111 Magnolia Ave', 'Fort Worth', 'TX', '2025-07-18', 'Returned'), -- Delivered then returned
(16, 16, '222 Poplar Rd', 'Columbus', 'OH', '2025-08-16', 'Delivered'),
(17, 17, '333 Birch Ln', 'Charlotte', 'NC', '2025-08-29', 'Delivered'),
(18, 18, '123 Broadway', 'New York', 'NY', '2025-09-09', 'Delivered'),
(19, 19, '444 Ash Blvd', 'San Francisco', 'CA', '2025-09-22', 'Delivered'),
(20, 20, '555 Beech St', 'Indianapolis', 'IN', '2025-10-06', 'Delivered'),
(21, 21, '666 Chestnut Dr', 'Seattle', 'WA', '2025-10-19', 'Delivered'),
(22, 22, '777 Cypress Ave', 'Denver', 'CO', '2025-11-09', 'Delivered'),
(23, 23, '888 Fir Rd', 'Boston', 'MA', '2025-11-16', 'Delivered'),
(24, 24, '456 Sunset Blvd', 'Los Angeles', 'CA', '2025-12-09', 'Delivered'),
(25, 25, '999 Larch Pl', 'El Paso', 'TX', '2025-12-25', 'Delivered'),
(26, 26, '123 Pinecrest St', 'Detroit', 'MI', '2026-01-14', 'Delivered'),
(27, 27, '456 Ridge Rd', 'Nashville', 'TN', '2026-02-19', 'Delivered'),
(28, 28, '789 Summit Ave', 'Memphis', 'TN', NULL, 'Shipped'), -- Shipped, not yet delivered
(29, 29, '321 Overlook Dr', 'Portland', 'OR', NULL, 'Shipped'), -- Shipped, not yet delivered
(30, 30, '654 Vista Way', 'Oklahoma City', 'OK', NULL, 'Pending'); -- Pending shipment
