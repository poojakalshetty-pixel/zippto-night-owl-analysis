
-- M4: Experiment readout (free delivery vs control)
-- Night = 00:00-04:00 IST. Since launch = 28 Sep 2026.
-- Source: orders_clean (DELIVERED only), experiment_assignment
-- Denominator = ALL assigned users (42,000), not just buyers.
-- =====================================================

-- 1. Randomisation check A: city mix per group
SELECT c.city, e.experiment_group, COUNT(*) AS users
FROM experiment_assignment e
JOIN customers c ON c.customer_id = e.customer_id
GROUP BY c.city, e.experiment_group
ORDER BY c.city, e.experiment_group;
-- Result: free_delivery share 49.5% to 50.5% in every city


-- 2. Randomisation check B: pre-launch orders per user
WITH pre AS (
  SELECT customer_id, COUNT(*) AS n
  FROM orders_clean
  WHERE status = 'DELIVERED' AND created_ist < '2026-09-28'
  GROUP BY customer_id
)
SELECT e.experiment_group,
       COUNT(*) AS users,
       ROUND(COALESCE(SUM(p.n), 0)::numeric / COUNT(*), 4) AS pre_orders_per_user
FROM experiment_assignment e
LEFT JOIN pre p ON p.customer_id = e.customer_id
GROUP BY e.experiment_group;
-- Result: free_delivery 3.4076, control 3.4141


-- 3. Conversion: % of assigned users with 1+ night order
WITH night_users AS (
  SELECT DISTINCT customer_id
  FROM orders_clean
  WHERE status = 'DELIVERED'
    AND created_ist >= '2026-09-28'
    AND EXTRACT(HOUR FROM created_ist) < 4
)
SELECT e.experiment_group,
       COUNT(*) AS assigned_users,
       COUNT(n.customer_id) AS converted_users,
       ROUND(100.0 * COUNT(n.customer_id) / COUNT(*), 2) AS conversion_pct
FROM experiment_assignment e
LEFT JOIN night_users n ON n.customer_id = e.customer_id
GROUP BY e.experiment_group;
-- Result: free_delivery 21.53%, control 21.18%
-- Two-proportion z ~ 0.88, 95% CI of difference about -0.4 to +1.1 pp (not significant)


-- 4. Frequency among converted users only (selection caveat: not causal)
WITH night_orders AS (
  SELECT customer_id, COUNT(*) AS n
  FROM orders_clean
  WHERE status = 'DELIVERED'
    AND created_ist >= '2026-09-28'
    AND EXTRACT(HOUR FROM created_ist) < 4
  GROUP BY customer_id
)
SELECT e.experiment_group,
       COUNT(n.customer_id) AS converted_users,
       ROUND(AVG(n.n), 4) AS avg_orders_per_converted_user,
       ROUND(STDDEV(n.n), 4) AS sd
FROM experiment_assignment e
JOIN night_orders n ON n.customer_id = e.customer_id
GROUP BY e.experiment_group;
-- Result: free_delivery 3.4685 (sd 1.7235), control 3.0703 (sd 1.6146)


-- 5. Main measure: night orders per ASSIGNED user (zeros included)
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
       ROUND(AVG(COALESCE(n.n, 0)), 4) AS mean_orders,
       ROUND(STDDEV(COALESCE(n.n, 0)), 4) AS sd
FROM experiment_assignment e
LEFT JOIN night_orders n ON n.customer_id = e.customer_id
GROUP BY e.experiment_group;
-- Result: free_delivery 0.7467 (sd 1.6346), control 0.6501 (sd 1.4579)
-- Welch t ~ 6.4, difference +0.0966, 95% CI about +0.067 to +0.126, lift +14.9%


-- 6. Night margin per assigned user (before store cost)
WITH night_margin AS (
  SELECT o.customer_id,
         SUM(0.22 * (o.gmv - o.discount) + o.delivery_fee
             - r.rider_cost_per_order - 7) AS m
  FROM orders_clean o
  JOIN cost_rider_by_hour r ON r.hour = EXTRACT(HOUR FROM o.created_ist)::int
  WHERE o.status = 'DELIVERED'
    AND o.created_ist >= '2026-09-28'
    AND EXTRACT(HOUR FROM o.created_ist) < 4
  GROUP BY o.customer_id
)
SELECT e.experiment_group,
       COUNT(*) AS assigned_users,
       ROUND(AVG(COALESCE(n.m, 0)), 2) AS margin_per_user,
       ROUND(STDDEV(COALESCE(n.m, 0)), 2) AS sd
FROM experiment_assignment e
LEFT JOIN night_margin n ON n.customer_id = e.customer_id
GROUP BY e.experiment_group;
-- Result: free_delivery 27.82 (sd 74.99), control 40.30 (sd 98.74)
-- Welch t ~ -14.6, difference -12.48, 95% CI about -14.2 to -10.8
-- Store cost and refunds are not included (limitation)


-- 7. Why margin fell: average delivery fee on night orders
SELECT e.experiment_group,
       ROUND(AVG(o.delivery_fee), 2) AS avg_fee,
       COUNT(*) AS night_orders
FROM orders_clean o
JOIN experiment_assignment e ON e.customer_id = o.customer_id
WHERE o.status = 'DELIVERED'
  AND o.created_ist >= '2026-09-28'
  AND EXTRACT(HOUR FROM o.created_ist) < 4
GROUP BY e.experiment_group;
-- Result: control 25.00, free_delivery 0.00


-- 8. Novelty check: night orders per assigned user by week
WITH wk AS (
  SELECT e.experiment_group,
         ((o.created_ist::date - DATE '2026-09-28') / 7) + 1 AS week_no,
         COUNT(*) AS night_orders
  FROM orders_clean o
  JOIN experiment_assignment e ON e.customer_id = o.customer_id
  WHERE o.status = 'DELIVERED'
    AND o.created_ist >= '2026-09-28'
    AND EXTRACT(HOUR FROM o.created_ist) < 4
  GROUP BY 1, 2
)
SELECT experiment_group, week_no, night_orders,
       ROUND(night_orders::numeric /
         CASE experiment_group WHEN 'free_delivery' THEN 21098 ELSE 20902 END, 4) AS orders_per_user
FROM wk
ORDER BY week_no, experiment_group;
-- Result: week 1 lift about +36%, week 8 lift about 0% (effect fades)
