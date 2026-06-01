-- Q5: Top 10 Sellers — Who's winning and why?

WITH seller_metrics AS (
    SELECT
        oi.seller_id,
        s.seller_state,
        COUNT(DISTINCT oi.order_id)                    AS orders_fulfilled,
        COUNT(DISTINCT oi.product_id)                  AS unique_products,
        ROUND(SUM(oi.price)::numeric, 2)               AS total_revenue,
        ROUND(AVG(oi.price)::numeric, 2)               AS avg_item_price,
        ROUND(AVG(r.review_score)::numeric, 2)         AS avg_review,
        COUNT(r.review_id)                             AS review_count
    FROM order_items oi
    JOIN sellers s          ON oi.seller_id = s.seller_id
    JOIN order_reviews r    ON oi.order_id = r.order_id
    JOIN orders o           ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id, s.seller_state
)
SELECT
    seller_id,
    seller_state,
    orders_fulfilled,
    unique_products,
    total_revenue,
    avg_item_price,
    avg_review,
    review_count
FROM seller_metrics
ORDER BY total_revenue DESC
LIMIT 10;