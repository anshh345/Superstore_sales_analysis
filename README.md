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
- [ ] Business analysis queries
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
- Furniture has a profit margin of only 2.49%, compared with about 17% for
  Technology and Office Supplies. Reason still being investigated.

## Repository structure
- `sql/` contains all the SQL scripts, numbered in the order they were run.
