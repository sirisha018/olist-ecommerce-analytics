-- Q3: Customer Cohort Retention (with explicit timestamp casting)

WITH customer_first_order AS (
    SELECT
        c.customer_unique_id,
        DATE_TRUNC('month', MIN(o.order_purchase_timestamp::timestamp)) AS cohort_month,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    cohort_month,
    COUNT(*)                                              AS cohort_size,
    SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)     AS repeat_customers,
    ROUND(
        100.0 * SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS repeat_rate_pct
FROM customer_first_order
GROUP BY cohort_month
ORDER BY cohort_month;