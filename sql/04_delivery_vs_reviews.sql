-- Q4: Does delivery time predict review score?

WITH delivery_review AS (
    SELECT
        o.order_id,
        (o.order_delivered_customer_date::timestamp
            - o.order_purchase_timestamp::timestamp) AS delivery_duration,
        EXTRACT(EPOCH FROM
            (o.order_delivered_customer_date::timestamp
            - o.order_purchase_timestamp::timestamp)
        ) / 86400 AS delivery_days,
        r.review_score
    FROM orders o
    JOIN order_reviews r ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_delivered_customer_date != ''
)
SELECT
    CASE
        WHEN delivery_days <= 3  THEN '1: 0-3 days  (very fast)'
        WHEN delivery_days <= 7  THEN '2: 4-7 days  (fast)'
        WHEN delivery_days <= 14 THEN '3: 8-14 days (normal)'
        WHEN delivery_days <= 21 THEN '4: 15-21 days (slow)'
        WHEN delivery_days <= 30 THEN '5: 22-30 days (very slow)'
        ELSE                          '6: 30+ days  (terrible)'
    END AS delivery_bucket,
    COUNT(*)                              AS order_count,
    ROUND(AVG(review_score)::numeric, 2)  AS avg_review_score,
    ROUND(AVG(delivery_days)::numeric, 1) AS avg_delivery_days
FROM delivery_review
GROUP BY delivery_bucket
ORDER BY delivery_bucket;