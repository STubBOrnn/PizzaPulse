-- =====================================================================
-- PizzaPulse | Script 05 of 14 : create the CORE (clean, related) tables
-- Five tables with proper data types, primary keys, foreign keys and
-- CHECK constraints. Tables are dropped child-first and created
-- parent-first, because a child (with a FOREIGN KEY) needs its parent.
-- =====================================================================
USE PizzaPulse;

DROP TABLE IF EXISTS order_details;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS pizzas;
DROP TABLE IF EXISTS pizza_types;

-- 1) pizza_types : one row per recipe (32 rows)
CREATE TABLE pizza_types (
    pizza_type_id  VARCHAR(40)   NOT NULL,
    pizza_name     VARCHAR(60)   NOT NULL,
    category       VARCHAR(20)   NOT NULL,
    ingredients    VARCHAR(255)  NOT NULL,
    PRIMARY KEY (pizza_type_id),
    CONSTRAINT chk_category CHECK (category IN ('Classic', 'Chicken', 'Veggie', 'Supreme'))
);

-- 2) pizzas : one row per sellable item = recipe + size (87 rows)
CREATE TABLE pizzas (
    pizza_id       VARCHAR(40)   NOT NULL,
    pizza_type_id  VARCHAR(40)   NOT NULL,
    size           VARCHAR(3)    NOT NULL,
    current_price  DECIMAL(8,2)  NOT NULL,
    PRIMARY KEY (pizza_id),
    CONSTRAINT fk_pizzas_type FOREIGN KEY (pizza_type_id)
        REFERENCES pizza_types (pizza_type_id),
    CONSTRAINT chk_size  CHECK (size IN ('S', 'M', 'L', 'XL')),
    CONSTRAINT chk_price CHECK (current_price > 0)
);

-- 3) customers : one row per loyalty-programme member
CREATE TABLE customers (
    customer_id    INT           NOT NULL,
    signup_date    DATE          NOT NULL,
    zone           VARCHAR(30)   NOT NULL,
    age_group      VARCHAR(10)   NULL,          -- NULL = customer did not tell us
    PRIMARY KEY (customer_id)
);

-- 4) orders : one row per order (one bill)
CREATE TABLE orders (
    order_id       INT           NOT NULL,
    customer_id    INT           NULL,          -- NULL = walk-in, not a member
    order_date     DATE          NOT NULL,
    order_time     TIME          NOT NULL,
    order_channel  VARCHAR(10)   NOT NULL,
    PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id),
    CONSTRAINT chk_channel CHECK (order_channel IN ('Dine-In', 'Takeaway', 'Delivery'))
);

-- 5) order_details : one row per pizza line on a bill
CREATE TABLE order_details (
    order_details_id  INT           NOT NULL,
    order_id          INT           NOT NULL,
    pizza_id          VARCHAR(40)   NOT NULL,
    quantity          INT           NOT NULL,
    unit_price        DECIMAL(8,2)  NOT NULL,   -- price actually paid on that day
    PRIMARY KEY (order_details_id),
    CONSTRAINT fk_details_order FOREIGN KEY (order_id) REFERENCES orders (order_id),
    CONSTRAINT fk_details_pizza FOREIGN KEY (pizza_id) REFERENCES pizzas (pizza_id),
    CONSTRAINT chk_quantity   CHECK (quantity > 0),
    CONSTRAINT chk_unit_price CHECK (unit_price > 0)
);

SHOW TABLES;
