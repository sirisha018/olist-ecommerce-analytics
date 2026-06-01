-- Q2: Geographic Performance — Revenue and customer value by state

SELECT
    c.customer_state                              AS state,
    COUNT(DISTINCT c.customer_unique_id)          AS unique_customers,
    COUNT(DISTINCT o.order_id)                    AS total_orders,
    ROUND(SUM(p.payment_value)::numeric, 2)       AS total_revenue,
    ROUND(AVG(p.payment_value)::numeric, 2)       AS avg_order_value,
    ROUND(
        SUM(p.payment_value)::numeric
        / COUNT(DISTINCT c.customer_unique_id),
        2
    ) AS revenue_per_customer
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_revenue DESC
LIMIT 15;
