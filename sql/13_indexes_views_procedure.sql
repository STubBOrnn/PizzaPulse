-- =====================================================================
-- PizzaPulse | Script 13 of 14 : indexes, views and a stored procedure
-- =====================================================================
USE PizzaPulse;

-- ---------------------------------------------------------------------
-- 13.1 Indexes. Primary keys and foreign keys are indexed automatically.
-- We add one more for the most common filter: dates.
-- (Re-running this script? DROP INDEX first, see the line below.)
-- ---------------------------------------------------------------------
-- DROP INDEX idx_orders_date ON orders;
CREATE INDEX idx_orders_date ON orders (order_date);

SHOW INDEX FROM orders;

-- ---------------------------------------------------------------------
-- 13.2 View: one row per order line with everything Tableau needs.
-- A VIEW is a saved SELECT. It stores no data of its own.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_order_lines AS
SELECT od.order_details_id,
       od.order_id,
       o.order_date,
       o.order_time,
       HOUR(o.order_time)                 AS order_hour,
       DAYNAME(o.order_date)              AS day_name,
       WEEKDAY(o.order_date) + 1          AS day_of_week_no,   -- 1 = Monday
       o.order_channel,
       o.customer_id,
       CASE WHEN o.customer_id IS NULL THEN 'Walk-in' ELSE 'Member' END AS customer_type,
       c.zone,
       c.age_group,
       od.pizza_id,
       pt.pizza_name,
       pt.category,
       p.size,
       od.quantity,
       od.unit_price,
       od.quantity * od.unit_price        AS line_revenue
FROM order_details AS od
JOIN orders        AS o  ON o.order_id  = od.order_id
JOIN pizzas        AS p  ON p.pizza_id  = od.pizza_id
JOIN pizza_types   AS pt ON pt.pizza_type_id = p.pizza_type_id
LEFT JOIN customers AS c ON c.customer_id = o.customer_id;   -- LEFT keeps walk-ins

-- ---------------------------------------------------------------------
-- 13.3 View: one row per member with lifetime metrics
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_customer_summary AS
SELECT c.customer_id,
       c.zone,
       c.age_group,
       c.signup_date,
       COUNT(DISTINCT o.order_id)          AS orders,
       SUM(od.quantity * od.unit_price)    AS total_spend,
       MIN(o.order_date)                   AS first_order,
       MAX(o.order_date)                   AS last_order
FROM customers AS c
JOIN orders        AS o  ON o.customer_id = c.customer_id
JOIN order_details AS od ON od.order_id  = o.order_id
GROUP BY c.customer_id, c.zone, c.age_group, c.signup_date;

-- Quick checks: the view must reproduce the KPI numbers exactly
SELECT COUNT(*)                     AS view_rows,
       ROUND(SUM(line_revenue), 2)  AS view_revenue,
       COUNT(DISTINCT order_id)     AS view_orders
FROM v_order_lines;

SELECT COUNT(*) AS members_in_summary, ROUND(SUM(total_spend), 2) AS member_revenue
FROM v_customer_summary;

-- ---------------------------------------------------------------------
-- 13.4 Stored procedure: KPIs for any date range, e.g.
--        CALL sp_kpis_for_period('2025-12-01', '2025-12-31');
-- DELIMITER changes the statement terminator so the semicolons inside
-- the procedure body do not end the CREATE PROCEDURE statement early.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_kpis_for_period;

DELIMITER $$
CREATE PROCEDURE sp_kpis_for_period(IN p_start DATE, IN p_end DATE)
BEGIN
    SELECT p_start                                                   AS period_start,
           p_end                                                     AS period_end,
           ROUND(SUM(od.quantity * od.unit_price), 2)                AS total_revenue,
           COUNT(DISTINCT od.order_id)                               AS total_orders,
           SUM(od.quantity)                                          AS total_pizzas_sold,
           ROUND(SUM(od.quantity * od.unit_price)
                 / COUNT(DISTINCT od.order_id), 2)                   AS avg_order_value
    FROM order_details AS od
    JOIN orders AS o ON o.order_id = od.order_id
    WHERE o.order_date BETWEEN p_start AND p_end;
END $$
DELIMITER ;

CALL sp_kpis_for_period('2025-12-01', '2025-12-31');
