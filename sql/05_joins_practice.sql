-- =====================================================
-- Project : Superstore Sales Analysis (MySQL + Tableau)
-- File    : 05_joins_practice.sql
-- Goal    : Practice JOINs on the split tables
--           (customers, products, orders, order_items)
-- Check   : every query's total sales must add up to 2297200.86
-- =====================================================

USE retail_sales_project;

-- -----------------------------------------------------
-- 1. Sales and profit by customer segment
-- Path: order_items -> orders -> customers
-- -----------------------------------------------------
SELECT c.segment,
       ROUND(SUM(oi.sales), 2)  AS total_sales,
       ROUND(SUM(oi.profit), 2) AS total_profit,
       ROUND(SUM(oi.profit) / SUM(oi.sales) * 100, 2) AS profit_margin_pct
FROM order_items oi
JOIN orders    o ON oi.order_id    = o.order_id
JOIN customers c ON o.customer_id  = c.customer_id
GROUP BY c.segment
ORDER BY total_profit DESC;

-- -----------------------------------------------------
-- 2. Profit by sub-category (with average discount)
-- Path: order_items -> products
-- -----------------------------------------------------
SELECT p.category,
       p.sub_category,
       ROUND(SUM(oi.sales), 2)    AS total_sales,
       ROUND(SUM(oi.profit), 2)   AS total_profit,
       ROUND(AVG(oi.discount), 2) AS avg_discount
FROM order_items oi
JOIN products p ON oi.product_key = p.product_key
GROUP BY p.category, p.sub_category
ORDER BY total_profit ASC;

-- -----------------------------------------------------
-- 3. Sales and profit by region
-- Path: order_items -> orders
-- -----------------------------------------------------
SELECT o.region,
       ROUND(SUM(oi.sales), 2)  AS total_sales,
       ROUND(SUM(oi.profit), 2) AS total_profit,
       ROUND(SUM(oi.profit) / SUM(oi.sales) * 100, 2) AS profit_margin_pct
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
GROUP BY o.region
ORDER BY total_profit DESC;

-- -----------------------------------------------------
-- BONUS: Furniture lead - which furniture sub-categories lose money?
-- -----------------------------------------------------
SELECT p.sub_category,
       ROUND(SUM(oi.sales), 2)    AS total_sales,
       ROUND(SUM(oi.profit), 2)   AS total_profit,
       ROUND(AVG(oi.discount), 2) AS avg_discount
FROM order_items oi
JOIN products p ON oi.product_key = p.product_key
WHERE p.category = 'Furniture'
GROUP BY p.sub_category
ORDER BY total_profit ASC;
