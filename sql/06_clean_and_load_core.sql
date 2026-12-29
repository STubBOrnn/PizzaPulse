-- =====================================================================
-- PizzaPulse | Script 06 of 14 : CLEAN the staging data and LOAD the
-- core tables. Order matters: parents first (pizza_types, pizzas,
-- customers), then orders, then order_details.
-- =====================================================================
USE PizzaPulse;

-- ---------------------------------------------------------------------
-- Step 1: pizza_types  (one row per recipe, taken from the menu file)
-- ---------------------------------------------------------------------
INSERT INTO pizza_types (pizza_type_id, pizza_name, category, ingredients)
SELECT DISTINCT
       TRIM(pizza_type_id),
       TRIM(pizza_name),
       TRIM(pizza_category),
       TRIM(REPLACE(pizza_ingredients, '\r', ''))
FROM stg_pizza_menu;

-- ---------------------------------------------------------------------
-- Step 2: pizzas  (recipe + size + today's price)
-- ---------------------------------------------------------------------
INSERT INTO pizzas (pizza_id, pizza_type_id, size, current_price)
SELECT TRIM(pizza_id),
       TRIM(pizza_type_id),
       UPPER(TRIM(pizza_size)),
       CAST(current_price AS DECIMAL(8,2))
FROM stg_pizza_menu;

-- ---------------------------------------------------------------------
-- Step 3: customers  (blank age_group becomes a real NULL)
-- ---------------------------------------------------------------------
INSERT INTO customers (customer_id, signup_date, zone, age_group)
SELECT CAST(customer_id AS UNSIGNED),
       STR_TO_DATE(signup_date, '%Y-%m-%d'),
       TRIM(zone),
       NULLIF(TRIM(REPLACE(age_group, '\r', '')), '')
FROM stg_customers;

-- ---------------------------------------------------------------------
-- Step 4: build ONE clean, typed, de-duplicated copy of the sales lines
-- Rules applied:
--   a) duplicates   : keep only the first copy of each order_details_id
--   b) blanks       : empty customer_id becomes NULL (walk-in customer)
--   c) types        : text -> INT / DATE / TIME / DECIMAL
--   d) channel text : 'delivery', 'DELIVERY ', ... -> 'Delivery'
--   e) invalid rows : quantity <= 0 (voided) and pizzas not on the menu
--                     (staff test items) are removed
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS stg_sales_clean;

CREATE TABLE stg_sales_clean AS
WITH typed AS (
    SELECT
        CAST(order_details_id AS UNSIGNED)                     AS order_details_id,
        CAST(order_id AS UNSIGNED)                             AS order_id,
        CAST(NULLIF(TRIM(customer_id), '') AS UNSIGNED)        AS customer_id,
        STR_TO_DATE(order_date, '%Y-%m-%d')                    AS order_date,
        CAST(order_time AS TIME)                               AS order_time,
        CASE LOWER(TRIM(order_channel))
            WHEN 'dine-in'  THEN 'Dine-In'
            WHEN 'takeaway' THEN 'Takeaway'
            WHEN 'delivery' THEN 'Delivery'
        END                                                    AS order_channel,
        TRIM(pizza_id)                                         AS pizza_id,
        CAST(quantity AS SIGNED)                               AS quantity,
        CAST(unit_price AS DECIMAL(8,2))                       AS unit_price,
        ROW_NUMBER() OVER (PARTITION BY order_details_id
                           ORDER BY order_details_id)          AS copy_number
    FROM stg_pizza_sales_raw
)
SELECT order_details_id, order_id, customer_id, order_date, order_time,
       order_channel, pizza_id, quantity, unit_price
FROM typed
WHERE copy_number = 1                                   -- rule a
  AND quantity > 0                                      -- rule e
  AND pizza_id IN (SELECT pizza_id FROM pizzas);        -- rule e

-- How many clean lines survived?  Expected: 56665
SELECT COUNT(*) AS clean_lines FROM stg_sales_clean;

-- ---------------------------------------------------------------------
-- Step 5: orders  (one row per order_id; every line of an order carries
-- the same order-level values, so MIN() simply picks that value)
-- ---------------------------------------------------------------------
INSERT INTO orders (order_id, customer_id, order_date, order_time, order_channel)
SELECT order_id,
       MIN(customer_id),
       MIN(order_date),
       MIN(order_time),
       MIN(order_channel)
FROM stg_sales_clean
GROUP BY order_id;

-- ---------------------------------------------------------------------
-- Step 6: order_details
-- ---------------------------------------------------------------------
INSERT INTO order_details (order_details_id, order_id, pizza_id, quantity, unit_price)
SELECT order_details_id, order_id, pizza_id, quantity, unit_price
FROM stg_sales_clean;

-- Final row counts of the core tables
SELECT 'pizza_types' AS table_name, COUNT(*) AS row_count FROM pizza_types
UNION ALL SELECT 'pizzas',        COUNT(*) FROM pizzas
UNION ALL SELECT 'customers',     COUNT(*) FROM customers
UNION ALL SELECT 'orders',        COUNT(*) FROM orders
UNION ALL SELECT 'order_details', COUNT(*) FROM order_details;
