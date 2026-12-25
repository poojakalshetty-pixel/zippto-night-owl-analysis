WITH customer_activity AS (
    SELECT
        customer_id,
        COUNT(*) FILTER (WHERE EXTRACT(HOUR FROM created_ist) BETWEEN 0 AND 3) AS night_orders,
        COUNT(*) FILTER (WHERE EXTRACT(HOUR FROM created_ist) NOT BETWEEN 0 AND 3) AS day_orders
    FROM orders_clean
    WHERE status = 'DELIVERED'
    GROUP BY customer_id
)
SELECT
    CASE WHEN night_orders > 0 THEN 'Night Users' ELSE 'Day-Only Users' END AS user_group,
    COUNT(*) AS total_customers,
    ROUND(AVG(day_orders), 2) AS avg_day_orders_per_customer,
    ROUND(AVG(night_orders), 2) AS avg_night_orders_per_customer,
    ROUND(AVG(day_orders + night_orders), 2) AS avg_total_orders_per_customer
FROM customer_activity
GROUP BY 1
ORDER BY 1;
