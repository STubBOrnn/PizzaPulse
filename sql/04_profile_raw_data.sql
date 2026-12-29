-- =====================================================================
-- PizzaPulse | Script 04 of 14 : PROFILE the raw data (find problems)
-- Nothing is changed here. We only look. Run each query on its own
-- (put the cursor inside it and press Ctrl+Enter) and read the result.
-- =====================================================================
USE PizzaPulse;

-- 4.1 How many rows, and how many distinct line ids / orders?
SELECT COUNT(*)                          AS total_rows,
       COUNT(DISTINCT order_details_id)  AS distinct_line_ids,
       COUNT(DISTINCT order_id)          AS distinct_orders
FROM stg_pizza_sales_raw;

-- 4.2 Exact duplicate rows: the same line id appears more than once
SELECT order_details_id, COUNT(*) AS times_seen
FROM stg_pizza_sales_raw
GROUP BY order_details_id
HAVING COUNT(*) > 1
ORDER BY order_details_id
LIMIT 10;

-- 4.3 How many extra (duplicate) rows are there in total?
SELECT SUM(times_seen - 1) AS extra_duplicate_rows
FROM (
    SELECT order_details_id, COUNT(*) AS times_seen
    FROM stg_pizza_sales_raw
    GROUP BY order_details_id
    HAVING COUNT(*) > 1
) AS d;

-- 4.4 Missing (empty) values per column
SELECT
    SUM(TRIM(customer_id)   = '') AS blank_customer_id,
    SUM(TRIM(order_date)    = '') AS blank_order_date,
    SUM(TRIM(order_time)    = '') AS blank_order_time,
    SUM(TRIM(pizza_id)      = '') AS blank_pizza_id,
    SUM(TRIM(quantity)      = '') AS blank_quantity,
    SUM(TRIM(unit_price)    = '') AS blank_unit_price,
    SUM(TRIM(REPLACE(total_price, '\r', '')) = '') AS blank_total_price
FROM stg_pizza_sales_raw;

-- 4.5 Inconsistent text in categorical columns
-- COLLATE utf8mb4_bin makes the grouping case-sensitive and exact, so
-- 'Delivery', 'delivery' and 'Delivery ' are shown as separate groups.
SELECT CONCAT('[', order_channel, ']') COLLATE utf8mb4_bin AS channel_as_stored, COUNT(*) AS row_count
FROM stg_pizza_sales_raw
GROUP BY channel_as_stored
ORDER BY row_count DESC;

SELECT CONCAT('[', pizza_category, ']') COLLATE utf8mb4_bin AS category_as_stored, COUNT(*) AS row_count
FROM stg_pizza_sales_raw
GROUP BY category_as_stored
ORDER BY row_count DESC;

SELECT CONCAT('[', pizza_size, ']') COLLATE utf8mb4_bin AS size_as_stored, COUNT(*) AS row_count
FROM stg_pizza_sales_raw
GROUP BY size_as_stored
ORDER BY row_count DESC;

-- 4.6 Invalid quantities (zero or negative)
SELECT quantity, COUNT(*) AS row_count
FROM stg_pizza_sales_raw
GROUP BY quantity
ORDER BY CAST(quantity AS SIGNED);

-- 4.7 Pizza ids in the sales file that are NOT on the menu
SELECT s.pizza_id, s.pizza_name, COUNT(*) AS row_count
FROM stg_pizza_sales_raw AS s
LEFT JOIN stg_pizza_menu AS m
       ON m.pizza_id = s.pizza_id
WHERE m.pizza_id IS NULL
GROUP BY s.pizza_id, s.pizza_name;

-- 4.8 Values that cannot be converted to a real date or time
SELECT COUNT(*) AS bad_dates
FROM stg_pizza_sales_raw
WHERE STR_TO_DATE(order_date, '%Y-%m-%d') IS NULL;

SELECT COUNT(*) AS bad_times
FROM stg_pizza_sales_raw
WHERE STR_TO_DATE(order_time, '%H:%i:%s') IS NULL;

-- 4.9 Date range covered by the file
SELECT MIN(order_date) AS first_date, MAX(order_date) AS last_date
FROM stg_pizza_sales_raw;

-- 4.10 Does total_price always equal quantity x unit_price?
SELECT COUNT(*) AS mismatched_totals
FROM stg_pizza_sales_raw
WHERE TRIM(REPLACE(total_price, '\r', '')) <> ''
  AND ABS(CAST(total_price AS DECIMAL(10,2))
          - CAST(quantity AS SIGNED) * CAST(unit_price AS DECIMAL(10,2))) > 0.001;

-- 4.11 Price history: does the price paid differ from today's menu price?
SELECT YEAR(s.order_date) AS yr,
       (s.order_date >= '2025-07-01') AS after_price_change,
       SUM(CAST(s.unit_price AS DECIMAL(10,2)) = CAST(m.current_price AS DECIMAL(10,2))) AS same_as_menu,
       SUM(CAST(s.unit_price AS DECIMAL(10,2)) <> CAST(m.current_price AS DECIMAL(10,2))) AS different_from_menu
FROM stg_pizza_sales_raw AS s
JOIN stg_pizza_menu AS m ON m.pizza_id = s.pizza_id
GROUP BY yr, after_price_change
ORDER BY yr, after_price_change;
