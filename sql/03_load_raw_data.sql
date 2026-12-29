-- =====================================================================
-- PizzaPulse | Script 03 of 14 : load the three CSV files into staging
--
-- BEFORE RUNNING: run   SHOW VARIABLES LIKE 'secure_file_priv';
--   * If it shows a folder (Windows default:
--       C:\ProgramData\MySQL\MySQL Server 8.0\Uploads\ ), copy the three
--     CSV files into that folder and use METHOD A below exactly as written
--     (change "8.0" if your version folder has a different name).
--   * If it shows NULL, use METHOD B (LOCAL) further down.
--   * If it is empty (blank), METHOD A works with any folder path.
-- Always write paths with forward slashes / , even on Windows.
-- =====================================================================
USE PizzaPulse;

-- Empty the staging tables first, so running this script twice
-- does not load the data twice.
TRUNCATE TABLE stg_pizza_sales_raw;
TRUNCATE TABLE stg_pizza_menu;
TRUNCATE TABLE stg_customers;

-- ---------------- METHOD A : server-side load (recommended) ----------------
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/pizza_sales_raw.csv'
INTO TABLE stg_pizza_sales_raw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/pizza_menu.csv'
INTO TABLE stg_pizza_menu
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/customers.csv'
INTO TABLE stg_customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- ---------------- METHOD B : client-side LOCAL load -----------------------
-- Use only if METHOD A is not possible. Needs two one-time settings
-- (Chapter 5 explains them):
--   1) SET GLOBAL local_infile = 1;
--   2) In Workbench: edit the connection > Advanced tab > "Others" box,
--      add the line  OPT_LOCAL_INFILE=1  then reconnect.
-- Then replace each LOAD DATA INFILE above with LOAD DATA LOCAL INFILE and
-- point it at the folder where you saved the files, for example:
--
-- LOAD DATA LOCAL INFILE 'C:/PizzaPulse/data/pizza_sales_raw.csv'
-- INTO TABLE stg_pizza_sales_raw
-- CHARACTER SET utf8mb4
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 LINES;

-- Check the row counts. Expected: 56846, 87 and 4835.
SELECT 'stg_pizza_sales_raw' AS table_name, COUNT(*) AS rows_loaded FROM stg_pizza_sales_raw
UNION ALL
SELECT 'stg_pizza_menu', COUNT(*) FROM stg_pizza_menu
UNION ALL
SELECT 'stg_customers', COUNT(*) FROM stg_customers;
