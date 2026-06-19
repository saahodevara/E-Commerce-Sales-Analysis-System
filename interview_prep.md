# SQL Developer Interview Preparation Guide

This document contains resume points and interview preparation notes for the **E-Commerce Sales Analysis System** project, tailored for freshers and junior SQL Developer interviews.

---

## 📄 Part 9: Resume Content

### E-Commerce Sales Analysis System (Duration: 2 Months)
**Technologies**: MySQL 8.0, MySQL Workbench, Microsoft Excel, Power BI

**Project Summary**: Designed and implemented a production-ready, 3NF normalized e-commerce database system from scratch. Developed complex analytical queries and database objects to monitor sales trends, customer behavior, and inventory health.

**Core Responsibilities & Achievements**:
- **Normalized Schema Architecture**: Designed a 7-table schema in 3rd Normal Form (3NF) to store customers, orders, order items, products, categories, payments, and shipping info.
- **Enforced Relational Integrity**: Implemented primary keys, foreign keys with cascading actions (`ON DELETE SET NULL`, `ON DELETE CASCADE`), and CHECK constraints (e.g., price constraints, status enums) to secure database accuracy.
- **Advanced SQL Analytics**: Authored and optimized SQL scripts utilizing Common Table Expressions (CTEs), multi-table Joins, and Window Functions (`ROW_NUMBER()`, `RANK()`, `LEAD()`, `LAG()`, `NTILE()`) to extract KPIs like Month-over-Month (MoM) revenue growth, running totals, and RFM customer segmentation.
- **Database Programming Objects**: Developed reusable views (`vw_customer_order_summary`, `vw_product_sales_performance`), stored procedures, and custom user-defined functions to automate checkout steps and calculate dynamic customer tier discounts.
- **Inventory Control Automation**: Programmed a database Trigger (`tr_after_insert_order_item`) to automatically decrement stock levels upon checkout, utilizing constraints to block overselling and prevent stockouts.
- **Performance Optimization**: Created target indexing strategies (`idx_customers_city_state`, `idx_orders_date`, etc.) to minimize search execution times on frequent joins and filters.

---

## 🗣️ Project Walkthroughs

### ⏱️ 2-Minute Project Walkthrough (Elevator Pitch)
> "In my portfolio project, I built a complete **E-Commerce Sales Analysis System** using MySQL. The goal of the project was to design a clean, relational database that tracks the complete lifecycle of online orders—from customer profile and product catalogs to order line items, payment states, and shipping deliveries.
>
> I normalized the database into 7 tables to ensure 3NF compliance, minimizing redundancy and data anomalies. To guarantee business rule compliance, I implemented several CHECK constraints and an automated trigger that manages inventory levels in real-time, blocking orders if stock falls below zero.
>
> On the analysis side, I wrote SQL scripts to answer critical business questions, such as identifying our top 10 customers, tracking Month-over-Month revenue growth, and building an RFM customer segmentation report using window functions. The project demonstrates my ability to design schemas, write complex queries (using CTEs and window functions), and create database programming objects like stored procedures, views, and transactions."

---

### ⏱️ 5-Minute Project Walkthrough (Technical Deep Dive)
> "For my database project, I wanted to simulate a real-world production e-commerce store. I designed and deployed the **E-Commerce Sales Analysis System** in MySQL 8.0.
> 
> **Database Design**:
> The schema comprises 7 tables: `customers`, `categories`, `products`, `orders`, `order_items`, `payments`, and `shipping`. To ensure data integrity, I implemented structural constraints. Master catalog tables like products and categories use `ON DELETE SET NULL` for foreign keys, ensuring that if a category is deleted, historical order details remain intact. Operational sub-tables like order items, payments, and shipping use `ON DELETE CASCADE` linked to the main order header, ensuring no orphaned transaction data is left behind.
> 
> **Operational Automation**:
> I automated inventory tracking using a trigger, `tr_after_insert_order_item`. Whenever a new item is purchased, the trigger automatically decrements stock. If the purchase quantity exceeds available stock, the trigger signals an exception, which automatically rolls back the entire parent transaction, protecting the store from overselling. I wrapped this checkout pipeline in a safe transaction procedure (`sp_transactional_checkout`) containing structured error handlers to support ACID compliance.
> 
> **Analytical Queries**:
> I structured the business analysis into three difficulty levels. For analytics, I heavily utilized Common Table Expressions (CTEs) and Window Functions. For instance:
> 1. **MoM Revenue Growth**: I wrote a CTE that calculates monthly sales totals and then used the `LAG()` window function to retrieve the previous month's revenue, calculating the exact growth percentage.
> 2. **RFM Customer Segmentation**: I grouped customer sales and used `NTILE(5)` window functions to score Recency, Frequency, and Monetary values, categorizing users into segments like 'Champions', 'Loyal Customers', or 'At Risk'.
> 3. **Top Regional Performers**: Using `ROW_NUMBER() OVER (PARTITION BY state ORDER BY SUM(total_amount) DESC)`, I identified the highest-spending customer in each US state.
> 
> **Optimization**:
> Finally, I optimized execution times by creating composite indexes on fields frequently used in WHERE clauses and JOIN keys (such as order date, shipping status, and customer state/city). This project shows I can not only write clean queries but also design a scalable, secure, and business-focused relational schema."

---

## 💼 Interview Round Answers

### 👤 HR Round: "Tell me about your SQL project."
**Answer**:
"I created an E-Commerce Sales Analysis System because I wanted to work on a project that mirrors the technical challenges of a real retail platform. I designed a 7-table database using MySQL to store and connect customer information, orders, products, payments, and shipping. I then wrote analytical SQL scripts to answer business questions, such as tracking sales trends, finding the best-performing categories, and grouping customers based on their spending. This project helped me practice database design, writing complex queries with CTEs and window functions, and setting up triggers to automate operations."

---

### 💻 Technical Round (TR): "Why did you choose this database design?"
**Answer**:
"I chose a normalized relational design in 3rd Normal Form (3NF) to eliminate data redundancy and ensure transactional consistency (ACID compliance). 
For example, splitting order details into `orders` (the transaction header) and `order_items` (the transaction lines) prevents repeating customer and date information for every product purchased. 
Furthermore, I configured foreign key constraints with careful delete behaviors. I applied `ON DELETE SET NULL` on categories and products so that deleting catalog records doesn't wipe out historical sales history. Conversely, I applied `ON DELETE CASCADE` on shipping, payments, and order items because these records have no independent meaning if the parent order is deleted. Finally, I added indexes on join keys and filter columns, like order date and shipping status, to optimize read times."

---

### 📈 Managerial Round (MR): "What business value did this project provide?"
**Answer**:
"This project translates raw transactional data into actionable business intelligence across three main areas:
1. **Marketing & Customer Retention**: By writing an RFM (Recency, Frequency, Monetary) analysis query, the database automatically identifies high-value customers ('Champions') for loyalty campaigns and highlights 'At Risk' customers who haven't ordered in a long time.
2. **Operations & Logistics**: The shipping query calculates delivery timelines and highlights delivery failures or pending shipments, allowing managers to monitor courier performance.
3. **Inventory Management**: The combination of check constraints and stock triggers prevents overselling (saving customer support costs) and provides a reorder warning report identifying products running low on stock, which improves supply chain management."

---

## ❓ 30 Project-Specific Interview Questions & Answers

### 1. What is the difference between `orders` and `order_items` tables, and why did you separate them?
**Answer**: 
They represent a 1-to-Many relationship. `orders` contains the order header (order date, customer ID, order status, total amount), while `order_items` contains the line items (specific products, quantity, unit price). Separating them normalizes the database, preventing redundant columns (like customer ID and order date) from repeating for every product bought in a single checkout.

### 2. How does the database prevent selling a product that is out of stock?
**Answer**:
We use a database trigger `tr_after_insert_order_item` that checks the product's `stock_quantity` before inserting. If the stock is less than the requested quantity, the trigger raises a custom SQLSTATE exception using the `SIGNAL` statement. This exception interrupts the transaction, causing a rollback. Additionally, a CHECK constraint `chk_products_stock CHECK (stock_quantity >= 0)` on the products table acts as a secondary layer of protection.

### 3. How did you handle payments and orders relationships?
**Answer**:
Each order has exactly one payment tracking record. This is a 1-to-1 relationship between `orders` and `payments`. We enforce this by referencing `order_id` in the `payments` table. In a real-world scenario, we could allow multiple payment records per order to handle split payments or payment retries, but for this design, we mapped 1-to-1.

### 4. What is the purpose of the `ON DELETE SET NULL` constraint on the products table?
**Answer**:
If a product is deleted from the catalog, we do not want to delete the historical order line items, as that would ruin financial reporting. `ON DELETE SET NULL` sets the `product_id` field in `order_items` to `NULL` but preserves the row, preserving the `quantity`, `unit_price`, and overall sales totals.

### 5. Why did you use `DECIMAL(10, 2)` instead of `FLOAT` or `DOUBLE` for prices?
**Answer**:
`FLOAT` and `DOUBLE` are approximate, floating-point data types that introduce rounding errors during arithmetic. For financial calculations, we require exact precision. `DECIMAL(10,2)` guarantees exact decimal representations up to 10 digits with 2 decimal places.

### 6. What index strategy did you implement and why?
**Answer**:
I implemented:
- Composite index on `customers(state, city)` because state-wise and city-wise sales aggregation is a frequent report query.
- Single-column indexes on foreign keys (`orders(customer_id)`, `order_items(product_id)`) because these columns are constantly used in JOIN predicates.
- Indexes on `orders(order_date)` and `shipping(delivery_status)` to accelerate time-period filters and operational delivery tracking.

### 7. Write an SQL query to find the second highest selling category.
**Answer**:
We use a CTE and a window function:
```sql
WITH RankedCategories AS (
    SELECT 
        c.category_name,
        SUM(oi.quantity * oi.unit_price) AS revenue,
        DENSE_RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS rnk
    FROM categories c
    INNER JOIN products p ON c.category_id = p.category_id
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY c.category_id, c.category_name
)
SELECT category_name, revenue FROM RankedCategories WHERE rnk = 2;
```

### 8. Explain how you calculated Month-over-Month (MoM) revenue growth.
**Answer**:
I grouped order amounts by month using `DATE_FORMAT(order_date, '%Y-%m')`. Then, using a CTE, I applied the `LAG()` window function to retrieve the previous month's revenue for the current row. I then calculated the growth percentage: `((Current_Month - Previous_Month) / Previous_Month) * 100`.

### 9. What is RFM analysis and how did you write it in SQL?
**Answer**:
RFM stands for Recency (how recently a customer purchased), Frequency (how often they purchase), and Monetary (how much they spend). In SQL, I used `DATEDIFF()` to calculate recency, `COUNT()` for frequency, and `SUM()` for monetary values. Then I applied `NTILE(5)` window functions to score each customer from 1 to 5, which allowed me to classify them into segments like 'Champions' or 'At Risk'.

### 10. Why did you use `DENSE_RANK()` instead of `RANK()` for category ranking?
**Answer**:
If two categories have the exact same revenue, both `RANK()` and `DENSE_RANK()` assign them the same rank (e.g., 2). However, `RANK()` skips ranks (assigning the next item rank 4), whereas `DENSE_RANK()` does not skip ranks (assigning the next item rank 3). For sales rankings, we want sequential ranks without gaps.

### 11. How do you find customers who have registered but never placed an order?
**Answer**:
I perform a `LEFT JOIN` from `customers` to `orders` on `customer_id` and filter for rows where the order table's primary key is `NULL`:
```sql
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;
```

### 12. How do you find products that have never been purchased?
**Answer**:
Similar to the customer query, I `LEFT JOIN` the `products` table to `order_items` on `product_id` and filter where `order_item_id IS NULL`.

### 13. What is the difference between `WHERE` and `HAVING` in GROUP BY queries?
**Answer**:
`WHERE` filters individual rows *before* aggregation takes place. `HAVING` filters aggregated groups *after* the `GROUP BY` clause is evaluated.

### 14. What are database transactions, and how did you use them here?
**Answer**:
Transactions ensure database operations are atomic, consistent, isolated, and durable (ACID). I created `sp_transactional_checkout` to handle purchases. It groups inserting an order header, inserting order items, recording payment, and updating shipping. If any insert fails (like out of stock), the `EXIT HANDLER FOR SQLEXCEPTION` triggers a `ROLLBACK`, leaving the database in its original state.

### 15. What is the role of the view `vw_customer_order_summary`?
**Answer**:
It acts as a virtual table that pre-aggregates customer details with their order count, total spent, and average order value. This simplifies queries for BI tools, preventing analysts from having to write complex joins and group-by logic repeatedly.

### 16. How did you handle null values in the database queries?
**Answer**:
I used `COALESCE(column, replacement)` to convert NULL values to logical defaults. For example, in customer spending reports, I used `COALESCE(SUM(total_amount), 0.00)` to ensure inactive customers show $0.00 spend instead of `NULL`.

### 17. How does a Correlated Subquery differ from a standard Subquery?
**Answer**:
A standard subquery runs once, independently of the outer query. A correlated subquery executes repeatedly—once for each row candidate evaluated by the outer query—because it references columns from the outer query.

### 18. Write a query to find the top customer by spending in each state.
**Answer**:
```sql
WITH RankedCustomers AS (
    SELECT c.state, c.customer_id, c.first_name, c.last_name, SUM(o.total_amount) AS total,
           ROW_NUMBER() OVER (PARTITION BY c.state ORDER BY SUM(o.total_amount) DESC) as rnk
    FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.state, c.customer_id
)
SELECT state, customer_id, first_name, last_name, total 
FROM RankedCustomers WHERE rnk = 1;
```

### 19. What is a Deterministic function in MySQL?
**Answer**:
A deterministic function always returns the exact same output when provided with the exact same input values. In MySQL, functions must be marked as `DETERMINISTIC`, `NO SQL`, or `READS SQL DATA` to ensure binary logging safety.

### 20. How did you structure the `shipping` table to ensure one-to-one order mapping?
**Answer**:
I defined the `order_id` column in the `shipping` table with a `UNIQUE` constraint in addition to its `FOREIGN KEY` reference. This prevents inserting multiple shipping addresses for a single order.

### 21. How do you calculate Average Order Value (AOV)?
**Answer**:
`AOV = Total Sales Revenue / Total Number of Orders`. In SQL: `SELECT SUM(total_amount) / COUNT(order_id) FROM orders;`.

### 22. What is the execution order of an SQL query?
**Answer**:
The logical query processing order is: `FROM` -> `ON` -> `JOIN` -> `WHERE` -> `GROUP BY` -> `WITHIN/HAVING` -> `SELECT` -> `DISTINCT` -> `ORDER BY` -> `LIMIT`.

### 23. What is database normalization, and is this project normalized?
**Answer**:
Database normalization is the process of structuring a database to reduce data redundancy and improve data integrity. This database is normalized to 3rd Normal Form (3NF). Every attribute is dependent only on the primary key, the whole primary key, and nothing but the primary key.

### 24. What does the `LEAD()` function do?
**Answer**:
It is a window function that lets you access data from a subsequent row in the result set without performing a self-join. I used it to display the value of the customer's next order alongside their current order.

### 25. Explain the `tr_after_insert_order_item` trigger.
**Answer**:
It fires automatically after a record is successfully written to `order_items`. It retrieves the product's current stock. If the stock is sufficient, it updates the `products` table, subtracting the purchased quantity. If insufficient, it aborts the operation.

### 26. How do you find the most used payment method?
**Answer**:
```sql
SELECT payment_method, COUNT(*) AS usage_count
FROM payments
GROUP BY payment_method
ORDER BY usage_count DESC
LIMIT 1;
```

### 27. What happens to the payment record if an order is deleted?
**Answer**:
Since payments table has a foreign key to orders with `ON DELETE CASCADE`, deleting an order automatically deletes its corresponding payment records.

### 28. What is the difference between `RANK()` and `ROW_NUMBER()`?
**Answer**:
`ROW_NUMBER()` assigns a unique sequential integer to rows starting at 1, regardless of duplicate values. `RANK()` assigns identical ranks to duplicates, skipping subsequent numbers.

### 29. Can a CHECK constraint reference columns in another table?
**Answer**:
No. SQL CHECK constraints can only check expressions involving columns of the row currently being inserted or updated in that specific table. To enforce cross-table constraints, we must use triggers.

### 30. How can this SQL database be connected to a visualization tool like Power BI?
**Answer**:
Power BI provides a native MySQL database connector. You provide the database server address, port (default 3306), database name (`ecommerce_db`), and credentials. Once connected, you can import tables, views (like `vw_customer_order_summary`), or write custom SQL queries directly inside Power BI Desktop to build dashboards.
