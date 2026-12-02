with full_revenue_years as (
select extract(year from fs.date)::int as year,
      sum(fs.real_revenue_czk) as revenue
from analytics.fact_sales fs
group by year
HAVING COUNT(DISTINCT EXTRACT(MONTH FROM fs.date)) = 12),

with_prev as (
    select year,
           revenue,
    lag(revenue) over (ORDER BY year) as prev_revenue
    from full_revenue_years
)

SELECT
    year,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        ((revenue - prev_revenue) * 100.0 / NULLIF(prev_revenue, 0)),
        2
    ) AS yoy_growth_pct
FROM with_prev
ORDER BY
    year;
-- Years with the full months per warehouse. YoY growth included. Shows a rise in revenue by year
-- 2022 - 3926568095.45 - 29.54
-- 2023 - 4864092548.25 - 23.88


WITH full_years AS (
    SELECT
        fs.warehouse,
        EXTRACT(YEAR FROM fs.date) AS year,
        SUM(fs.real_revenue_czk) AS revenue
    FROM analytics.fact_sales AS fs
    GROUP BY
        fs.warehouse,
        EXTRACT(YEAR FROM fs.date)
    HAVING COUNT(DISTINCT EXTRACT(MONTH FROM fs.date)) = 12
),
with_prev AS (
    SELECT
        warehouse,
        year,
        revenue,
        LAG(revenue) OVER (
            PARTITION BY warehouse
            ORDER BY year
        ) AS prev_revenue
    FROM full_years
)
SELECT
    warehouse,
    year,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        ((revenue - prev_revenue) * 100.0 / NULLIF(prev_revenue, 0)),
        2
    ) AS yoy_growth_pct
FROM with_prev
ORDER BY
    warehouse,
    year;
-- Summary: YoY for each warehouse and year, revenue increases (includes only years with full 12 months, others are avoided).
-- Frankfurt_1 warehouse leaves without any YoY comparison due to an absence of January in 2022 - it will be calculated separately with help of 'Like for Like'
-- Munich_1 warehouse shows skyrocket increase in revenue 2023 comparing with 2022 revenue (49.99 %)

WITH monthly_revenue AS (
    SELECT
        EXTRACT(YEAR FROM fs.date)AS year,
        EXTRACT(MONTH FROM fs.date) AS month,
        SUM(fs.real_revenue_czk) AS revenue
    FROM analytics.fact_sales AS fs
    WHERE fs.warehouse = 'Frankfurt_1'
    GROUP BY year, month
)
SELECT
    curr.year AS curr_year,
    prev.year AS prev_year,
    curr.month,
    ROUND(curr.revenue, 2) AS curr_revenue,
    ROUND(prev.revenue,2) AS prev_revenue,
    ROUND(
        ((curr.revenue - prev.revenue) * 100.0 / NULLIF(prev.revenue, 0)),
        2
    ) AS yoy_growth_pct
FROM monthly_revenue AS curr
INNER JOIN monthly_revenue AS prev
    ON curr.month = prev.month
    AND curr.year = prev.year + 1
ORDER BY curr.year, curr.month;

-- Summary: A monthly Like-for-Like (LFL) analysis of Frankfurt_1 removes distortions from its December 2021 launch,
-- missing January 2022 data, and the incomplete 2024 calendar year,
-- revealing a clear transition from rapid expansion to a revenue plateau
-- last year contains only half of months in a year, so it drops to -93.55% YoY

WITH monthly_revenue AS (
    SELECT
        EXTRACT(YEAR FROM fs.date)::int AS year,
        EXTRACT(MONTH FROM fs.date)::int AS month,
        SUM(fs.real_revenue_czk) AS revenue
    FROM analytics.fact_sales AS fs
    WHERE fs.warehouse = 'Frankfurt_1'
    GROUP BY 1, 2
)
SELECT
    prev.year || ' -> ' || curr.year AS period,
    prev.month,
    ROUND(prev.revenue::numeric, 2) AS prev_lfl_revenue,
    ROUND(curr.revenue::numeric, 2) AS curr_lfl_revenue,
    ROUND(
        ((curr.revenue - prev.revenue) * 100.0 / NULLIF(prev.revenue, 0))::numeric,
        2
    ) AS lfl_yoy_growth_pct
FROM monthly_revenue AS curr
INNER JOIN monthly_revenue AS prev
    ON curr.month = prev.month
    AND curr.year = prev.year + 1
ORDER BY curr.year, prev.month;

-- 'Like for Like' for Frankfurt warehouse
-- for each year it lacks some months, even though it showed the same transition from rapid expansion to a revenue plateau
-- 216004.57, 402.05, 119.15, 79.63, 64.37, 41.63, 30.37, 34.98, 30.08, 24.87, 24.46, 18.09, 12.78, 10.55, -1.81, 1.42, 0.75

WITH full_years AS (
    SELECT
        fs.warehouse,
        EXTRACT(YEAR FROM fs.date)::int AS year,
        SUM(fs.real_revenue_czk) AS revenue
    FROM analytics.fact_sales AS fs
    GROUP BY
        fs.warehouse,
        EXTRACT(YEAR FROM fs.date)
    HAVING COUNT(DISTINCT EXTRACT(MONTH FROM fs.date)) = 12
       AND COUNT(DISTINCT fs.date) >= 350
),
with_prev AS (
    SELECT
        warehouse,
        year,
        revenue,
        LAG(revenue) OVER (
            PARTITION BY warehouse
            ORDER BY year
        ) AS prev_revenue
    FROM full_years
)
SELECT
    warehouse,
    year,
    ROUND((revenue / 1000000.0)::numeric, 2) AS revenue_mln,
    ROUND(((revenue - prev_revenue) / 1000000.0)::numeric, 2) AS yearly_different_mln,
    ROUND(
        ((revenue - prev_revenue) * 100.0 / NULLIF(prev_revenue, 0))::numeric,
        2
    ) AS yoy_growth_pct
FROM with_prev
ORDER BY
    warehouse,
    year;

-- Summary: The company's revenue increases over time. Calculated YoY growth for each warehouse. Full Years 2022 - 2023
-- Brno_1 - YoY growth - 12.21 to 12.03
-- Budapest_1 - YoY growth - 24.39 to 31.37
-- Munich_1 - YoY growth - 49.99 (2023). New Warehouse
-- Prague_1 - YoY growth - 15.96 to 18.95
-- Prague_2 - YoY growth - 9.94 to 7.97
-- Prague_3 - YoY growth - 9.39 to 29.92

