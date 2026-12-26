-- 01. Clean the raw sales data
-- Raw table: supermart.sales_raw (210 rows)
-- Fixes: extra spaces, mixed upper/lower case, missing discounts, duplicate orders

CREATE OR REPLACE TABLE supermart.sales_clean AS
WITH tidy AS (
  SELECT
    TRIM(order_id)                            AS order_id,
    CAST(order_date AS DATE)                  AS order_date,
    TRIM(region)                              AS region,
    TRIM(country)                             AS country,
    TRIM(sales_rep)                           AS sales_rep,
    CASE LOWER(TRIM(category))
      WHEN 'electronics'     THEN 'Electronics'
      WHEN 'furniture'       THEN 'Furniture'
      WHEN 'office supplies' THEN 'Office Supplies'
      WHEN 'stationery'      THEN 'Stationery'
    END                                       AS category,
    TRIM(product)                             AS product,
    quantity,
    unit_price,
    COALESCE(discount, 0) / 100               AS discount_rate  -- blank = no discount
  FROM supermart.sales_raw
),
numbered AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_date) AS copy_number
  FROM tidy
)
SELECT
  order_id, order_date, region, country, sales_rep,
  category, product, quantity, unit_price, discount_rate
FROM numbered
WHERE copy_number = 1;
