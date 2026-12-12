-- =====================================================
-- Project : Superstore Sales Analysis (MySQL + Tableau)
-- File    : 07_tableau_export_and_trends.sql
-- Goal    : 1) Build one flat view for Tableau
--           2) Trend, ranking and customer queries for the dashboard
-- =====================================================

USE retail_sales_project;

-- -----------------------------------------------------
-- 1. Flat view: all 4 tables joined back into one (for Tableau)
-- Export this to CSV: run  SELECT * FROM vw_superstore;
-- then in the result grid click Export and choose CSV.
-- Check: 9994 rows, sales 2297200.86, profit 286397.02
-- -----------------------------------------------------
CREATE OR REPLACE VIEW vw_superstore AS
SELECT oi.row_id,
       o.order_id,
       o.order_date,
       o.ship_date,
       DATEDIFF(o.ship_date, o.order_date) AS ship_days,
       o.ship_mode,
       c.customer_id,
       c.customer_name,
       c.segment,
       o.country,
       o.city,
       o.state,
       o.postal_code,
       o.region,
       p.product_id,
       REPLACE(REPLACE(p.product_name, '"', ''), ',', ' ') AS product_name,
       p.category,
       p.sub_category,
       oi.sales,
       oi.quantity,
       oi.discount,
       oi.profit,
       CASE WHEN oi.discount = 0    THEN '1 - No discount'
            WHEN oi.discount <= 0.2 THEN '2 - Up to 20%'
            WHEN oi.discount <= 0.4 THEN '3 - 21 to 40%'
            ELSE                         '4 - Over 40%'
       END AS discount_band
FROM order_items oi
JOIN orders    o ON oi.order_id    = o.order_id
JOIN customers c ON o.customer_id  = c.customer_id
JOIN products  p ON oi.product_key = p.product_key;

-- Verify the view
SELECT COUNT(*)              AS total_rows,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM vw_superstore;

-- -----------------------------------------------------
-- 2. Year-over-year growth (first window function: LAG)
-- LAG looks at the previous row, so we can compare each year to the last.
-- -----------------------------------------------------
WITH yearly AS (
    SELECT YEAR(order_date)       AS yr,
           SUM(sales)             AS sales,
           SUM(profit)            AS profit
    FROM vw_superstore
    GROUP BY YEAR(order_date)
)
SELECT yr,
       ROUND(sales, 2)  AS total_sales,
       ROUND(profit, 2) AS total_profit,
       ROUND((sales - LAG(sales) OVER (ORDER BY yr))
             / LAG(sales) OVER (ORDER BY yr) * 100, 1) AS sales_growth_pct
FROM yearly
ORDER BY yr;

-- -----------------------------------------------------
-- 3. Monthly sales and profit trend
-- -----------------------------------------------------
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       ROUND(SUM(sales), 2)             AS total_sales,
       ROUND(SUM(profit), 2)            AS total_profit
FROM vw_superstore
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;

-- -----------------------------------------------------
-- 4. Top 3 products by profit inside each category (RANK + PARTITION BY)
-- -----------------------------------------------------
WITH product_profit AS (
    SELECT category,
           product_name,
           ROUND(SUM(profit), 2) AS total_profit
    FROM vw_superstore
    GROUP BY category, product_name
),
ranked AS (
    SELECT category,
           product_name,
           total_profit,
           RANK() OVER (PARTITION BY category ORDER BY total_profit DESC) AS rnk
    FROM product_profit
)
SELECT category, rnk, product_name, total_profit
FROM ranked
WHERE rnk <= 3
ORDER BY category, rnk;

-- -----------------------------------------------------
-- 5. Top 10 customers by profit
-- -----------------------------------------------------
SELECT customer_name,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(sales), 2)     AS total_sales,
       ROUND(SUM(profit), 2)    AS total_profit
FROM vw_superstore
GROUP BY customer_name
ORDER BY total_profit DESC
LIMIT 10;

-- -----------------------------------------------------
-- 6. Shipping mode performance
-- -----------------------------------------------------
SELECT ship_mode,
       COUNT(DISTINCT order_id)    AS orders,
       ROUND(AVG(ship_days), 1)    AS avg_days_to_ship
FROM vw_superstore
GROUP BY ship_mode
ORDER BY avg_days_to_ship;
