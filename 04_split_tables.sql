-- =====================================================
-- Project : Superstore Sales Analysis (MySQL + Tableau)
-- File    : 04_split_tables.sql
-- Goal    : Split clean_superstore into 4 related tables
--           (customers, products, orders, order_items)
--           so each fact is stored only once
-- =====================================================

USE retail_sales_project;

-- =====================================================
-- STEP A: SAFETY CHECKS (run first, each should return NO ROWS)
-- A split only works if each ID describes exactly one thing.
-- =====================================================

-- A1. Does any customer_id have more than one name or segment?
SELECT customer_id,
       COUNT(DISTINCT customer_name) AS names,
       COUNT(DISTINCT segment)       AS segments
FROM clean_superstore
GROUP BY customer_id
HAVING names > 1 OR segments > 1;

-- A2. Does any order have more than one customer, date, ship mode or location?
SELECT order_id,
       COUNT(DISTINCT customer_id) AS customers,
       COUNT(DISTINCT order_date)  AS dates,
       COUNT(DISTINCT ship_date)   AS ship_dates,
       COUNT(DISTINCT ship_mode)   AS modes,
       COUNT(DISTINCT CONCAT(city, state, postal_code)) AS locations
FROM clean_superstore
GROUP BY order_id
HAVING customers > 1 OR dates > 1 OR ship_dates > 1
    OR modes > 1 OR locations > 1;

-- A3. Known issue found earlier: 32 product_ids map to 2 different products.
--     They are different products, so we use a surrogate key (product_key).
SELECT product_id, COUNT(DISTINCT product_name) AS names
FROM clean_superstore
GROUP BY product_id
HAVING names > 1;

-- =====================================================
-- STEP B: CREATE TABLES (parents first, then children)
-- Drop in reverse order so the script can be re-run safely.
-- =====================================================
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;

-- Customers: one row per customer
CREATE TABLE customers (
    customer_id   VARCHAR(20)  PRIMARY KEY,
    customer_name VARCHAR(100),
    segment       VARCHAR(30)
);

-- Products: one row per product.
-- product_key is a SURROGATE KEY: our own unique number, because the
-- original product_id is reused by two different products in 32 cases.
CREATE TABLE products (
    product_key  INT AUTO_INCREMENT PRIMARY KEY,
    product_id   VARCHAR(30),
    product_name VARCHAR(255),
    category     VARCHAR(30),
    sub_category VARCHAR(30)
);

-- Orders: one row per order
CREATE TABLE orders (
    order_id    VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20),
    order_date  DATE,
    ship_date   DATE,
    ship_mode   VARCHAR(30),
    country     VARCHAR(50),
    city        VARCHAR(100),
    state       VARCHAR(100),
    postal_code VARCHAR(10),
    region      VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Order items: one row per product in an order (the line items)
CREATE TABLE order_items (
    row_id      INT PRIMARY KEY,
    order_id    VARCHAR(20),
    product_key INT,
    sales       DECIMAL(12,4),
    quantity    INT,
    discount    DECIMAL(5,2),
    profit      DECIMAL(12,4),
    FOREIGN KEY (order_id)    REFERENCES orders(order_id),
    FOREIGN KEY (product_key) REFERENCES products(product_key)
);

-- =====================================================
-- STEP C: FILL THE TABLES (parents first)
-- =====================================================
INSERT INTO customers (customer_id, customer_name, segment)
SELECT DISTINCT customer_id, customer_name, segment
FROM clean_superstore;

INSERT INTO products (product_id, product_name, category, sub_category)
SELECT DISTINCT product_id, product_name, category, sub_category
FROM clean_superstore;

INSERT INTO orders (order_id, customer_id, order_date, ship_date, ship_mode,
                    country, city, state, postal_code, region)
SELECT DISTINCT order_id, customer_id, order_date, ship_date, ship_mode,
                country, city, state, postal_code, region
FROM clean_superstore;

-- A JOIN finds the right product_key for each line item
INSERT INTO order_items (row_id, order_id, product_key, sales, quantity, discount, profit)
SELECT c.row_id, c.order_id, p.product_key,
       c.sales, c.quantity, c.discount, c.profit
FROM clean_superstore c
JOIN products p
  ON  c.product_id   = p.product_id
  AND c.product_name = p.product_name;

-- =====================================================
-- STEP D: VERIFY (nothing lost, nothing duplicated)
-- =====================================================

-- D1. order_items must have 9994 rows and the same totals as before
--     (sales about 2297200.86, profit about 286397.02)
SELECT COUNT(*)              AS item_rows,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM order_items;

-- D2. Distinct counts must match the source
SELECT
  (SELECT COUNT(DISTINCT customer_id) FROM clean_superstore) AS expected_customers,
  (SELECT COUNT(*) FROM customers)                           AS built_customers,
  (SELECT COUNT(DISTINCT order_id) FROM clean_superstore)    AS expected_orders,
  (SELECT COUNT(*) FROM orders)                              AS built_orders,
  (SELECT COUNT(DISTINCT product_id, product_name) FROM clean_superstore) AS expected_products,
  (SELECT COUNT(*) FROM products)                            AS built_products;

-- =====================================================
-- STEP E: YOUR FIRST JOIN - put the tables back together
-- Sales and profit by category, using joins.
-- The result must match your earlier category query.
-- =====================================================
SELECT p.category,
       ROUND(SUM(oi.sales), 2)  AS total_sales,
       ROUND(SUM(oi.profit), 2) AS total_profit,
       ROUND(SUM(oi.profit) / SUM(oi.sales) * 100, 2) AS profit_margin_pct
FROM order_items oi
JOIN products p ON oi.product_key = p.product_key
GROUP BY p.category
ORDER BY total_profit DESC;
