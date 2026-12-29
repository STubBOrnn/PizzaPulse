# PizzaPulse - Sales Analytics & BI Dashboard

End-to-end sales analytics project: **MySQL** database and **SQL** analysis over 56,000+ order lines, and an interactive **Tableau Public** dashboard with business recommendations.

**Live dashboard:** [Tableau Public link](https://public.tableau.com/app/profile/aryan.prashar/viz/PizzaPulse_Extract/PizzaPulseSales)  ·  **Tools:** MySQL 8.0.46, MySQL Workbench, SQL, Tableau Public

[Packaged Tableau workbook](tableau/PizzaPulse_Extract.twbx) · [Analysis and recommendations](insights.md) · [Database diagram](images/er_diagram.png) · [Design mockup](images/dashboard_mockup.png)

## Business problem
PizzaPulse, a pizza restaurant (Dine-In, Takeaway, Delivery), had two years of point-of-sale data but no reporting. Goal: measure performance, find sales patterns and give data-driven recommendations for staffing, inventory, menu and marketing.

## Dataset
- **Synthetic** dataset generated with a seeded Python script (`scripts/generate_pizzapulse_data.py`) to mimic a real POS export, Jan 2024 - Dec 2025.
- `pizza_sales_raw.csv` - 56,846 rows (one per order line) · `pizza_menu.csv` - 87 items · `customers.csv` - 4,835 loyalty members.
- Deliberate data-quality issues included: duplicates, voided lines, test items, missing values, inconsistent text.

## Architecture
`CSV files → MySQL staging tables (raw text) → cleaning & validation (SQL) → normalised core tables → analysis queries & views → CSV export → Tableau Public dashboard`

**Schema (5 tables):** `pizza_types` (32) → `pizzas` (87) → `order_details` (56,665) ← `orders` (29,765) ← `customers` (4,835), with primary/foreign keys and CHECK constraints.

## Data cleaning (Script 06)
| Issue | Rows | Action |
|---|---|---|
| Exact duplicates | 150 | removed with `ROW_NUMBER()` |
| Voided lines (quantity 0) | 25 | removed |
| Test items not on menu | 6 | removed (anti-join to menu) |
| Inconsistent channel text | 120 | standardised with `CASE` |
| Blank customer id (walk-ins) | 8,355 | kept as `NULL` |
| Missing total_price | 40 | recomputed as quantity × unit price |

Validation: no orphans, no orders without lines, reconciliation difference ₹0.00; raw − clean = 181 rows, fully explained.

## Key KPIs
| Total Revenue | Total Orders | Pizzas Sold | Avg Order Value | Pizzas / Order |
|---|---|---|---|---|
| ₹2,80,23,469 | 29,765 | 60,191 | ₹941.49 | 2.02 |

## Key insights
1. Revenue grew **9.0%** in 2025 (orders +5.6%, AOV +3.2%).
2. **Friday/Saturday** average 50-52 orders/day vs ~34 on Mon/Tue; busiest hour 19:00.
3. **December** is the top month in both years; February the weakest.
4. Top 5 pizzas = **31%** of revenue; bottom 7 of 32 = **4.8%**.
5. Large size = **46%** of revenue; Medium sells the most units.
6. Top 10% of loyalty members generate **56.5%** of member revenue; 945 regulars inactive for 90+ days.

## Recommendations to test
Extra staff for Fri/Sat dinner · Q4 stock-up and February promotion · combo deals on the most frequent pairs (Margherita + Pepperoni) · review the 5 slowest pizzas · Medium→Large upsell · VIP and win-back offers for loyalty members.

## Repository structure
```
PizzaPulse/
├── README.md
├── data/        pizza_sales_raw.csv, pizza_menu.csv, customers.csv
├── sql/         01_create_database.sql ... 14_export_for_tableau.sql
├── scripts/     generate_pizzapulse_data.py
├── tableau/     pizzapulse_order_lines.csv, PizzaPulse_Extract.twbx
├── images/      dashboard_mockup.png, er_diagram.png
└── insights.md
```

## How to reproduce
**Use a fresh environment. Script 01 drops the existing PizzaPulse database. Scripts 02 and 05 recreate tables. Back up existing work first.**

1. Install MySQL 8.0.46, MySQL Workbench and Tableau Desktop Public Edition.
2. Copy the CSVs into MySQL's `secure_file_priv` folder (`SHOW VARIABLES LIKE 'secure_file_priv';`).
3. Adjust paths in scripts 03 and 14 for your server. Run scripts 01–13 in order once. In script 14 select either 14.1 for Workbench export with row limits disabled or 14.2 for server export to a new filename. Use 14.3 for the customer summary.
4. Open `tableau/PizzaPulse_Extract.twbx` (or connect Tableau to `tableau/pizzapulse_order_lines.csv`).

## Limitations
Synthetic data; revenue only (no costs/profit); batch refresh (Tableau Public cannot connect to MySQL, so data is exported as CSV).

## Author
Aryan Prashar · Punjab Engineering College, Chandigarh
