-- =====================================================================
-- PizzaPulse | Script 01 of 14 : create the database
-- Where to run : MySQL Workbench, connected as root (or any admin user)
-- How to run   : File > Open SQL Script... then press the lightning bolt
--                (Execute) button, or Ctrl+Shift+Enter (Cmd+Shift+Enter on Mac)
-- =====================================================================

-- Remove an old copy of the project so you can always start fresh.
-- WARNING: this deletes every table inside PizzaPulse. Run it only when
-- you really want to rebuild the project from zero.
DROP DATABASE IF EXISTS PizzaPulse;

-- Create the database. utf8mb4 can store every character (including ₹ and emoji);
-- utf8mb4_0900_ai_ci compares text case-insensitively ('veggie' = 'Veggie').
CREATE DATABASE PizzaPulse
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

-- Make PizzaPulse the "current" database so later statements run inside it.
USE PizzaPulse;

-- Quick check: this should return one row that says PizzaPulse.
SELECT DATABASE() AS current_database;
