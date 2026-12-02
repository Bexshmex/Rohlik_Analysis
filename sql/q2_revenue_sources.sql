select fs.warehouse,
       round(sum(fs.real_revenue_czk) / count(distinct fs.date), 2) as average_per_day
from analytics.fact_sales as fs
GROUP BY fs.warehouse
ORDER BY average_per_day DESC;
-- Prague_1 - 2779738.96 ,
-- Brno_1 - 2329528.24
-- Prague_3 - 1499789.89
-- Budapest_1 - 1468518.92
-- Prague_2 - 1394018.64
-- Munich_1 - 1300927.2
-- Frankfurt_1 - 562600.44

WITH category_revenue AS (
    SELECT
        dm.warehouse,
        dm.l1_category_name_en,
        SUM(fs.real_revenue_czk) AS revenue
    FROM analytics.fact_sales AS fs
    LEFT JOIN analytics.dim_product AS dm
        ON fs.unique_id = dm.unique_id
    GROUP BY
        dm.warehouse,
        dm.l1_category_name_en
)
SELECT
    warehouse,
    l1_category_name_en,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        (revenue * 100.0 / NULLIF(SUM(revenue) OVER (PARTITION BY warehouse), 0)),
        2
    ) AS warehouse_share_pct
FROM category_revenue
ORDER BY
    warehouse_share_pct desc ;
-- Summary: The primary share of the whole revenue per category lies on Fruit and Vegetables category in each warehouse (from 60 to 73 %)


SELECT  dp.l1_category_name_en as category,
        dp.name as product,
        round(sum(fs.real_revenue_czk), 0) as revenue_per_product
        from analytics.fact_sales fs
LEFT JOIN analytics.dim_product dp on fs.unique_id = dp.unique_id
GROUP BY dp.l1_category_name_en, product
ORDER BY revenue_per_product DESC
LIMIT 10;
-- Summary: Products from Fruit and Vegetables predominate in TOP 10 products by revenue sum


SELECT  dp.l1_category_name_en as category,
        round(sum(fs.real_revenue_czk), 0) as revenue_per_category
        from analytics.fact_sales fs
LEFT JOIN analytics.dim_product dp on fs.unique_id = dp.unique_id
GROUP BY dp.l1_category_name_en
ORDER BY revenue_per_category DESC;
-- Summary: Across the data Fruits and Vegetables category brings the highest revenue from all 3 categories

with revenue_category as (
Select
    dp.l2_category_name_en as l2_category,
    sum(fs.real_revenue_czk) as revenue_category
from analytics.fact_sales fs
left join analytics.dim_product dp on fs.unique_id = dp.unique_id
group by l2_category)
select l2_category,
    revenue_category,
    round(revenue_category * 100.0 / NULLIF(SUM(revenue_category) OVER (), 0), 2) as share_revenue
from revenue_category
ORDER BY share_revenue desc
-- Fruit and vegetable_L2_3  - 30.47
-- Fruit and vegetable_L2_1 - 24.46,                    Share distribution of l2_category for the whole company
-- Meat and fish_L2_13 - 10.93