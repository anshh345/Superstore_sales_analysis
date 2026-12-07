-- =====================================================
-- Project : Superstore Sales Analysis (MySQL + Tableau)
-- File    : 06_discount_analysis.sql
-- Goal    : Test whether discounts explain the low profit
--           (Furniture margin 2.49%, Central region margin 7.92%)
-- =====================================================

USE retail_sales_project;

-- -----------------------------------------------------
-- 1. Profit by discount band (all products)
-- Result: margin falls as the discount rises.
--   no discount   4798 items  profit  320,987.60  margin  29.51%
--   up to 20%     3803 items  profit  100,785.47  margin  11.91%
--   21 to 40%      460 items  profit  -35,817.47  margin -15.30%
--   over 40%       933 items  profit  -99,558.59  margin -77.40%
-- -----------------------------------------------------
SELECT CASE WHEN oi.discount = 0    THEN '1 - no discount'
            WHEN oi.discount <= 0.2 THEN '2 - up to 20%'
            WHEN oi.discount <= 0.4 THEN '3 - 21 to 40%'
            ELSE                         '4 - over 40%'
       END AS discount_band,
       COUNT(*)                                       AS line_items,
       ROUND(SUM(oi.sales), 2)                        AS total_sales,
       ROUND(SUM(oi.profit), 2)                       AS total_profit,
       ROUND(SUM(oi.profit) / SUM(oi.sales) * 100, 2) AS margin_pct
FROM order_items oi
GROUP BY discount_band
ORDER BY discount_band;

-- -----------------------------------------------------
-- 2. Same bands for Tables only (the biggest loss-maker)
-- Result: Tables earn 13,276 with no discount, but lose 30,698
--   in the two bands above 20%.
-- -----------------------------------------------------
SELECT CASE WHEN oi.discount = 0    THEN '1 - no discount'
            WHEN oi.discount <= 0.2 THEN '2 - up to 20%'
            WHEN oi.discount <= 0.4 THEN '3 - 21 to 40%'
            ELSE                         '4 - over 40%'
       END AS discount_band,
       COUNT(*)                 AS line_items,
       ROUND(SUM(oi.profit), 2) AS total_profit
FROM order_items oi
JOIN products p ON oi.product_key = p.product_key
WHERE p.sub_category = 'Tables'
GROUP BY discount_band
ORDER BY discount_band;

-- -----------------------------------------------------
-- 3. Exact discount levels: where does profit turn negative?
-- Bands hide the detail, so look at each discount value.
-- -----------------------------------------------------
SELECT oi.discount,
       COUNT(*)                                       AS line_items,
       ROUND(SUM(oi.sales), 2)                        AS total_sales,
       ROUND(SUM(oi.profit), 2)                       AS total_profit,
       ROUND(SUM(oi.profit) / SUM(oi.sales) * 100, 2) AS margin_pct
FROM order_items oi
GROUP BY oi.discount
ORDER BY oi.discount;

-- -----------------------------------------------------
-- 4. Is Central's low margin caused by heavy discounting?
-- Compare the share of line items discounted over 20% by region.
-- -----------------------------------------------------
SELECT o.region,
       COUNT(*)                                          AS line_items,
       ROUND(100 * SUM(oi.discount > 0.2) / COUNT(*), 1) AS pct_items_over_20_discount,
       ROUND(AVG(oi.discount), 3)                        AS avg_discount,
       ROUND(SUM(oi.profit), 2)                          AS total_profit,
       ROUND(SUM(oi.profit) / SUM(oi.sales) * 100, 2)    AS margin_pct
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
GROUP BY o.region
ORDER BY pct_items_over_20_discount DESC;


SELECT p.sub_category,
       COUNT(*)                 AS line_items,
       ROUND(SUM(oi.sales), 2)  AS total_sales,
       ROUND(SUM(oi.profit), 2) AS total_profit
FROM order_items oi
JOIN products p ON oi.product_key = p.product_key
WHERE oi.discount >= 0.7
GROUP BY p.sub_category
ORDER BY total_profit ASC;
