# E-Commerce Sales Analysis System

A portfolio-grade relational database design and SQL business analytics project built on **MySQL 8.0**. This project demonstrates database normalization, integrity constraints, and query analysis (joins, subqueries, CTEs, window functions, and database programming objects like views, stored procedures, functions, triggers, and transactions) to solve real-world e-commerce retail challenges.

---

## 📖 Part 1: Project Overview

### Project Introduction
In the modern retail ecosystem, data is the primary driver of growth and operational excellence. The **E-Commerce Sales Analysis System** is a normalized relational database designed to track and analyze customer behavior, product catalog levels, transaction line items, payment gateways, and shipping logistics. By structuring raw transactional data into clean, indexed tables, this system enables managers and data analysts to write performance-optimized queries that reveal critical sales metrics and business opportunities.

### Business Problem Statement
An growing e-commerce retail company experiences high transaction volumes across multiple states but lacks a central data infrastructure. Currently, data is scattered across flat-file logs (CSVs) for orders, customer profiles, shipping sheets, and payment gateways. This makes it impossible to:
- Identify top-performing product categories.
- Calculate customer lifetime value (CLV) or perform RFM segmentation.
- Monitor order fulfillment times or shipping failures.
- Automate inventory checks and prevent overselling.

The business needs a unified database schema with built-in constraints to ensure data quality, coupled with a robust set of analytical queries to drive daily data-informed decisions.

### Objectives
1. **Relational Database Design**: Design a normalized (3NF) relational database schema for e-commerce transactional tracking.
2. **Data Integrity & Automation**: Implement automatic stock level checks using database triggers and enforce structural integrity with constraints (foreign keys, CHECK constraints, UNIQUE, NOT NULL).
3. **Advanced Analytics Queries**: Write complex SQL queries using Common Table Expressions (CTEs), Window Functions, and joins to resolve business questions.
4. **Operations Reporting**: Build Views for aggregated sales reports and develop Stored Procedures to retrieve order history and handle secure checkout transactions.

### Scope
The project covers:
- Core Customer Profiles (`customers`) and Product Categories (`categories`, `products`).
- Transaction Flow (`orders`, `order_items`).
- Post-Order Flow: Payment Gateway Transactions (`payments`) and Shipping/Logistics (`shipping`).
- High-level reports like RFM customer segmentation, Month-over-Month (MoM) revenue growth, and inventory reorder metrics.

It does **not** cover real-time cart tracking, customer reviews/ratings, or multi-currency processing, focusing purely on core business-critical transactional and analytical processes.

### Technologies Used
- **Database Engine**: MySQL 8.0 (utilizing the InnoDB storage engine for transactional safety/ACID properties).
- **Design Tools**: MySQL Workbench (schema design and execution), DBdiagram.io.
- **Analytics Integration**: SQL scripts ready for integration with Excel or Power BI dashboards.

### Expected Outcomes
- A fully populated, normalized MySQL database containing 7 tables.
- Automated inventory management via safe database triggers.
- Production-grade analytical SQL queries ready to power BI tools or backend services.
- Robust, transaction-safe procedures to support operations.

---

## 📐 Part 2: Database Design

### Entity-Relationship Diagram (ERD)

```mermaid
erDiagram
    customers ||--o{ orders : "places (1:M)"
    categories ||--o{ products : "contains (1:M)"
    products ||--o{ order_items : "included in (1:M)"
    orders ||--|{ order_items : "contains (1:M)"
    orders ||--|| payments : "paid by (1:1)"
    orders ||--|| shipping : "shipped via (1:1)"
```

### Table Relationships & Cardinality

1. **`customers` to `orders` (1:Many)**: 
   - A customer can place many orders over time, but each order is placed by exactly one customer. 
   - Enforced via `customer_id` as a foreign key in the `orders` table.
2. **`categories` to `products` (1:Many)**:
   - A product category can contain multiple products, but a product belongs to one primary category.
   - Enforced via `category_id` as a foreign key in the `products` table.
3. **`orders` to `order_items` (1:Many)**:
   - An order header contains one or more line items (products purchased). 
   - Enforced via `order_id` in the `order_items` table.
4. **`products` to `order_items` (1:Many)**:
   - A product can appear on multiple order line items across different orders.
   - Enforced via `product_id` in the `order_items` table.
5. **`orders` to `payments` (1:1 or 1:Many)**:
   - For transactional simplicity, each order maps to a single payment record tracking payment status, method, and date.
   - Enforced via a foreign key on `order_id` in the `payments` table.
6. **`orders` to `shipping` (1:1)**:
   - Each order has exactly one shipping address and tracking record.
   - Enforced via `order_id` as a `UNIQUE` foreign key in the `shipping` table to guarantee a 1-to-1 mapping.

### Constraints & Indexes Summary

- **Primary Keys (PK)**: Auto-incrementing integers (`customer_id`, `category_id`, `product_id`, `order_id`, `order_item_id`, `payment_id`, `shipping_id`) for surrogate identification.
- **Foreign Keys (FK)**: Cascading rules are set to `ON DELETE SET NULL` for master catalogs (customers, products, categories) so transaction records are preserved even if catalog items are removed. Order sub-records (order items, payments, shipping) use `ON DELETE CASCADE` to clear transaction-dependent records when an order header is deleted.
- **Check Constraints**:
  - `price >= 0` and `stock_quantity >= 0` on `products` table.
  - `gender IN ('M', 'F', 'O')` on `customers` table.
  - `quantity > 0` on `order_items` table.
  - Allowed status lists for `order_status`, `payment_method`, `payment_status`, and `delivery_status`.
- **Indexes**:
  - Multi-column index on `customers(state, city)` to optimize regional sales calculations.
  - Index on `orders(order_date)` and `orders(order_status)` for date-range filters and sales analysis.
  - Index on catalog foreign keys (`products(category_id)`, `order_items(product_id)`) to speed up join operations.

---

## 🛠️ Installation & Setup Guide

To deploy this database locally on MySQL Workbench:

1. Clone or copy this project folder.
2. Open MySQL Workbench and connect to your database instance.
3. Run the schema creation file:
   ```bash
   # Run in terminal or open and execute in Workbench editor
   mysql -u your_username -p < schema.sql
   ```
4. Run the seed data script:
   ```bash
   mysql -u your_username -p < seed_data.sql
   ```
5. Open and execute the analytical queries from `queries.sql` to verify data matches and check performance indexes.

---

## 📋 Part 8: Project Documentation

### Database Assumptions
1. **Single Currency**: All prices and monetary amounts are in USD ($).
2. **Fixed Category Mapping**: Every product must reside in exactly one category (though it can be updated or set to NULL if a category is deleted).
3. **Fulfillment Tracking**: A delivery status cannot be marked as 'Delivered' without a valid `delivery_date` timestamp.
4. **Order Status Alignment**: If an order status is 'Cancelled', the corresponding shipment is marked 'Failed' and payments are updated.

### Database Design Challenges
- **Inventory Concurrency (Race Conditions)**: In high-traffic e-commerce systems, multiple customers might buy a low-stock product at the exact same millisecond. Placing check constraints alone does not prevent race conditions. The project resolves this by using an **InnoDB database engine** combined with **ACID Transactions** (`sp_transactional_checkout`) and database **Triggers** (`tr_after_insert_order_item`). The trigger intercepts insertion and throws a system exception before committing if the stock level would drop below zero, forcing a rollback of the current transaction.
- **Cascading Deletes**: We chose `ON DELETE SET NULL` on categories and products. If we delete a product, we do not want to delete historical orders containing that product, as that would alter historical financial statements. Instead, we keep the line item, but set the product reference to `NULL`, maintaining accurate historical totals.

### Future Enhancements
1. **Coupon & Discount Engine**: Introduce a `coupons` table and link it to orders to track promotional performance.
2. **Logistics Tracking**: Expand the `shipping` table into a full `shipment_tracking` logs table to track package transit intervals.
3. **Cart Abandonment Tracking**: Create a temporary `carts` and `cart_items` table to analyze products added to cart but not purchased.
4. **Full-Text Product Search**: Add a full-text index on `product_name` and `product_description` to support rapid search queries.
