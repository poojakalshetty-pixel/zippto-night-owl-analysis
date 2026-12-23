-- =====================================================
-- Build the cleaned orders table from orders_raw
-- Raw: 340,249 rows -> Clean: 335,647 rows
-- Fixes: test orders removed (917), city spellings
-- standardised (13 -> 4), UTC converted to IST (+5:30),
-- duplicates removed (keep 1 per order_id + status).
-- Refund rows are kept as negative GMV rows.
-- =====================================================

CREATE TABLE orders_clean AS
WITH converted AS (
  SELECT
    order_id, customer_id, store_id, rider_id,
    -- city: map all spellings to 4 standard names
    CASE
      WHEN LOWER(TRIM(city)) IN ('bengaluru','bangalore','blr') THEN 'Bengaluru'
      WHEN LOWER(TRIM(city)) IN ('mumbai','bombay')             THEN 'Mumbai'
      WHEN LOWER(TRIM(city)) IN ('gurugram','gurgaon')          THEN 'Gurugram'
      WHEN LOWER(TRIM(city)) IN ('hyderabad','hyd')             THEN 'Hyderabad'
    END AS city,
    -- timestamp: legacy_pos rows end with Z (UTC), add 5h30m for IST
    CASE
      WHEN created_at LIKE '%Z'
        THEN REPLACE(REPLACE(created_at,'T',' '),'Z','')::timestamp + INTERVAL '5 hours 30 minutes'
      ELSE created_at::timestamp
    END AS created_ist,
    source_system, status,
    gmv::numeric AS gmv,
    discount::numeric AS discount,
    delivery_fee::numeric AS delivery_fee,
    promo_code,
    promised_minutes::numeric AS promised_minutes,
    delivered_minutes::numeric AS delivered_minutes
  FROM orders_raw
  WHERE is_test = 'False'          -- drop test orders
),
ranked AS (
  SELECT *,
    ROW_NUMBER() OVER (PARTITION BY order_id, status ORDER BY source_system) AS rn
  FROM converted
)
SELECT order_id, customer_id, store_id, rider_id, city, created_ist,
       source_system, status, gmv, discount, delivery_fee, promo_code,
       promised_minutes, delivered_minutes
FROM ranked
WHERE rn = 1;                      -- keep one row per order_id + status
