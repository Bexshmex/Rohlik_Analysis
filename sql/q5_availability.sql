SELECT
    warehouse,
    SUM(lost_revenue_czk) AS total_lost,
    SUM(potential_revenue_czk) AS total_potential,
    SUM(lost_revenue_czk) / NULLIF(SUM(potential_revenue_czk), 0) AS lost_revenue_ratio
FROM analytics.fact_sales
GROUP BY warehouse
ORDER BY lost_revenue_ratio DESC;

SELECT
    fs.warehouse,
    dp.l1_category_name_en,
    dp.l2_category_name_en,
    dp.l3_category_name_en,
    dp.l4_category_name_en,
    SUM(lost_revenue_czk) AS total_lost,
    SUM(potential_revenue_czk) AS total_potential,
    SUM(lost_revenue_czk) / NULLIF(SUM(potential_revenue_czk), 0) AS lost_revenue_ratio
FROM analytics.fact_sales fs
LEFT JOIN analytics.dim_product dp on fs.unique_id = dp.unique_id
WHERE fs.warehouse in ('Frankfurt_1', 'Munich_1')
GROUP BY fs.warehouse, dp.l1_category_name_en, dp.l2_category_name_en, dp.l3_category_name_en,
         dp.l4_category_name_en
HAVING SUM(lost_revenue_czk) / NULLIF(SUM(potential_revenue_czk), 0) > 0.1 AND SUM(fs.lost_revenue_czk) > 5000
ORDER BY total_lost DESC;

select dp.name,
       sum(lost_revenue_czk) as lost_revenue,
       round(SUM(fs.lost_revenue_czk) / NULLIF(SUM(fs.potential_revenue_czk), 0), 2) AS lost_revenue_ratio
from analytics.fact_sales fs
left join analytics.dim_product dp on dp.unique_id = fs.unique_id
group by dp.name
ORDER BY SUM(lost_revenue_czk) desc NULLS LAST
Limit 10
