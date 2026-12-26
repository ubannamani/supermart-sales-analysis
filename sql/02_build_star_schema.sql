-- 02. Build a star schema: one fact table and three dimension tables

CREATE OR REPLACE TABLE supermart.dim_location AS
SELECT ROW_NUMBER() OVER (ORDER BY region, country) AS location_id, region, country
FROM (SELECT DISTINCT region, country FROM supermart.sales_clean) AS locations;

CREATE OR REPLACE TABLE supermart.dim_sales_rep AS
SELECT ROW_NUMBER() OVER (ORDER BY sales_rep) AS sales_rep_id, sales_rep
FROM (SELECT DISTINCT sales_rep FROM supermart.sales_clean) AS reps;

-- The dataset has no cost column, so cost is estimated from an assumed
-- standard margin per category, applied to the price before discount.
CREATE OR REPLACE TABLE supermart.dim_product AS
SELECT
  ROW_NUMBER() OVER (ORDER BY category, product) AS product_id,
  category,
  product,
  CASE category
    WHEN 'Electronics'     THEN 0.15
    WHEN 'Office Supplies' THEN 0.25
    WHEN 'Stationery'      THEN 0.30
    WHEN 'Furniture'       THEN 0.35
  END AS standard_margin
FROM (SELECT DISTINCT category, product FROM supermart.sales_clean) AS products;

CREATE OR REPLACE TABLE supermart.fact_sales AS
SELECT
  s.order_id,
  s.order_date,
  l.location_id,
  r.sales_rep_id,
  p.product_id,
  s.quantity,
  s.unit_price,
  s.discount_rate,
  s.quantity * s.unit_price                              AS gross_revenue,
  s.quantity * s.unit_price * (1 - s.discount_rate)      AS revenue,
  s.quantity * s.unit_price * (1 - p.standard_margin)    AS estimated_cost,
  s.quantity * s.unit_price * (1 - s.discount_rate)
    - s.quantity * s.unit_price * (1 - p.standard_margin) AS profit
FROM supermart.sales_clean AS s
JOIN supermart.dim_location  AS l ON s.region = l.region AND s.country = l.country
JOIN supermart.dim_sales_rep AS r ON s.sales_rep = r.sales_rep
JOIN supermart.dim_product   AS p ON s.category = p.category AND s.product = p.product;
