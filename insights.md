# PizzaPulse - Insights and Recommendations

Every finding below comes from a query in the `sql/` folder (query numbers in brackets). Data: synthetic POS dataset, Jan 2024 - Dec 2025.

## Headline KPIs (Script 08)
- Total revenue ₹28,023,469.00 (≈ ₹2.80 Cr) · Orders 29,765 · Pizzas 60,191 · AOV ₹941.49 · 2.02 pizzas/order · ₹465.58 per pizza
- 2025 vs 2024: revenue +9.03%, orders +5.60%, AOV ₹926.05 → ₹956.11 (8.8)

## Findings
| # | Finding | Query |
|---|---|---|
| 1 | Fri/Sat average 50.0 / 52.0 orders per day vs 34.1 / 33.7 on Mon/Tue | 9.8 |
| 2 | Peaks 12-13h and 18-20h; 19:00 busiest hour (3,979 orders); 15-16h lull | 9.9 |
| 3 | December is the top month both years; February the weakest | 9.3, 9.7 |
| 4 | Delivery 36.7% of orders, Dine-In 34.7%, Takeaway 28.6%; AOV nearly equal across channels | 9.11, 12.9 |
| 5 | Top 5 recipes = 31.1% of revenue; top 18 of 32 = 80.6%; bottom 7 = 4.8% | 10.6 |
| 6 | Best seller by units: Classic Margherita (4,239); by revenue: Tandoori Chicken Tikka (₹18.35 L) | 10.1, 10.2 |
| 7 | Bottom 5: Truffle Supreme 295, Korean Spicy Chicken 368, Sicilian Supreme 417, Garlic Herb Classic 451, Mushroom Truffle 527 | 10.3 |
| 8 | Category share: Classic 30.72%, Chicken 27.20%, Supreme 21.46%, Veggie 20.62% | 10.4 |
| 9 | Large = 46.25% of revenue; Medium sells the most units (23,151) | 10.5 |
| 10 | Most frequent pairs: Margherita + Pepperoni (797 orders), Paneer Tikka + Tandoori Chicken Tikka (791) | 10.8 |
| 11 | Members = 85.3% of revenue; member AOV ₹942.17 vs walk-in ₹937.59 | 11.1 |
| 12 | Repeat rate 68.15%; top 10% of members = 56.49% of member revenue | 11.3, 11.6 |
| 13 | 945 customers with 3+ orders inactive in the last 90 days | 11.11 |
| 14 | Order value right-skewed: median ₹708 vs mean ₹941; 1,559 orders flagged by the IQR rule for review (16% of revenue) | 12.3, 12.5 |
| 15 | Orders grew 6.78% YoY after the July 2025 price rise vs 4.33% before | Ch. 7.5 |

## Recommendations
1. Extra staff for Friday-Saturday dinner and Friday lunch; lean crews Mon-Tue and weekday afternoons.
2. Q4 stock-up and temporary staff; February promotion.
3. Protect top-5 pizza availability; review the bottom 5 (sizes, price, replacement).
4. Combo deals on the most frequent pairs to raise AOV.
5. Medium → Large upsell at checkout.
6. VIP perks for champions; win-back offer for the 945 at-risk regulars; loyalty sign-up for walk-ins.
