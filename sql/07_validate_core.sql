-- =====================================================================
-- PizzaPulse | Script 07 of 14 : VALIDATE the core tables
-- Every check below has an "expected" answer. If you get something
-- different, stop and fix it before doing any analysis.
-- =====================================================================
USE PizzaPulse;

-- 7.1 Row counts and distinct keys (expected: lines = distinct line ids)
SELECT COUNT(*)                          AS total_lines,
       COUNT(DISTINCT order_details_id)  AS distinct_line_ids,
       COUNT(DISTINCT order_id)          AS distinct_orders_in_lines
FROM order_details;

SELECT COUNT(*)                     AS total_orders,
       COUNT(customer_id)           AS orders_with_customer,
       COUNT(*) - COUNT(customer_id) AS walk_in_orders,
       COUNT(DISTINCT customer_id)  AS distinct_customers
FROM orders;

-- 7.2 Orders without any line (expected 0)
SELECT COUNT(*) AS orders_without_lines
FROM orders AS o
LEFT JOIN order_details AS od ON od.order_id = o.order_id
WHERE od.order_id IS NULL;

-- 7.3 Orphan lines: lines whose pizza is not on the menu (expected 0;
--     the foreign key makes this impossible, we check it anyway)
SELECT COUNT(*) AS orphan_lines
FROM order_details AS od
LEFT JOIN pizzas AS p ON p.pizza_id = od.pizza_id
WHERE p.pizza_id IS NULL;

-- 7.4 NULLs in columns that must never be empty (expected all 0)
SELECT SUM(order_date IS NULL)    AS null_dates,
       SUM(order_time IS NULL)    AS null_times,
       SUM(order_channel IS NULL) AS null_channels
FROM orders;

-- 7.5 Invalid values (expected all 0)
SELECT SUM(quantity <= 0)   AS bad_quantity,
       SUM(unit_price <= 0) AS bad_price
FROM order_details;

-- 7.6 Did any member order BEFORE signing up? (expected 0)
SELECT COUNT(*) AS orders_before_signup
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
WHERE o.order_date < c.signup_date;

-- 7.7 Reconciliation: revenue in the core tables must equal revenue in
--     the clean staging copy (expected difference 0.00)
SELECT (SELECT SUM(quantity * unit_price) FROM order_details)   AS core_revenue,
       (SELECT SUM(quantity * unit_price) FROM stg_sales_clean) AS staging_revenue,
       (SELECT SUM(quantity * unit_price) FROM order_details)
     - (SELECT SUM(quantity * unit_price) FROM stg_sales_clean) AS difference;

-- 7.8 What did cleaning remove?  raw rows - clean rows
SELECT (SELECT COUNT(*) FROM stg_pizza_sales_raw) AS raw_rows,
       (SELECT COUNT(*) FROM order_details)       AS clean_rows,
       (SELECT COUNT(*) FROM stg_pizza_sales_raw)
     - (SELECT COUNT(*) FROM order_details)       AS rows_removed;
