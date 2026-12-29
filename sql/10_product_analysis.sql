-- =====================================================================
-- PizzaPulse | Script 10 of 14 : product (menu) analysis
-- =====================================================================
USE PizzaPulse;

-- 10.1 Top 5 best-selling pizzas by quantity (recipe level, all sizes)
SELECT pt.pizza_name,
       pt.category,
       SUM(od.quantity)                            AS pizzas_sold,
       ROUND(SUM(od.quantity * od.unit_price), 2)  AS revenue
FROM order_details AS od
JOIN pizzas      AS p  ON p.pizza_id = od.pizza_id
JOIN pizza_types AS pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY pt.pizza_type_id, pt.pizza_name, pt.category
ORDER BY pizzas_sold DESC
LIMIT 5;

-- 10.2 Top 5 pizzas by revenue
SELECT pt.pizza_name,
       ROUND(SUM(od.quantity * od.unit_price), 2)  AS revenue,
       SUM(od.quantity)                            AS pizzas_sold
FROM order_details AS od
JOIN pizzas      AS p  ON p.pizza_id = od.pizza_id
JOIN pizza_types AS pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY pt.pizza_type_id, pt.pizza_name
ORDER BY revenue DESC
LIMIT 5;

-- 10.3 Bottom 5 pizzas by quantity (the least-selling)
SELECT pt.pizza_name,
       pt.category,
       SUM(od.quantity)                            AS pizzas_sold,
       ROUND(SUM(od.quantity * od.unit_price), 2)  AS revenue
FROM order_details AS od
JOIN pizzas      AS p  ON p.pizza_id = od.pizza_id
JOIN pizza_types AS pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY pt.pizza_type_id, pt.pizza_name, pt.category
ORDER BY pizzas_sold ASC
LIMIT 5;

-- 10.4 Revenue by category, with each category's share of the total
SELECT pt.category,
       SUM(od.quantity)                                   AS pizzas_sold,
       ROUND(SUM(od.quantity * od.unit_price), 2)         AS revenue,
       ROUND(100 * SUM(od.quantity * od.unit_price)
                 / SUM(SUM(od.quantity * od.unit_price)) OVER (), 2) AS pct_of_revenue
FROM order_details AS od
JOIN pizzas      AS p  ON p.pizza_id = od.pizza_id
JOIN pizza_types AS pt ON pt.pizza_type_id = p.pizza_type_id
GROUP BY pt.category
ORDER BY revenue DESC;

-- 10.5 Revenue by size, with share of total
SELECT p.size,
       SUM(od.quantity)                                   AS pizzas_sold,
       ROUND(SUM(od.quantity * od.unit_price), 2)         AS revenue,
       ROUND(100 * SUM(od.quantity * od.unit_price)
                 / SUM(SUM(od.quantity * od.unit_price)) OVER (), 2) AS pct_of_revenue
FROM order_details AS od
JOIN pizzas AS p ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY FIELD(p.size, 'S', 'M', 'L', 'XL');

-- 10.6 Every pizza's contribution to revenue + running (cumulative) share
WITH pizza_rev AS (
    SELECT pt.pizza_name,
           SUM(od.quantity * od.unit_price) AS revenue
    FROM order_details AS od
    JOIN pizzas      AS p  ON p.pizza_id = od.pizza_id
    JOIN pizza_types AS pt ON pt.pizza_type_id = p.pizza_type_id
    GROUP BY pt.pizza_type_id, pt.pizza_name
)
SELECT RANK() OVER (ORDER BY revenue DESC)                            AS revenue_rank,
       pizza_name,
       ROUND(revenue, 2)                                              AS revenue,
       ROUND(100 * revenue / SUM(revenue) OVER (), 2)                 AS pct_of_total,
       ROUND(100 * SUM(revenue) OVER (ORDER BY revenue DESC
                                     ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
                 / SUM(revenue) OVER (), 2)                           AS cumulative_pct
FROM pizza_rev
ORDER BY revenue DESC;

-- 10.7 Best-selling pizza inside each category (window function)
WITH ranked AS (
    SELECT pt.category,
           pt.pizza_name,
           SUM(od.quantity) AS pizzas_sold,
           DENSE_RANK() OVER (PARTITION BY pt.category
                              ORDER BY SUM(od.quantity) DESC) AS rank_in_category
    FROM order_details AS od
    JOIN pizzas      AS p  ON p.pizza_id = od.pizza_id
    JOIN pizza_types AS pt ON pt.pizza_type_id = p.pizza_type_id
    GROUP BY pt.category, pt.pizza_type_id, pt.pizza_name
)
SELECT category, pizza_name, pizzas_sold
FROM ranked
WHERE rank_in_category = 1
ORDER BY pizzas_sold DESC;

-- 10.8 Popular pizza combinations: pairs of different pizzas on the same
--      order (SELF JOIN). a.type < b.type counts each pair only once.
SELECT pa.pizza_name AS pizza_a,
       pb.pizza_name AS pizza_b,
       COUNT(DISTINCT a.order_id) AS orders_together
FROM order_details AS a
JOIN order_details AS b
     ON  b.order_id = a.order_id
JOIN pizzas AS p1 ON p1.pizza_id = a.pizza_id
JOIN pizzas AS p2 ON p2.pizza_id = b.pizza_id
JOIN pizza_types AS pa ON pa.pizza_type_id = p1.pizza_type_id
JOIN pizza_types AS pb ON pb.pizza_type_id = p2.pizza_type_id
WHERE p1.pizza_type_id < p2.pizza_type_id
GROUP BY pa.pizza_name, pb.pizza_name
ORDER BY orders_together DESC
LIMIT 10;

-- 10.9 Effect of the 1 July 2025 price rise: average price paid per pizza,
--      before vs after, for the five best sellers
SELECT pt.pizza_name,
       ROUND(SUM(CASE WHEN o.order_date <  '2025-07-01' THEN od.quantity * od.unit_price END)
           / SUM(CASE WHEN o.order_date <  '2025-07-01' THEN od.quantity END), 2) AS avg_price_before,
       ROUND(SUM(CASE WHEN o.order_date >= '2025-07-01' THEN od.quantity * od.unit_price END)
           / SUM(CASE WHEN o.order_date >= '2025-07-01' THEN od.quantity END), 2) AS avg_price_after
FROM order_details AS od
JOIN orders      AS o  ON o.order_id = od.order_id
JOIN pizzas      AS p  ON p.pizza_id = od.pizza_id
JOIN pizza_types AS pt ON pt.pizza_type_id = p.pizza_type_id
WHERE pt.pizza_type_id IN ('margherita', 'pepperoni', 'tandoori_chicken', 'paneer_tikka', 'bbq_chicken')
GROUP BY pt.pizza_name
ORDER BY pt.pizza_name;
