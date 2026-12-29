-- =====================================================================
-- PizzaPulse | Script 11 of 14 : customer purchasing patterns
-- Only loyalty members have a customer_id; walk-in orders have NULL.
-- =====================================================================
USE PizzaPulse;

-- 11.1 Members vs walk-ins: orders and revenue
SELECT CASE WHEN o.customer_id IS NULL THEN 'Walk-in' ELSE 'Member' END AS customer_type,
       COUNT(DISTINCT o.order_id)                                     AS orders,
       ROUND(SUM(od.quantity * od.unit_price), 2)                     AS revenue,
       ROUND(SUM(od.quantity * od.unit_price) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
GROUP BY customer_type;

-- 11.2 One summary row per member (the base for everything below)
--      This is saved as a VIEW in Script 13 (v_customer_summary).
SELECT c.customer_id,
       c.zone,
       COUNT(DISTINCT o.order_id)                  AS orders,
       ROUND(SUM(od.quantity * od.unit_price), 2)  AS total_spend,
       MIN(o.order_date)                           AS first_order,
       MAX(o.order_date)                           AS last_order
FROM customers AS c
JOIN orders        AS o  ON o.customer_id = c.customer_id
JOIN order_details AS od ON od.order_id  = o.order_id
GROUP BY c.customer_id, c.zone
ORDER BY total_spend DESC
LIMIT 5;

-- 11.3 Repeat customers: how many members ordered more than once?
WITH per_customer AS (
    SELECT customer_id, COUNT(*) AS orders
    FROM orders
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT COUNT(*)                                             AS members_who_ordered,
       SUM(orders = 1)                                      AS one_time_customers,
       SUM(orders > 1)                                      AS repeat_customers,
       ROUND(100 * SUM(orders > 1) / COUNT(*), 2)           AS repeat_rate_pct
FROM per_customer;

-- 11.4 Purchase-frequency distribution (how many customers in each band)
WITH per_customer AS (
    SELECT customer_id, COUNT(*) AS orders
    FROM orders
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT CASE
           WHEN orders = 1              THEN '1 order'
           WHEN orders BETWEEN 2 AND 3  THEN '2-3 orders'
           WHEN orders BETWEEN 4 AND 9  THEN '4-9 orders'
           WHEN orders BETWEEN 10 AND 24 THEN '10-24 orders'
           ELSE '25+ orders'
       END                    AS frequency_band,
       COUNT(*)               AS customers,
       SUM(orders)            AS orders_from_band
FROM per_customer
GROUP BY frequency_band
ORDER BY MIN(orders);

-- 11.5 Average spending per member
WITH spend AS (
    SELECT o.customer_id,
           COUNT(DISTINCT o.order_id)        AS orders,
           SUM(od.quantity * od.unit_price)  AS total_spend
    FROM orders AS o
    JOIN order_details AS od ON od.order_id = o.order_id
    WHERE o.customer_id IS NOT NULL
    GROUP BY o.customer_id
)
SELECT ROUND(AVG(total_spend), 2)            AS avg_lifetime_spend,
       ROUND(AVG(orders), 2)                 AS avg_orders_per_member,
       ROUND(SUM(total_spend) / SUM(orders), 2) AS member_aov
FROM spend;

-- 11.6 Customer segmentation (value tiers based on lifetime spend rank)
WITH spend AS (
    SELECT o.customer_id,
           COUNT(DISTINCT o.order_id)        AS orders,
           SUM(od.quantity * od.unit_price)  AS total_spend
    FROM orders AS o
    JOIN order_details AS od ON od.order_id = o.order_id
    WHERE o.customer_id IS NOT NULL
    GROUP BY o.customer_id
),
tiered AS (
    SELECT customer_id, orders, total_spend,
           NTILE(10) OVER (ORDER BY total_spend DESC) AS spend_decile
    FROM spend
)
SELECT CASE
           WHEN spend_decile = 1          THEN '1 Champions (top 10%)'
           WHEN spend_decile BETWEEN 2 AND 3 THEN '2 Loyal (next 20%)'
           WHEN spend_decile BETWEEN 4 AND 6 THEN '3 Regular (middle 30%)'
           ELSE                                '4 Occasional (bottom 40%)'
       END                                              AS segment,
       COUNT(*)                                         AS customers,
       ROUND(AVG(orders), 1)                            AS avg_orders,
       ROUND(AVG(total_spend), 0)                       AS avg_spend,
       ROUND(100 * SUM(total_spend) / SUM(SUM(total_spend)) OVER (), 2) AS pct_of_member_revenue
FROM tiered
GROUP BY segment
ORDER BY segment;

-- 11.7 Highest-value customers (top 10 by lifetime spend)
SELECT o.customer_id,
       c.zone,
       COUNT(DISTINCT o.order_id)                  AS orders,
       ROUND(SUM(od.quantity * od.unit_price), 2)  AS total_spend,
       RANK() OVER (ORDER BY SUM(od.quantity * od.unit_price) DESC) AS spend_rank
FROM orders AS o
JOIN customers     AS c  ON c.customer_id = o.customer_id
JOIN order_details AS od ON od.order_id   = o.order_id
GROUP BY o.customer_id, c.zone
ORDER BY total_spend DESC
LIMIT 10;

-- 11.8 Revenue by zone (members only)
SELECT c.zone,
       COUNT(DISTINCT c.customer_id)               AS customers,
       COUNT(DISTINCT o.order_id)                  AS orders,
       ROUND(SUM(od.quantity * od.unit_price), 2)  AS revenue
FROM customers AS c
JOIN orders        AS o  ON o.customer_id = c.customer_id
JOIN order_details AS od ON od.order_id   = o.order_id
GROUP BY c.zone
ORDER BY revenue DESC;

-- 11.9 Preferred channel by age group (share of each group's orders)
SELECT COALESCE(c.age_group, 'Unknown') AS age_group,
       COUNT(*)                         AS orders,
       ROUND(100 * AVG(o.order_channel = 'Delivery'), 1) AS pct_delivery,
       ROUND(100 * AVG(o.order_channel = 'Dine-In'), 1)  AS pct_dine_in,
       ROUND(100 * AVG(o.order_channel = 'Takeaway'), 1) AS pct_takeaway
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
GROUP BY COALESCE(c.age_group, 'Unknown')
ORDER BY age_group;

-- 11.10 Days between consecutive orders of the same customer (LAG)
WITH gaps AS (
    SELECT customer_id,
           order_date,
           DATEDIFF(order_date,
                    LAG(order_date) OVER (PARTITION BY customer_id
                                          ORDER BY order_date, order_id)) AS days_since_prev
    FROM orders
    WHERE customer_id IS NOT NULL
)
SELECT COUNT(days_since_prev)            AS repeat_orders_measured,
       ROUND(AVG(days_since_prev), 1)    AS avg_days_between_orders,
       MIN(days_since_prev)              AS min_gap,
       MAX(days_since_prev)              AS max_gap
FROM gaps;

-- 11.11 Customers who have not ordered in the last 90 days of data
--       ("at risk"), among those who ordered at least 3 times
WITH last_seen AS (
    SELECT customer_id, COUNT(*) AS orders, MAX(order_date) AS last_order
    FROM orders
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT COUNT(*) AS at_risk_customers
FROM last_seen
WHERE orders >= 3
  AND last_order < (SELECT MAX(order_date) FROM orders) - INTERVAL 90 DAY;
