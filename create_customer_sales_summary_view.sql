-- Creates or replaces the customer sales summary view.
-- This file changes the database schema. Run only in an approved environment
-- after confirming the target schema and taking a backup.
-- MySQL assigns the executing account as the view DEFINER.
-- SQL SECURITY INVOKER checks privileges using the account querying the view.

USE mini_erp;

CREATE OR REPLACE
ALGORITHM=UNDEFINED
SQL SECURITY INVOKER
VIEW customer_sales_summary AS
SELECT c.customer_id,
       c.customer_name,
       c.city,
       COUNT(DISTINCT o.order_id) AS orders,
       SUM(i.quantity * i.unit_price) AS total_revenue
FROM customers c
JOIN sales_orders o ON o.customer_id = c.customer_id
JOIN sales_order_items i ON i.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name, c.city;