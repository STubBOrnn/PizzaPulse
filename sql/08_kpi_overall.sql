-- =====================================================================
-- PizzaPulse | Script 08 of 14 : headline KPIs
-- Revenue of one line = quantity x unit_price (the price actually paid).
-- =====================================================================
USE PizzaPulse;

-- 8.1 Total Revenue
SELECT ROUND(SUM(quantity * unit_price), 2) AS total_revenue
FROM order_details;

-- 8.2 Total Orders  (count each bill once)
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM order_details;

-- 8.3 Total Pizzas Sold  (add up the quantity, do not count rows)
SELECT SUM(quantity) AS total_pizzas_sold
FROM order_details;

-- 8.4 Average Order Value (AOV) = Total Revenue / Total Orders
SELECT ROUND(SUM(quantity * unit_price) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM order_details;

-- 8.5 Average Pizzas per Order = Total Pizzas Sold / Total Orders
SELECT ROUND(SUM(quantity) / COUNT(DISTINCT order_id), 2) AS avg_pizzas_per_order
FROM order_details;

-- 8.6 Average Revenue per Pizza = Total Revenue / Total Pizzas Sold
SELECT ROUND(SUM(quantity * unit_price) / SUM(quantity), 2) AS avg_revenue_per_pizza
FROM order_details;

-- 8.7 All six KPIs in one result (this is what the KPI cards show)
SELECT ROUND(SUM(quantity * unit_price), 2)                          AS total_revenue,
       COUNT(DISTINCT order_id)                                      AS total_orders,
       SUM(quantity)                                                 AS total_pizzas_sold,
       ROUND(SUM(quantity * unit_price) / COUNT(DISTINCT order_id), 2) AS avg_order_value,
       ROUND(SUM(quantity) / COUNT(DISTINCT order_id), 2)            AS avg_pizzas_per_order,
       ROUND(SUM(quantity * unit_price) / SUM(quantity), 2)          AS avg_revenue_per_pizza
FROM order_details;

-- 8.8 The same KPIs per year, side by side
SELECT YEAR(o.order_date)                                              AS yr,
       ROUND(SUM(od.quantity * od.unit_price), 2)                      AS total_revenue,
       COUNT(DISTINCT od.order_id)                                     AS total_orders,
       SUM(od.quantity)                                                AS pizzas_sold,
       ROUND(SUM(od.quantity * od.unit_price) / COUNT(DISTINCT od.order_id), 2) AS aov
FROM order_details AS od
JOIN orders AS o ON o.order_id = od.order_id
GROUP BY YEAR(o.order_date)
ORDER BY yr;
