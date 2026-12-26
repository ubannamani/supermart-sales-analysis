-- 03. Business questions (January to June 2024)

-- Q1. Overall performance
SELECT
  COUNT(*)                                      AS orders,
  ROUND(SUM(revenue), 2)                        AS revenue,
  ROUND(SUM(profit), 2)                         AS profit,
  ROUND(100 * SUM(profit) / SUM(revenue), 1)    AS profit_margin_pct,
  ROUND(SUM(revenue) / COUNT(*), 2)             AS average_order_value
FROM supermart.fact_sales;

-- Q2. Which regions earn the most, and which are most profitable?
SELECT
  l.region,
  ROUND(SUM(f.revenue), 2)                      AS revenue,
  ROUND(SUM(f.profit), 2)                       AS profit,
  ROUND(100 * SUM(f.profit) / SUM(f.revenue), 1) AS profit_margin_pct
FROM supermart.fact_sales AS f
JOIN supermart.dim_location AS l ON f.location_id = l.location_id
GROUP BY l.region
ORDER BY revenue DESC;

-- Q3. Which product categories drive profit?
SELECT
  p.category,
  ROUND(SUM(f.revenue), 2)                      AS revenue,
  ROUND(SUM(f.profit), 2)                       AS profit,
  ROUND(100 * SUM(f.profit) / SUM(f.revenue), 1) AS profit_margin_pct
FROM supermart.fact_sales AS f
JOIN supermart.dim_product AS p ON f.product_id = p.product_id
GROUP BY p.category
ORDER BY profit DESC;

-- Q4. Do sales reps rank differently on revenue and profit?
WITH rep_totals AS (
  SELECT
    r.sales_rep,
    SUM(f.revenue)             AS revenue,
    SUM(f.profit)              AS profit,
    AVG(f.discount_rate) * 100 AS average_discount_pct
  FROM supermart.fact_sales AS f
  JOIN supermart.dim_sales_rep AS r ON f.sales_rep_id = r.sales_rep_id
  GROUP BY r.sales_rep
)
SELECT
  sales_rep,
  ROUND(revenue, 2)                      AS revenue,
  ROUND(profit, 2)                       AS profit,
  ROUND(average_discount_pct, 1)         AS average_discount_pct,
  RANK() OVER (ORDER BY revenue DESC)    AS revenue_rank,
  RANK() OVER (ORDER BY profit DESC)     AS profit_rank
FROM rep_totals
ORDER BY profit_rank;

-- Q5. How do revenue and profit change month by month?
WITH monthly AS (
  SELECT
    EXTRACT(MONTH FROM order_date) AS month_number,
    SUM(revenue)                   AS revenue,
    SUM(profit)                    AS profit
  FROM supermart.fact_sales
  GROUP BY EXTRACT(MONTH FROM order_date)
)
SELECT
  month_number,
  ROUND(revenue, 2)                                              AS revenue,
  ROUND(profit, 2)                                               AS profit,
  ROUND(revenue - LAG(revenue) OVER (ORDER BY month_number), 2)  AS revenue_change
FROM monthly
ORDER BY month_number;

-- Q6. Which countries have the best margins?
SELECT
  l.country,
  COUNT(*)                                      AS orders,
  ROUND(SUM(f.revenue), 2)                      AS revenue,
  ROUND(SUM(f.profit), 2)                       AS profit,
  ROUND(100 * SUM(f.profit) / SUM(f.revenue), 1) AS profit_margin_pct
FROM supermart.fact_sales AS f
JOIN supermart.dim_location AS l ON f.location_id = l.location_id
GROUP BY l.country
ORDER BY profit_margin_pct DESC;

-- Q7. Which orders lost money because of the discount?
SELECT
  p.category,
  COUNT(*)                  AS loss_making_orders,
  ROUND(SUM(f.profit), 2)   AS total_loss
FROM supermart.fact_sales AS f
JOIN supermart.dim_product AS p ON f.product_id = p.product_id
WHERE f.profit < -0.005
GROUP BY p.category;
