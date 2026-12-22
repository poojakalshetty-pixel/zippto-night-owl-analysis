-- =====================================================
-- Zippto Night Owl: answers to the 12 questions
-- Night = 00:00-04:00 IST. Since launch = 28 Sep 2026.
-- Cleaned table: orders_clean (see 03_orders_clean.sql)
-- =====================================================

-- Q1: Delivered orders after cleaning (all 16 weeks)
SELECT COUNT(*) FROM orders_clean WHERE status = 'DELIVERED';
-- Answer: 316,981


-- Q2: Net GMV by city since launch (GMV minus refunds), ranked
SELECT city, SUM(gmv) AS net_gmv
FROM orders_clean
WHERE created_ist >= '2026-09-28'
  AND status IN ('DELIVERED','REFUNDED')
GROUP BY city
ORDER BY net_gmv DESC;
-- Answer: Bengaluru 32.12M, Mumbai 29.16M, Gurugram 17.01M, Hyderabad 16.81M


-- Q3: Night share of orders since launch (%)
SELECT
  COUNT(*) FILTER (WHERE EXTRACT(HOUR FROM created_ist) < 4) AS night_orders,
  COUNT(*) AS total_orders,
  ROUND(100.0 * COUNT(*) FILTER (WHERE EXTRACT(HOUR FROM created_ist) < 4) / COUNT(*), 2) AS night_pct
FROM orders_clean
WHERE created_ist >= '2026-09-28' AND status = 'DELIVERED';
-- Answer: 29,343 of 173,726 = 16.89%


-- Q4: AOV (average GMV) night vs day since launch
SELECT
  CASE WHEN EXTRACT(HOUR FROM created_ist) < 4 THEN 'night' ELSE 'day' END AS band,
  COUNT(*) AS orders,
  ROUND(AVG(gmv), 2) AS aov
FROM orders_clean
WHERE created_ist >= '2026-09-28' AND status = 'DELIVERED'
GROUP BY 1;
-- Answer: day 575.30, night 475.08


-- Q5: On-time % night vs day since launch
SELECT
  CASE WHEN EXTRACT(HOUR FROM created_ist) < 4 THEN 'night' ELSE 'day' END AS band,
  COUNT(*) AS orders,
  ROUND(100.0 * COUNT(*) FILTER (WHERE delivered_minutes <= promised_minutes) / COUNT(*), 2) AS on_time_pct
FROM orders_clean
WHERE created_ist >= '2026-09-28' AND status = 'DELIVERED'
GROUP BY 1;
-- Answer: night 80.31%, day 66.58%


-- Q6: Contribution margin per order, night vs day
-- Net revenue = 0.22*(GMV - discount) + delivery_fee
-- Margin = net revenue - rider cost - 7 packaging - night store cost
-- Night store cost = 16 stores x 56 nights x 2300 = 2,060,800 spread over night orders
SELECT
  CASE WHEN EXTRACT(HOUR FROM o.created_ist) < 4 THEN 'night' ELSE 'day' END AS band,
  COUNT(*) AS orders,
  ROUND(AVG(0.22 * (o.gmv - o.discount) + o.delivery_fee
            - r.rider_cost_per_order - 7), 2) AS margin_before_store_cost,
  CASE WHEN EXTRACT(HOUR FROM o.created_ist) < 4
       THEN ROUND(2060800.0 / COUNT(*), 2) ELSE 0 END AS store_cost_per_order
FROM orders_clean o
JOIN cost_rider_by_hour r ON r.hour = EXTRACT(HOUR FROM o.created_ist)::int
WHERE o.status = 'DELIVERED' AND o.created_ist >= '2026-09-28'
GROUP BY 1;
-- Final margin = margin_before_store_cost - store_cost_per_order
-- Answer: day +97.17, night 48.71 - 70.23 = -21.52


-- Q7: City with the most negative night margin per order
-- Store cost per city = 4 stores x 56 nights x 2300 = 515,200
SELECT o.city,
       COUNT(*) AS night_orders,
       ROUND(AVG(0.22 * (o.gmv - o.discount) + o.delivery_fee
                 - r.rider_cost_per_order - 7), 2) AS margin_before_store_cost,
       ROUND(515200.0 / COUNT(*), 2) AS store_cost_per_order
FROM orders_clean o
JOIN cost_rider_by_hour r ON r.hour = EXTRACT(HOUR FROM o.created_ist)::int
WHERE o.status = 'DELIVERED'
  AND o.created_ist >= '2026-09-28'
  AND EXTRACT(HOUR FROM o.created_ist) < 4
GROUP BY o.city;
-- Final margin = margin_before_store_cost - store_cost_per_order
-- Answer: Hyderabad -52.15 (Gurugram -50.66, Mumbai -9.41, Bengaluru -1.77)


-- Q8: Night repeat rate (customers with 1+ night order, % with 2+)
WITH night_cust AS (
  SELECT customer_id, COUNT(*) AS n
  FROM orders_clean
  WHERE status = 'DELIVERED'
    AND created_ist >= '2026-09-28'
    AND EXTRACT(HOUR FROM created_ist) < 4
  GROUP BY customer_id
)
SELECT COUNT(*) AS night_customers,
       COUNT(*) FILTER (WHERE n >= 2) AS repeaters,
       ROUND(100.0 * COUNT(*) FILTER (WHERE n >= 2) / COUNT(*), 2) AS repeat_pct
FROM night_cust;
-- Answer: 7,687 of 8,968 = 85.72%


-- Q9: Refund rate (refunded GMV / GMV) night vs day since launch
-- Refund rows are banded by their own timestamp (assumption)
SELECT
  CASE WHEN EXTRACT(HOUR FROM created_ist) < 4 THEN 'night' ELSE 'day' END AS band,
  ROUND(100.0 * ABS(SUM(gmv) FILTER (WHERE status = 'REFUNDED'))
        / SUM(gmv) FILTER (WHERE status = 'DELIVERED'), 2) AS refund_rate_pct
FROM orders_clean
WHERE created_ist >= '2026-09-28'
GROUP BY 1;
-- Answer: night 3.71%, day 1.66%


-- Q10: Duplicate order rows in raw data
SELECT COUNT(*) AS extra_rows
FROM (
  SELECT ROW_NUMBER() OVER (PARTITION BY order_id, status ORDER BY order_id) AS rn
  FROM orders_raw
) t
WHERE rn > 1;
-- Answer: 3,702 (3,685 removed after test rows were dropped first)


-- Q11: Raw rows with UTC timestamps
SELECT COUNT(*) FROM orders_raw WHERE created_at LIKE '%Z';
-- Answer: 102,224 (all legacy_pos)


-- Q12: Experiment, night orders per assigned user
WITH night_orders AS (
  SELECT customer_id, COUNT(*) AS n
  FROM orders_clean
  WHERE status = 'DELIVERED'
    AND created_ist >= '2026-09-28'
    AND EXTRACT(HOUR FROM created_ist) < 4
  GROUP BY customer_id
)
SELECT e.experiment_group,
       COUNT(*) AS assigned_users,
       COALESCE(SUM(n.n), 0) AS night_orders,
       ROUND(COALESCE(SUM(n.n), 0)::numeric / COUNT(*), 4) AS orders_per_user
FROM experiment_assignment e
LEFT JOIN night_orders n ON n.customer_id = e.customer_id
GROUP BY e.experiment_group;
-- Answer: free_delivery 0.7467, control 0.6501, lift = +14.9%
