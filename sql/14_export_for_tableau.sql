-- =====================================================================
-- PizzaPulse | Script 14 of 14 : export data for Tableau Public
--
-- Tableau Public cannot connect to MySQL, so we hand it a CSV file.
--
-- RECOMMENDED (no settings needed) - export from Workbench:
--   1. In the query toolbar set "Limit to" = Don't Limit
--      (otherwise Workbench silently returns only 1000 rows!)
--   2. Run query 14.1 below.
--   3. In the result grid click the "Export recordset to an external
--      file" icon, choose CSV, save as  pizzapulse_order_lines.csv
--   4. Check the file has 56,665 data rows (+1 header row).
--
-- ALTERNATIVE - let the server write the file (query 14.2). The file is
-- created inside the secure_file_priv folder on the MySQL server.
-- =====================================================================
USE PizzaPulse;

-- 14.1 The data for the Tableau dashboard (one row per order line).
--      NULLs are replaced by readable text so the CSV contains no NULLs:
--      walk-ins get customer_id '' (empty), zone 'Walk-in', age 'Unknown'.
SELECT order_details_id, order_id, order_date, order_time, order_hour,
       day_name, day_of_week_no, order_channel,
       IFNULL(customer_id, '')       AS customer_id,
       customer_type,
       IFNULL(zone, 'Walk-in')       AS zone,
       IFNULL(age_group, 'Unknown')  AS age_group,
       pizza_id, pizza_name, category, size,
       quantity, unit_price, line_revenue
FROM v_order_lines
ORDER BY order_details_id;

-- 14.2 Server-side export WITH a header row. INTO OUTFILE does not write
--      column names, so we UNION a first row of names on top. The file
--      must not already exist (MySQL refuses to overwrite files).
SELECT 'order_details_id','order_id','order_date','order_time','order_hour',
       'day_name','day_of_week_no','order_channel','customer_id','customer_type',
       'zone','age_group','pizza_id','pizza_name','category','size',
       'quantity','unit_price','line_revenue'
UNION ALL
SELECT order_details_id, order_id, order_date, order_time, order_hour,
       day_name, day_of_week_no, order_channel,
       IFNULL(customer_id, ''), customer_type,
       IFNULL(zone, 'Walk-in'), IFNULL(age_group, 'Unknown'),
       pizza_id, pizza_name, category, size,
       quantity, unit_price, line_revenue
FROM v_order_lines
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/pizzapulse_order_lines.csv'
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n';

-- 14.3 A second, small file for the customer view (optional)
SELECT customer_id, zone, IFNULL(age_group, 'Unknown') AS age_group,
       signup_date, orders, total_spend, first_order, last_order
FROM v_customer_summary
ORDER BY total_spend DESC;
