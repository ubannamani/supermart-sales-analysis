# SuperMart Sales Performance Analysis

SQL analysis of six months of retail sales (January to June 2024), looking at which regions, products, sales reps and countries bring in profit, not only revenue.

SuperMart is a fictional retailer and the data is a practice dataset, which is not included here.

## Results

| Measure | Value |
| --- | --- |
| Orders | 200 |
| Revenue after discounts | £738,713 |
| Estimated profit | £140,675 |
| Profit margin | 19.0% |
| Average order value | £3,694 |

## Dashboard

The charts were built in Data Studio and presented in Canva.

### Product categories
![Profit and revenue by product category](images/category_performance.png)

Revenue in this chart is before discounts.

### Regions
![Revenue and profit by region, with observations and recommendations](images/regional_performance.png)

### Sales reps
![Revenue and profit by sales rep](images/sales_rep_performance.png)

### Months
![Monthly revenue and profit, January to June 2024](images/monthly_performance.png)

## Key findings

- **Electronics makes little profit.** It brings in 20% of revenue but only 6% of profit, with a 5.8% margin. All 11 loss-making orders are Electronics.
- **Furniture has the best margin** at 26.3%. Stationery makes the most profit overall (£49,659).
- **East sells the most, North earns more per sale.** East leads on revenue (£208,932). North has the lowest revenue but the highest margin (20.9%).
- **Revenue rank and profit rank differ.** Sophie Turner is 2nd on revenue and 4th on profit. Tom Clark is 4th on revenue and 2nd on profit.
- **April was the most efficient month.** It was close to February's profit (£28,461 against £29,199) with £29,259 less revenue.

## Recommendations

1. Review pricing and limit discounts on Electronics.
2. Judge sales reps on profit as well as revenue.
3. Focus growth on Furniture and Stationery.
4. Test growth in France and Belgium, which have the highest margins but few orders (14 and 9).

## How it was done

1. **Clean** ([01_clean_data.sql](sql/01_clean_data.sql)): removed 10 duplicate orders from 210 rows, trimmed spaces, fixed category names and filled 22 blank discounts with 0.
2. **Model** ([02_build_star_schema.sql](sql/02_build_star_schema.sql)): built a star schema with one fact table and three dimension tables.
3. **Analyse** ([03_analysis.sql](sql/03_analysis.sql)): answered seven business questions using joins, CTEs and window functions (`ROW_NUMBER`, `RANK`, `LAG`).

## Limits

- The data has no costs. Profit is estimated using an assumed margin for each category: Electronics 15%, Office Supplies 25%, Stationery 30%, Furniture 35%.
- With 200 orders, results for single countries are based on small numbers.

## Data needed to run it

The SQL expects a BigQuery table called `supermart.sales_raw` with these columns: `order_id`, `order_date`, `region`, `country`, `sales_rep`, `category`, `product`, `quantity`, `unit_price`, `discount` (as a percentage, such as 15). Run the three SQL files in order.

## Tools

SQL, Google BigQuery, Google Sheets, Data Studio (formerly Looker Studio), Canva
