-- =====================================================================
-- PizzaPulse | Script 12 of 14 : Exploratory Data Analysis (EDA)
-- =====================================================================
USE PizzaPulse;

-- ------------------------- UNIVARIATE --------------------------------
-- 12.1 Distribution of order value (how big are bills?)
WITH order_value AS (
    SELECT order_id, SUM(quantity * unit_price) AS value
    FROM order_details
    GROUP BY order_id
)
SELECT CASE
           WHEN value < 300  THEN '1) under 300'
           WHEN value < 600  THEN '2) 300-599'
           WHEN value < 900  THEN '3) 600-899'
           WHEN value < 1200 THEN '4) 900-1199'
           WHEN value < 2000 THEN '5) 1200-1999'
           ELSE                   '6) 2000+'
       END                                              AS value_band,
       COUNT(*)                                         AS orders,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders
FROM order_value
GROUP BY value_band
ORDER BY value_band;

-- 12.2 Summary statistics of order value: min, max, mean, std deviation
WITH order_value AS (
    SELECT order_id, SUM(quantity * unit_price) AS value
    FROM order_details
    GROUP BY order_id
)
SELECT COUNT(*)                 AS orders,
       MIN(value)               AS min_value,
       MAX(value)               AS max_value,
       ROUND(AVG(value), 2)     AS mean_value,
       ROUND(STDDEV_SAMP(value), 2) AS std_dev
FROM order_value;

-- 12.3 Median and quartiles of order value (MySQL has no MEDIAN(),
--      so we number the sorted rows and pick the right positions)
WITH order_value AS (
    SELECT order_id, SUM(quantity * unit_price) AS value
    FROM order_details
    GROUP BY order_id
),
ordered AS (
    SELECT value,
           ROW_NUMBER() OVER (ORDER BY value) AS rn,
           COUNT(*)     OVER ()               AS n
    FROM order_value
)
SELECT MAX(CASE WHEN rn = CEIL(0.25 * n) THEN value END) AS q1,
       MAX(CASE WHEN rn = CEIL(0.50 * n) THEN value END) AS median,
       MAX(CASE WHEN rn = CEIL(0.75 * n) THEN value END) AS q3,
       MAX(CASE WHEN rn = CEIL(0.95 * n) THEN value END) AS p95
FROM ordered;

-- 12.4 Pizzas per order (distribution)
WITH per_order AS (
    SELECT order_id, SUM(quantity) AS pizzas
    FROM order_details
    GROUP BY order_id
)
SELECT pizzas AS pizzas_in_order,
       COUNT(*) AS orders,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders
FROM per_order
GROUP BY pizzas
ORDER BY pizzas;

-- 12.5 Outliers with the IQR rule: value > Q3 + 1.5 x (Q3 - Q1)
WITH order_value AS (
    SELECT order_id, SUM(quantity * unit_price) AS value, SUM(quantity) AS pizzas
    FROM order_details
    GROUP BY order_id
),
ordered AS (
    SELECT value,
           ROW_NUMBER() OVER (ORDER BY value) AS rn,
           COUNT(*)     OVER ()               AS n
    FROM order_value
),
quartiles AS (
    SELECT MAX(CASE WHEN rn = CEIL(0.25 * n) THEN value END) AS q1,
           MAX(CASE WHEN rn = CEIL(0.75 * n) THEN value END) AS q3
    FROM ordered
)
SELECT q.q1, q.q3,
       q.q3 + 1.5 * (q.q3 - q.q1)                         AS upper_fence,
       SUM(ov.value > q.q3 + 1.5 * (q.q3 - q.q1))         AS outlier_orders,
       ROUND(SUM(CASE WHEN ov.value > q.q3 + 1.5 * (q.q3 - q.q1)
                      THEN ov.value END), 2)              AS outlier_revenue
FROM order_value AS ov
CROSS JOIN quartiles AS q
GROUP BY q.q1, q.q3;

-- 12.6 The ten largest orders (are they mistakes or real party orders?)
SELECT od.order_id,
       o.order_date,
       o.order_channel,
       SUM(od.quantity)                            AS pizzas,
       COUNT(*)                                    AS line_count,
       ROUND(SUM(od.quantity * od.unit_price), 2)  AS order_value
FROM order_details AS od
JOIN orders AS o ON o.order_id = od.order_id
GROUP BY od.order_id, o.order_date, o.order_channel
ORDER BY order_value DESC
LIMIT 10;

-- 12.7 Quiet and busy days: the 5 lowest and 5 highest revenue days
(SELECT o.order_date, DAYNAME(o.order_date) AS day_name, 'lowest' AS kind,
        ROUND(SUM(od.quantity * od.unit_price), 2) AS revenue
 FROM orders AS o JOIN order_details AS od ON od.order_id = o.order_id
 GROUP BY o.order_date
 ORDER BY revenue ASC
 LIMIT 5)
UNION ALL
(SELECT o.order_date, DAYNAME(o.order_date), 'highest',
        ROUND(SUM(od.quantity * od.unit_price), 2)
 FROM orders AS o JOIN order_details AS od ON od.order_id = o.order_id
 GROUP BY o.order_date
 ORDER BY 4 DESC
 LIMIT 5);

-- 12.8 Missing dates: calendar days with no orders at all (recursive CTE)
WITH RECURSIVE calendar AS (
    SELECT DATE('2024-01-01') AS d
    UNION ALL
    SELECT d + INTERVAL 1 DAY FROM calendar WHERE d < '2025-12-31'
)
SELECT c.d AS date_without_orders, DAYNAME(c.d) AS day_name
FROM calendar AS c
LEFT JOIN (SELECT DISTINCT order_date FROM orders) AS o
       ON o.order_date = c.d
WHERE o.order_date IS NULL
ORDER BY c.d;

-- ------------------------- BIVARIATE ---------------------------------
-- 12.9 Average order value by channel
SELECT o.order_channel,
       COUNT(DISTINCT o.order_id)                                        AS orders,
       ROUND(SUM(od.quantity * od.unit_price) / COUNT(DISTINCT o.order_id), 2) AS aov,
       ROUND(SUM(od.quantity) / COUNT(DISTINCT o.order_id), 2)           AS pizzas_per_order
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
GROUP BY o.order_channel
ORDER BY aov DESC;

-- 12.10 Average order value by hour
SELECT HOUR(o.order_time)                                                AS order_hour,
       ROUND(SUM(od.quantity * od.unit_price) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
GROUP BY HOUR(o.order_time)
ORDER BY order_hour;

-- 12.11 Correlation (Pearson r) between daily orders and daily revenue,
--       and between daily orders and daily AOV
WITH daily AS (
    SELECT o.order_date,
           COUNT(DISTINCT o.order_id)            AS orders,
           SUM(od.quantity * od.unit_price)      AS revenue
    FROM orders AS o
    JOIN order_details AS od ON od.order_id = o.order_id
    GROUP BY o.order_date
),
d2 AS (
    SELECT orders AS x, revenue AS y, revenue / orders AS z FROM daily
)
SELECT ROUND((COUNT(*) * SUM(x * y) - SUM(x) * SUM(y))
           / SQRT((COUNT(*) * SUM(x * x) - SUM(x) * SUM(x))
                * (COUNT(*) * SUM(y * y) - SUM(y) * SUM(y))), 3) AS r_orders_vs_revenue,
       ROUND((COUNT(*) * SUM(x * z) - SUM(x) * SUM(z))
           / SQRT((COUNT(*) * SUM(x * x) - SUM(x) * SUM(x))
                * (COUNT(*) * SUM(z * z) - SUM(z) * SUM(z))), 3) AS r_orders_vs_aov
FROM d2;

-- ------------------------- MULTIVARIATE ------------------------------
-- 12.12 Revenue share by category within each channel
SELECT o.order_channel,
       pt.category,
       ROUND(SUM(od.quantity * od.unit_price), 0) AS revenue,
       ROUND(100 * SUM(od.quantity * od.unit_price)
                 / SUM(SUM(od.quantity * od.unit_price))
                   OVER (PARTITION BY o.order_channel), 1) AS pct_within_channel
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
JOIN pizzas        AS p  ON p.pizza_id  = od.pizza_id
JOIN pizza_types   AS pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY o.order_channel, pt.category
ORDER BY o.order_channel, revenue DESC;

-- 12.13 Size mix by category (pizzas sold)
SELECT pt.category,
       SUM(CASE WHEN p.size = 'S'  THEN od.quantity ELSE 0 END) AS small,
       SUM(CASE WHEN p.size = 'M'  THEN od.quantity ELSE 0 END) AS medium,
       SUM(CASE WHEN p.size = 'L'  THEN od.quantity ELSE 0 END) AS large,
       SUM(CASE WHEN p.size = 'XL' THEN od.quantity ELSE 0 END) AS xlarge
FROM order_details AS od
JOIN pizzas      AS p  ON p.pizza_id = od.pizza_id
JOIN pizza_types AS pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY pt.category
ORDER BY pt.category;
