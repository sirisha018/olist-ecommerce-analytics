-- Q1: Revenue Drivers — Which product categories generate the most revenue?
-- Joins: order_items + products + product_category_translation

SELECT
    pct.product_category_name_english AS category,
    COUNT(DISTINCT oi.order_id)       AS order_count,
    COUNT(oi.order_item_id)           AS items_sold,
    ROUND(SUM(oi.price)::numeric, 2)  AS total_revenue,
    ROUND(AVG(oi.price)::numeric, 2)  AS avg_item_price
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN product_category_translation pct
    ON p.product_category_name = pct.product_category_name
GROUP BY pct.product_category_name_english
ORDER BY total_revenue DESC
LIMIT 15;