-- =====================================================================
-- PizzaPulse | Script 09 of 14 : sales trends over time
-- =====================================================================
USE PizzaPulse;

-- 9.1 Daily revenue and daily order volume (first 10 days shown)
SELECT o.order_date,
       COUNT(DISTINCT o.order_id)                  AS orders,
       ROUND(SUM(od.quantity * od.unit_price), 2)  AS revenue
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
GROUP BY o.order_date
ORDER BY o.order_date
LIMIT 10;

-- 9.2 Average daily revenue and orders (per trading day)
WITH daily AS (
    SELECT o.order_date,
           COUNT(DISTINCT o.order_id)            AS orders,
           SUM(od.quantity * od.unit_price)      AS revenue
    FROM orders AS o
    JOIN order_details AS od ON od.order_id = o.order_id
    GROUP BY o.order_date
)
SELECT COUNT(*)                 AS trading_days,
       ROUND(AVG(orders), 1)    AS avg_orders_per_day,
       ROUND(AVG(revenue), 2)   AS avg_revenue_per_day,
       MIN(orders)              AS quietest_day_orders,
       MAX(orders)              AS busiest_day_orders
FROM daily;

-- 9.3 Monthly revenue and order volume
SELECT DATE_FORMAT(o.order_date, '%Y-%m')          AS month,
       COUNT(DISTINCT o.order_id)                  AS orders,
       ROUND(SUM(od.quantity * od.unit_price), 2)  AS revenue
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month;

-- 9.4 Yearly revenue and year-over-year growth
WITH yearly AS (
    SELECT YEAR(o.order_date)                 AS yr,
           SUM(od.quantity * od.unit_price)   AS revenue,
           COUNT(DISTINCT o.order_id)         AS orders
    FROM orders AS o
    JOIN order_details AS od ON od.order_id = o.order_id
    GROUP BY YEAR(o.order_date)
)
SELECT yr,
       ROUND(revenue, 2)                                              AS revenue,
       orders,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY yr))
                 / LAG(revenue) OVER (ORDER BY yr), 2)                AS revenue_growth_pct,
       ROUND(100 * (orders - LAG(orders) OVER (ORDER BY yr))
                 / LAG(orders) OVER (ORDER BY yr), 2)                 AS order_growth_pct
FROM yearly
ORDER BY yr;

-- 9.5 Month-over-month revenue growth
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m')  AS month,
           SUM(od.quantity * od.unit_price)    AS revenue
    FROM orders AS o
    JOIN order_details AS od ON od.order_id = o.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT month,
       ROUND(revenue, 2)                                         AS revenue,
       ROUND(LAG(revenue) OVER (ORDER BY month), 2)              AS prev_month_revenue,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY month))
                 / LAG(revenue) OVER (ORDER BY month), 2)        AS mom_growth_pct
FROM monthly
ORDER BY month;

-- 9.6 Best-performing months (top 5 by revenue)
SELECT DATE_FORMAT(o.order_date, '%Y-%m')          AS month,
       ROUND(SUM(od.quantity * od.unit_price), 2)  AS revenue
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY revenue DESC
LIMIT 5;

-- 9.7 Same calendar month, both years (seasonality check)
SELECT MONTH(o.order_date)                                                   AS month_no,
       MONTHNAME(MIN(o.order_date))                                          AS month_name,
       ROUND(SUM(CASE WHEN YEAR(o.order_date) = 2024
                      THEN od.quantity * od.unit_price END), 0)              AS revenue_2024,
       ROUND(SUM(CASE WHEN YEAR(o.order_date) = 2025
                      THEN od.quantity * od.unit_price END), 0)              AS revenue_2025
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
GROUP BY MONTH(o.order_date)
ORDER BY month_no;

-- 9.8 Sales by day of the week (Monday first)
--     avg_orders_per_day divides by how many of that weekday we traded on
SELECT WEEKDAY(o.order_date) + 1                              AS day_no,
       DAYNAME(MIN(o.order_date))                             AS day_name,
       COUNT(DISTINCT o.order_id)                             AS orders,
       ROUND(SUM(od.quantity * od.unit_price), 2)             AS revenue,
       ROUND(COUNT(DISTINCT o.order_id)
             / COUNT(DISTINCT o.order_date), 1)               AS avg_orders_per_day
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
GROUP BY day_no            -- MySQL lets you GROUP BY a column alias
ORDER BY day_no;

-- 9.9 Sales by hour of the day
SELECT HOUR(o.order_time)                          AS order_hour,
       COUNT(DISTINCT o.order_id)                  AS orders,
       SUM(od.quantity)                            AS pizzas,
       ROUND(SUM(od.quantity * od.unit_price), 2)  AS revenue
FROM orders AS o
JOIN order_details AS od ON od.order_id = o.order_id
GROUP BY HOUR(o.order_time)
ORDER BY order_hour;

-- 9.10 Day-of-week x hour grid (input for the heatmap): orders
SELECT DAYNAME(MIN(order_date))  AS day_name,
       SUM(HOUR(order_time) BETWEEN 11 AND 14) AS lunch_11_to_14,
       SUM(HOUR(order_time) BETWEEN 15 AND 16) AS afternoon_15_to_16,
       SUM(HOUR(order_time) BETWEEN 17 AND 20) AS dinner_17_to_20,
       SUM(HOUR(order_time) BETWEEN 21 AND 22) AS late_21_to_22
FROM orders
GROUP BY WEEKDAY(order_date)
ORDER BY WEEKDAY(order_date);

-- 9.11 Orders by channel
SELECT order_channel,
       COUNT(*)                                          AS orders,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)  AS pct_of_orders
FROM orders
GROUP BY order_channel
ORDER BY orders DESC;
