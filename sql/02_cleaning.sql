-- =====================================================
-- Project : Superstore Sales Analysis (MySQL + Tableau)
-- File    : 02_cleaning.sql
-- Goal    : Build a clean table from the raw data without
--           altering the original raw_superstore table
-- =====================================================

USE retail_sales_project;

-- 0. Check the date format first.
--    11/8/2016 means month/day/year (the code below works as written).
--    If dates look like 25/11/2016, change %m/%d/%Y to %d/%m/%Y.
SELECT order_date, ship_date FROM raw_superstore LIMIT 5;

-- 1. Create the clean table (safe to re-run)
DROP TABLE IF EXISTS clean_superstore;

CREATE TABLE clean_superstore AS
SELECT
    row_id,
    order_id,
    STR_TO_DATE(order_date, '%m/%d/%Y') AS order_date,
    STR_TO_DATE(ship_date,  '%m/%d/%Y') AS ship_date,
    ship_mode,
    customer_id,
    customer_name,
    segment,
    country,
    city,
    state,
    LPAD(postal_code, 5, '0')           AS postal_code,
    region,
    product_id,
    category,
    sub_category,
    product_name,
    sales,
    quantity,
    discount,
    profit
FROM raw_superstore;

ALTER TABLE clean_superstore ADD PRIMARY KEY (row_id);

-- =====================================================
-- VALIDATION: a cleaning step is not finished until checked
-- =====================================================

-- 2. Row counts must match (9994 and 9994)
SELECT (SELECT COUNT(*) FROM raw_superstore)   AS raw_rows,
       (SELECT COUNT(*) FROM clean_superstore) AS clean_rows;

-- 3. Dates that failed to convert (should be 0)
SELECT COUNT(*) AS failed_dates
FROM clean_superstore
WHERE order_date IS NULL OR ship_date IS NULL;

-- 4. Shipped before ordered (should be 0)
SELECT COUNT(*) AS ship_before_order
FROM clean_superstore
WHERE ship_date < order_date;

-- 5. Date range of the data
SELECT MIN(order_date) AS first_order,
       MAX(order_date) AS last_order
FROM clean_superstore;

-- 6. Duplicate rows (should return no rows)
SELECT order_id, product_id, quantity, sales, COUNT(*) AS cnt
FROM clean_superstore
GROUP BY order_id, product_id, quantity, sales
HAVING COUNT(*) > 1;

-- 7. Spot-check the new table
SELECT * FROM clean_superstore LIMIT 10;

-- =====================================================
-- First insight: profit margin by category
-- =====================================================
SELECT category,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(SUM(profit) / SUM(sales) * 100, 2) AS profit_margin_pct
FROM clean_superstore
GROUP BY category
ORDER BY total_profit DESC;
