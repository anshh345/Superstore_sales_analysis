# Superstore Sales Analysis (MySQL + Tableau)

## Objective
Find out which products, regions and customer segments drive profit in a
retail business, and where it loses money.

## Dataset
Sample Superstore dataset (Kaggle): 9,994 order line items, 5,009 orders,
793 customers, 2014-2017. Total sales $2,297,200.86, total profit $286,397.02
(12.5% margin).

## Tools
MySQL (Workbench), Tableau

## Dashboard
![Profit dashboard](tableau/dashboard_profit_problem.png)

The packaged workbook is in `tableau/superstore_dashboard.twbx`.

## Key findings
1. **Furniture is the weak category.** Its margin is 2.49%, against 17.40%
   for Technology and 17.04% for Office Supplies.
2. **Two sub-categories cause it.** Tables lose $17.7k and Bookcases lose
   $3.5k. Without them, Furniture's margin would be about 9.4%.
3. **Discounts above 20% lose money.** Margin is 29.5% with no discount,
   11.9% up to 20%, -15.3% for 21-40% and -77.4% above 40%.
4. **A small share of sales causes a large loss.** The 1,393 line items
   discounted above 20% (14% of rows) lost $135k in total.
5. **Tables lose money because of discounts.** 55% of Tables line items
   were discounted above 20%. Tables earn $13.3k with no discount, and
   all of their loss comes from the heavily discounted items.
6. **Deep discounts (70% and above) happen in only four sub-categories:**
   Binders, Machines, Appliances and Bookcases. These 718 line items
   lost $70.6k. Binders is profitable overall (+$30.2k), but its 613
   deep-discount items lose $38.5k.
7. **Regions:** West has the best margin (14.94%) and Central the lowest
   (7.92%).
   8. **Growth:** sales rose from $484k (2014) to $733k (2017), up 51%, and
   profit from $49.5k to $93.4k, up 89%. Year-over-year sales growth was
   -2.8% in 2015, +29.5% in 2016 and +20.4% in 2017.
9. **Seasonality:** September, November and December are the three biggest
   months every year. Only 2 of 48 months lost money (July 2014, January 2015).
10. **Concentration:** one product, the Canon imageCLASS 2200 Advanced
    Copier, earned $25.2k, about 8.8% of total profit.
11. **Customers:** the top 10 customers (1.3% of 793) generate about 17.5%
    of profit.

## Recommendations
- Cap standard discounts at 20% and require approval above it.
- Review the 70%+ discounts on Binders, Machines and Appliances first.
- Reprice or stop discounting Tables and Bookcases.

The data has no cost column, so these show that heavy discounts and losses
go together, not that discounts alone cause them.

## Process
1. **Import and validate:** the first import lost 300 rows (9,694 vs 9,994).
   Found by comparing with the source file, and fixed with LOAD DATA.
2. **Clean:** dates converted from text to DATE, postal codes padded to
   5 digits, primary key added. No nulls, no failed dates, no orders
   shipped before they were placed.
3. **Data quality finding:** 32 product IDs each map to two different
   products, so I used a surrogate key (`product_key`) instead of merging.
4. **Model:** split into customers, products, orders and order_items,
   and checked that row counts and totals match the source.
5. **Analyze:** SQL (JOINs, GROUP BY, HAVING, CASE, CTEs, window functions).
6. **Visualize:** Tableau dashboard. Totals were reconciled against the
   SQL results.
7. **Export fix:** product names containing commas and quotes broke the CSV,
   so they were cleaned in the SQL view before exporting.

## Repository structure
- `sql/`: numbered SQL scripts, in the order they were run
- `Data/`: CSV used in Tableau
- `tableau/`: dashboard screenshot and packaged workbook
