-- =====================================================================
-- PizzaPulse | Script 02 of 14 : create the STAGING (landing) tables
-- Staging tables receive the CSV files exactly as they are. Every column
-- is text (VARCHAR) so that nothing is rejected or silently changed while
-- loading. We clean and convert the data later, in Script 06.
-- =====================================================================
USE PizzaPulse;

DROP TABLE IF EXISTS stg_pizza_sales_raw;
CREATE TABLE stg_pizza_sales_raw (
    order_details_id   VARCHAR(20),
    order_id           VARCHAR(20),
    customer_id        VARCHAR(20),
    order_date         VARCHAR(20),
    order_time         VARCHAR(20),
    order_channel      VARCHAR(30),
    pizza_id           VARCHAR(50),
    pizza_type_id      VARCHAR(50),
    pizza_name         VARCHAR(100),
    pizza_category     VARCHAR(30),
    pizza_size         VARCHAR(10),
    pizza_ingredients  VARCHAR(255),
    quantity           VARCHAR(10),
    unit_price         VARCHAR(20),
    total_price        VARCHAR(20)
);

DROP TABLE IF EXISTS stg_pizza_menu;
CREATE TABLE stg_pizza_menu (
    pizza_id           VARCHAR(50),
    pizza_type_id      VARCHAR(50),
    pizza_name         VARCHAR(100),
    pizza_category     VARCHAR(30),
    pizza_size         VARCHAR(10),
    current_price      VARCHAR(20),
    pizza_ingredients  VARCHAR(255)
);

DROP TABLE IF EXISTS stg_customers;
CREATE TABLE stg_customers (
    customer_id        VARCHAR(20),
    signup_date        VARCHAR(20),
    zone               VARCHAR(50),
    age_group          VARCHAR(20)
);

SHOW TABLES;
