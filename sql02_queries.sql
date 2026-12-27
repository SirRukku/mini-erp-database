-- =====================================================================
-- Mini ERP Database - Analysis Queries
-- File:     sql02_queries.sql (currently stored in the project root)
-- Database: mini_erp (MySQL 8.0)
-- Requires: a mini_erp schema with the current tables and view.
-- Read-only reports: all reporting queries are SELECT statements.
-- USE mini_erp selects the database used by these queries.
--
-- Conventions used in this file
--   * Customers, products, and vendors are grouped by ID (unique),
--     with the name shown alongside it.
--   * Order lines are counted with COUNT(DISTINCT order_id) so that
--     joining to order items does not inflate order counts.
--   * Purchase costs use RECEIVED purchase orders only; pending orders
--     are not real costs yet.
--   * "Estimated gross margin" is NOT accounting profit. It only
--     subtracts the average received purchase cost of the goods sold.
--
-- Historical sample-data reference totals from an earlier test run.
-- Not independently reverified against the current inspected baseline.
--   Total sales revenue ......... 66,425
--   Number of sales orders ...... 15 (30 order lines)
-- =====================================================================

USE mini_erp;


-- ---------------------------------------------------------------------
-- Query 1: Top Customers by Revenue
-- Business question: Which customers generate the most revenue, and
-- how many orders did each place?
-- ---------------------------------------------------------------------
SELECT c.customer_id,
       c.customer_name,
       COUNT(DISTINCT o.order_id)        AS orders,
       SUM(i.quantity * i.unit_price)    AS total_revenue
FROM customers c
JOIN sales_orders o       ON o.customer_id = c.customer_id
JOIN sales_order_items i  ON i.order_id    = o.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_revenue DESC;


-- ---------------------------------------------------------------------
-- Query 2: Best-Selling Products by Units and Revenue
-- Business question: Which products sell the most units, and which
-- bring in the most money? (The two rankings can differ.)
-- Results are currently ordered by units_sold only, not by revenue.
-- ---------------------------------------------------------------------
SELECT p.product_id,
       p.product_name,
       SUM(i.quantity)                   AS units_sold,
       SUM(i.quantity * i.unit_price)    AS revenue
FROM products p
JOIN sales_order_items i ON i.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY units_sold DESC;


-- ---------------------------------------------------------------------
-- Query 3: Reorder Report with Shortfall
-- Business question: Which products are below their reorder level,
-- how far below, and which vendor should we order from?
-- Products without a vendor are also shown; vendor_name will be NULL.
-- ---------------------------------------------------------------------
SELECT p.product_id,
       p.product_name,
       p.stock_qty,
       p.reorder_level,
       p.reorder_level - p.stock_qty     AS shortfall,
       v.vendor_name
FROM products p
LEFT JOIN vendors v ON v.vendor_id = p.vendor_id
WHERE p.stock_qty < p.reorder_level
ORDER BY shortfall DESC;


-- ---------------------------------------------------------------------
-- Query 4: Monthly Sales with Order Counts
-- Business question: How do sales and order volume change month by
-- month?
-- ---------------------------------------------------------------------
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
       COUNT(DISTINCT o.order_id)         AS orders,
       SUM(i.quantity * i.unit_price)     AS monthly_sales
FROM sales_orders o
JOIN sales_order_items i ON i.order_id = o.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;


-- ---------------------------------------------------------------------
-- Query 5: Purchases by Vendor
-- Business question: How many purchase orders did we place with each
-- vendor, and how much did we commit to spend?
-- Note: total_order_value includes pending purchase orders; it is not
-- limited to purchases already received or paid.
-- ---------------------------------------------------------------------
SELECT v.vendor_id,
       v.vendor_name,
       COUNT(po.po_id)                    AS orders_placed,
       SUM(po.order_total)                AS total_order_value
FROM vendors v
JOIN (
    SELECT h.po_id,
           h.vendor_id,
           SUM(i.quantity * i.unit_cost) AS order_total
    FROM purchase_order_headers h
    JOIN purchase_order_items i ON i.po_id = h.po_id
    GROUP BY h.po_id, h.vendor_id
) po ON po.vendor_id = v.vendor_id
GROUP BY v.vendor_id, v.vendor_name
ORDER BY total_order_value DESC;


-- ---------------------------------------------------------------------
-- Query 6: Full Sales Order Details (Four-Table Join)
-- Business question: What exactly was sold on each order - to whom,
-- on what date, which products, and what was each line worth?
-- ---------------------------------------------------------------------
SELECT o.order_id,
       o.order_date,
       c.customer_name,
       p.product_name,
       i.quantity,
       i.quantity * i.unit_price          AS line_total
FROM sales_orders o
JOIN customers c          ON c.customer_id = o.customer_id
JOIN sales_order_items i  ON i.order_id    = o.order_id
JOIN products p           ON p.product_id  = i.product_id
ORDER BY o.order_id, p.product_name;


-- ---------------------------------------------------------------------
-- Query 7a: Estimated Gross Margin per Product
-- Business question: Which products earn the most margin over their
-- average received purchase cost?
-- Notes:
--   * Average cost is calculated in a subquery first, so a product with
--     several purchase orders cannot double-count sales lines.
--   * LEFT JOIN keeps products with no received cost; they show NULL
--     cost and margin and are flagged in cost_status.
--   * Average cost uses purchase order items whose header status is
--     Received. This is not confirmed historical inventory cost or
--     independent proof that goods were actually received.
--   * This is an ESTIMATE, not accounting profit.
-- ---------------------------------------------------------------------
SELECT p.product_id,
       p.product_name,
       SUM(i.quantity)                                          AS units_sold,
       SUM(i.quantity * i.unit_price)                           AS revenue,
       ROUND(c.avg_cost, 2)                                     AS avg_received_cost,
       ROUND(SUM(i.quantity * c.avg_cost), 2)                   AS estimated_cost,
       ROUND(SUM(i.quantity * (i.unit_price - c.avg_cost)), 2)  AS estimated_gross_margin,
       CASE WHEN c.avg_cost IS NULL THEN 'No received cost'
            ELSE 'Cost available'
       END                                                      AS cost_status
FROM products p
JOIN sales_order_items i ON i.product_id = p.product_id
LEFT JOIN (
    SELECT i.product_id,
           SUM(i.quantity * i.unit_cost) / SUM(i.quantity) AS avg_cost
    FROM purchase_order_headers h
    JOIN purchase_order_items i ON i.po_id = h.po_id
    WHERE h.status = 'Received'
    GROUP BY i.product_id
) c ON c.product_id = p.product_id
GROUP BY p.product_id, p.product_name, c.avg_cost
ORDER BY estimated_gross_margin DESC;


-- ---------------------------------------------------------------------
-- Query 7b: Cost Coverage of the Margin Estimate
-- Measure the percentage of total sales revenue covered by received cost data
-- The average cost uses items whose PO header status is Received; this
-- does not prove actual receipt or establish historical inventory cost.
-- ---------------------------------------------------------------------
SELECT SUM(i.quantity * i.unit_price)                           AS total_revenue,
       SUM(CASE WHEN c.avg_cost IS NOT NULL
                THEN i.quantity * i.unit_price END)             AS revenue_with_cost,
       ROUND(SUM(CASE WHEN c.avg_cost IS NOT NULL
                      THEN i.quantity * i.unit_price END)
             / SUM(i.quantity * i.unit_price) * 100, 1)         AS cost_coverage_pct,
       ROUND(SUM(i.quantity * (i.unit_price - c.avg_cost)), 2)  AS estimated_gross_margin
FROM sales_order_items i
LEFT JOIN (
    SELECT i.product_id,
           SUM(i.quantity * i.unit_cost) / SUM(i.quantity) AS avg_cost
    FROM purchase_order_headers h
    JOIN purchase_order_items i ON i.po_id = h.po_id
    WHERE h.status = 'Received'
    GROUP BY i.product_id
) c ON c.product_id = i.product_id;


-- ---------------------------------------------------------------------
-- Query 8: Customer Sales Summary (View)
-- Business question: Can anyone get a per-customer sales summary
-- from the saved view without rewriting the query?
-- The view is created separately by create_customer_sales_summary_view.sql.
-- ---------------------------------------------------------------------
SELECT customer_id,
       customer_name,
       city,
       orders,
       total_revenue
FROM customer_sales_summary
ORDER BY total_revenue DESC;


-- ---------------------------------------------------------------------
-- Query 9: Average Order Value (AOV)
-- Business question: How much does a typical order bring in?
-- Note: order lines are first totalled per order (inner query), then
-- averaged. Averaging the lines directly would give the average LINE
-- value, not the average ORDER value.
-- ---------------------------------------------------------------------
SELECT COUNT(*)                     AS orders,
       SUM(order_total)             AS total_sales,
       ROUND(AVG(order_total), 2)   AS avg_order_value,
       MIN(order_total)             AS smallest_order,
       MAX(order_total)             AS largest_order
FROM (
    SELECT o.order_id,
           SUM(i.quantity * i.unit_price) AS order_total
    FROM sales_orders o
    JOIN sales_order_items i ON i.order_id = o.order_id
    GROUP BY o.order_id
) AS order_totals;


-- ---------------------------------------------------------------------
-- Query 10: Sales by City
-- Business question: Where do our sales come from, and how dependent
-- are we on a few cities?
-- Note: city is a category, so grouping by it is correct here.
-- ---------------------------------------------------------------------
SELECT c.city,
       COUNT(DISTINCT c.customer_id)     AS customers,
       COUNT(DISTINCT o.order_id)        AS orders,
       SUM(i.quantity * i.unit_price)    AS sales,
       ROUND(SUM(i.quantity * i.unit_price)
             / SUM(SUM(i.quantity * i.unit_price)) OVER () * 100, 1) AS pct_of_total
FROM customers c
JOIN sales_orders o       ON o.customer_id = c.customer_id
JOIN sales_order_items i  ON i.order_id    = o.order_id
GROUP BY c.city
ORDER BY sales DESC;


-- ---------------------------------------------------------------------
-- Query 11: Sales by Product Category
-- Business question: Which product categories perform best by units
-- and by revenue?
-- ---------------------------------------------------------------------
SELECT p.category,
       COUNT(DISTINCT p.product_id)      AS products_sold,
       SUM(i.quantity)                   AS units_sold,
       SUM(i.quantity * i.unit_price)    AS revenue,
       ROUND(SUM(i.quantity * i.unit_price)
             / SUM(SUM(i.quantity * i.unit_price)) OVER () * 100, 1) AS pct_of_total
FROM products p
JOIN sales_order_items i ON i.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue DESC;


-- ---------------------------------------------------------------------
-- Query 12: Top 5 Customers by Revenue
-- Business question: Which customers matter most, and how dependent
-- are we on them?
-- Note: RANK() is calculated across ALL customers. Filtering to ranks
-- 1 through 5 includes all customers tied within the top five ranks.
-- ---------------------------------------------------------------------
SELECT revenue_rank,
       customer_id,
       customer_name,
       city,
       orders,
       revenue,
       pct_of_total
FROM (
    SELECT RANK() OVER (ORDER BY SUM(i.quantity * i.unit_price) DESC) AS revenue_rank,
       c.customer_id,
       c.customer_name,
       c.city,
       COUNT(DISTINCT o.order_id)        AS orders,
       SUM(i.quantity * i.unit_price)    AS revenue,
       ROUND(SUM(i.quantity * i.unit_price)
             / SUM(SUM(i.quantity * i.unit_price)) OVER () * 100, 1) AS pct_of_total
    FROM customers c
    JOIN sales_orders o       ON o.customer_id = c.customer_id
    JOIN sales_order_items i  ON i.order_id    = o.order_id
    GROUP BY c.customer_id, c.customer_name, c.city
) AS ranked_customers
WHERE revenue_rank <= 5
ORDER BY revenue_rank, revenue DESC, customer_id;


-- ---------------------------------------------------------------------
-- Query 13: Purchases vs. Sales per Product
-- Business question: For each product, how much money came in from
-- sales compared with how much was spent buying received stock?
-- Notes:
--   * Sales and purchases are totalled in separate subqueries first,
--     so joining them cannot multiply rows (no fan-out).
--   * LEFT JOIN + COALESCE keep products with no sales or purchases.
--   * revenue_minus_purchases is NOT profit: stock bought but not yet
--     sold is counted as a cost.
--   * A PO status of Received alone does not prove actual receipt or
--     its timing; this report uses that status as recorded.
-- ---------------------------------------------------------------------
SELECT p.product_id,
       p.product_name,
       COALESCE(s.units_sold, 0)       AS units_sold,
       COALESCE(s.revenue, 0)          AS sales_revenue,
       COALESCE(r.units_received, 0)   AS units_received,
       COALESCE(r.purchase_cost, 0)    AS purchase_cost,
       COALESCE(s.revenue, 0) - COALESCE(r.purchase_cost, 0) AS revenue_minus_purchases
FROM products p
LEFT JOIN (
    SELECT product_id,
           SUM(quantity)                  AS units_sold,
           SUM(quantity * unit_price)     AS revenue
    FROM sales_order_items
    GROUP BY product_id
) s ON s.product_id = p.product_id
LEFT JOIN (
    SELECT i.product_id,
           SUM(i.quantity)                AS units_received,
           SUM(i.quantity * i.unit_cost)  AS purchase_cost
    FROM purchase_order_headers h
    JOIN purchase_order_items i ON i.po_id = h.po_id
    WHERE h.status = 'Received'
    GROUP BY i.product_id
) r ON r.product_id = p.product_id
ORDER BY p.product_id;


-- ---------------------------------------------------------------------
-- Query 13b: Company-Wide Sales and Purchase Totals
-- Business question: In total, how much did we sell, and how much did
-- we buy (received vs. still pending)?
-- Expected: 66,425 sales / 78,650 received / 3,300 pending
-- ---------------------------------------------------------------------
SELECT (SELECT SUM(quantity * unit_price)
        FROM sales_order_items)                              AS total_sales,
       (SELECT SUM(i.quantity * i.unit_cost)
        FROM purchase_order_headers h
        JOIN purchase_order_items i ON i.po_id = h.po_id
        WHERE h.status = 'Received')                         AS received_purchases,
       (SELECT SUM(i.quantity * i.unit_cost)
        FROM purchase_order_headers h
        JOIN purchase_order_items i ON i.po_id = h.po_id
        WHERE h.status = 'Pending')                          AS pending_purchases;


-- ---------------------------------------------------------------------
-- Query 14: Stock Status Classification
-- Business question: Which products need ordering, and which are tying
-- up money in excess stock?
-- Rules (business assumptions, adjustable):
--   Low Stock    = stock below the reorder level
--   Overstock    = stock more than twice the reorder level
--   Normal Stock = everything in between
--   Unknown      = stock quantity or reorder level is NULL
-- ---------------------------------------------------------------------
SELECT p.product_id,
       p.product_name,
       p.stock_qty,
       p.reorder_level,
       ROUND(p.stock_qty / NULLIF(p.reorder_level, 0), 2) AS stock_ratio,
       CASE
           WHEN p.stock_qty IS NULL OR p.reorder_level IS NULL
               THEN 'Unknown'
           WHEN p.stock_qty < p.reorder_level
               THEN 'Low Stock'
           WHEN p.stock_qty > 2 * p.reorder_level
               THEN 'Overstock'
           ELSE 'Normal Stock'
       END AS stock_status
FROM products p
ORDER BY stock_ratio, p.product_id;