# Superstore Sales Analysis (MySQL + Tableau)

## Objective
Analyze retail sales data to find which categories, regions and
customer segments drive profit, and where the business loses money.

## Dataset
Sample Superstore dataset (Kaggle): 9,994 order line items, 5,009 orders,
793 customers, 2014-2017. Total sales 2,297,200.86, total profit 286,397.02.

## Tools
MySQL Workbench, Tableau

## Project status
- [x] Data imported into MySQL
- [x] SQL basics and exploration
- [x] Data cleaning
- [x] Splitting data into related tables
- [x] Business analysis queries
- [ ] Tableau dashboard
- [ ] Key insights

## Data preparation
- **Import validation:** the first import lost 300 rows (9,694 vs 9,994).
  Found by comparing the row count with the source CSV, and fixed by
  reloading with LOAD DATA.
- **Cleaning:** dates converted from text to DATE, postal codes padded to
  5 digits, primary key added. Checked: no failed dates, no orders shipped
  before they were placed, no nulls.
- **Data quality finding:** 32 product IDs each map to two different
  products. Used a surrogate key (`product_key`) instead of merging them.
- **Modeling:** split into customers, products, orders and order_items.
  Verified row counts and totals against the source.

## Key findings so far
- Furniture's 2.49% margin is driven by Tables (-17.7k) and Bookcases (-3.5k).
- Discounts are the main pattern: margin is 29.5% with no discount but
  negative above 20% (-15% for 21-40%, -77% above 40%).
- The 1,393 line items discounted above 20% (14% of rows) lost 135k in total.
- 55% of Tables line items were discounted above 20%, and all of the
  Tables loss comes from them.
- Profit turns negative once the discount goes above 20%. Every discount
  level up to 20% is profitable; all levels from 30% to 80% lose money.
- Discounts of 70% and 80% affect 7% of line items but account for 52%
  of all losses from discounts above 20% (about 70.6k).
- Suggested action: cap standard discounts at 20% and require approval
  for anything above it.
  - Only four sub-categories use discounts of 70% or more: Binders, Machines,
  Appliances and Bookcases. These 718 line items (7% of rows) lost 70.6k.
- Binders is profitable overall (+30.2k), but its 613 deep-discount line
  items lose 38.5k. A high average discount hid this split.
- Machines: 23 line items at 70%+ off lost 19.6k, more than their sales.
- `sql/` contains all the SQL scripts, numbered in the order they were run.
