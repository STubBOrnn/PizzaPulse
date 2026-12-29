"""
PizzaPulse synthetic dataset generator
======================================
Creates three CSV files in the project root data folder:

  pizza_sales_raw.csv  - one row per order line (point-of-sale export), 2024-2025,
                         with a few deliberate data-quality problems for you to clean
  pizza_menu.csv       - the current menu: one row per pizza (type + size) with today's price
  customers.csv        - loyalty-programme customers

Only the Python standard library is used, so any Python 3.8+ can run it:
    python generate_pizzapulse_data.py

The random seed is fixed, so everyone who runs this script gets exactly the
same files (and therefore exactly the same query results as the guide).
"""
import csv
import os
import random
from datetime import date, datetime, timedelta

SEED = 2024
rng = random.Random(SEED)

OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "data")
os.makedirs(OUT_DIR, exist_ok=True)

START = date(2024, 1, 1)
END = date(2025, 12, 31)
PRICE_CHANGE_DATE = date(2025, 7, 1)          # menu prices rise by about 5% on this day
CLOSED_DAYS = {date(2024, 3, 25), date(2024, 11, 1), date(2025, 3, 14), date(2025, 10, 21)}

# ---------------------------------------------------------------------------
# 1. The menu: 32 pizza types in 4 categories
#    (type id, name, category, ingredients, small-size base price, sizes, popularity weight)
# ---------------------------------------------------------------------------
MENU = [
    ("margherita", "Classic Margherita", "Classic", "Mozzarella, Tomato Sauce, Fresh Basil, Olive Oil", 199, "SMLX", 10),
    ("pepperoni", "Pepperoni Classic", "Classic", "Pepperoni, Mozzarella, Tomato Sauce", 249, "SMLX", 9),
    ("hawaiian", "Hawaiian Delight", "Classic", "Chicken Ham, Pineapple, Mozzarella, Tomato Sauce", 239, "SML", 6),
    ("four_cheese", "Four Cheese", "Classic", "Mozzarella, Cheddar, Parmesan, Gouda", 279, "SML", 5),
    ("farmhouse", "Farmhouse Classic", "Classic", "Onion, Capsicum, Tomato, Mushroom, Mozzarella", 229, "SMLX", 7),
    ("spicy_sausage", "Spicy Sausage", "Classic", "Chicken Sausage, Onion, Red Paprika, Mozzarella", 249, "SML", 4),
    ("cheese_burst", "Cheese Burst Classic", "Classic", "Liquid Cheese Crust, Mozzarella, Tomato Sauce", 289, "ML", 6),
    ("garlic_herb", "Garlic Herb Classic", "Classic", "Roasted Garlic, Oregano, Mozzarella, Herb Butter", 219, "SM", 1.2),
    ("bbq_chicken", "BBQ Chicken", "Chicken", "Grilled Chicken, BBQ Sauce, Onion, Mozzarella", 279, "SMLX", 8),
    ("tandoori_chicken", "Tandoori Chicken Tikka", "Chicken", "Chicken Tikka, Onion, Capsicum, Mint Mayo", 289, "SMLX", 9),
    ("chicken_feast", "Chicken Feast", "Chicken", "Grilled Chicken, Chicken Sausage, Chicken Keema, Onion", 309, "SML", 5),
    ("peri_peri", "Peri Peri Chicken", "Chicken", "Peri Peri Chicken, Red Paprika, Onion, Mozzarella", 289, "SML", 6),
    ("butter_chicken", "Butter Chicken Pizza", "Chicken", "Butter Chicken, Onion, Coriander, Makhani Sauce", 299, "ML", 5),
    ("chicken_pesto", "Chicken Pesto", "Chicken", "Chicken, Pesto Sauce, Sun-dried Tomato, Parmesan", 309, "SM", 1.5),
    ("chicken_alfredo", "Chicken Alfredo", "Chicken", "Chicken, Alfredo Sauce, Mushroom, Spinach", 319, "ML", 2),
    ("korean_chicken", "Korean Spicy Chicken", "Chicken", "Gochujang Chicken, Spring Onion, Sesame, Mozzarella", 319, "SM", 1.0),
    ("paneer_tikka", "Paneer Tikka", "Veggie", "Paneer Tikka, Onion, Capsicum, Tandoori Mayo", 259, "SMLX", 9),
    ("veggie_paradise", "Veggie Paradise", "Veggie", "Golden Corn, Black Olive, Capsicum, Red Paprika", 239, "SML", 6),
    ("mushroom_truffle", "Mushroom Truffle", "Veggie", "Mushroom, Truffle Oil, Mozzarella, Thyme", 299, "SM", 1.3),
    ("corn_cheese", "Corn and Cheese", "Veggie", "Sweet Corn, Mozzarella, Cheddar", 199, "SML", 5),
    ("mediterranean", "Mediterranean Veg", "Veggie", "Feta, Olive, Sun-dried Tomato, Spinach", 279, "SML", 2.5),
    ("spinach_ricotta", "Spinach Ricotta", "Veggie", "Spinach, Ricotta, Garlic, Mozzarella", 269, "SM", 1.4),
    ("paneer_makhani", "Paneer Makhani", "Veggie", "Paneer, Makhani Sauce, Onion, Capsicum", 279, "ML", 5),
    ("garden_fresh", "Garden Fresh", "Veggie", "Tomato, Onion, Capsicum, Baby Corn", 219, "SML", 3),
    ("meat_lovers", "Meat Lovers Supreme", "Supreme", "Pepperoni, Chicken Sausage, Chicken Ham, Grilled Chicken", 349, "MLX", 5),
    ("veg_extravaganza", "Veg Extravaganza", "Supreme", "Onion, Capsicum, Mushroom, Olive, Corn, Jalapeno, Paneer", 319, "MLX", 6),
    ("pepperoni_supreme", "Pepperoni Supreme", "Supreme", "Pepperoni, Mushroom, Onion, Capsicum, Olive", 339, "ML", 4),
    ("mexican_fiesta", "Mexican Fiesta", "Supreme", "Jalapeno, Red Paprika, Onion, Beans, Salsa", 299, "ML", 3),
    ("tikka_supreme", "Tikka Supreme", "Supreme", "Chicken Tikka, Paneer Tikka, Onion, Capsicum, Mint Mayo", 349, "ML", 4),
    ("sicilian_supreme", "Sicilian Supreme", "Supreme", "Salami, Olive, Capers, Mozzarella, Oregano", 359, "ML", 1.1),
    ("bbq_supreme", "BBQ Supreme", "Supreme", "BBQ Chicken, Chicken Sausage, Onion, Corn, Capsicum", 339, "MLX", 3),
    ("truffle_supreme", "Truffle Supreme", "Supreme", "Mushroom, Truffle Oil, Grilled Chicken, Parmesan", 389, "M", 0.8),
]
SIZE_CODE = {"S": "S", "M": "M", "L": "L", "X": "XL"}
SIZE_STEP = {"S": 0, "M": 150, "L": 300, "XL": 450}
SIZE_WEIGHT = {"S": 0.27, "M": 0.32, "L": 0.33, "XL": 0.08}

# pizzas that are often ordered together (used to create realistic combinations)
AFFINITY = {
    "pepperoni": ["margherita", "bbq_chicken"],
    "margherita": ["pepperoni", "farmhouse", "corn_cheese"],
    "paneer_tikka": ["tandoori_chicken", "farmhouse"],
    "tandoori_chicken": ["paneer_tikka", "butter_chicken"],
    "bbq_chicken": ["pepperoni", "peri_peri"],
}


def old_price(type_base, size):
    return type_base + SIZE_STEP[size]


def new_price(p):
    # +5%, rounded to a price ending in 9  (e.g. 499 -> 524 -> 529)
    return int(round(p * 1.05 / 10.0)) * 10 - 1


pizzas = []  # (pizza_id, type_id, name, category, ingredients, size, price_before, price_after, weight)
for tid, name, cat, ingr, base, sizes, w in MENU:
    for s in sizes:
        size = SIZE_CODE[s]
        pid = f"{tid}_{size.lower()}"
        p0 = old_price(base, size)
        pizzas.append((pid, tid, name, cat, ingr, size, p0, new_price(p0), w * SIZE_WEIGHT[size]))
PIZZA_BY_TYPE = {}
for p in pizzas:
    PIZZA_BY_TYPE.setdefault(p[1], []).append(p)
TYPE_WEIGHTS = [(m[0], m[6]) for m in MENU]


def weighted_choice(items, weights):
    return rng.choices(items, weights=weights, k=1)[0]


def pick_pizza(type_id=None):
    if type_id is None:
        type_id = weighted_choice([t for t, _ in TYPE_WEIGHTS], [w for _, w in TYPE_WEIGHTS])
    options = PIZZA_BY_TYPE[type_id]
    return weighted_choice(options, [SIZE_WEIGHT[o[5]] for o in options])


# ---------------------------------------------------------------------------
# 2. How many orders per day?  trend + weekday + month seasonality + noise
# ---------------------------------------------------------------------------
WEEKDAY_MULT = [0.85, 0.84, 0.90, 0.95, 1.25, 1.32, 1.10]           # Mon..Sun
MONTH_MULT = [0.95, 0.90, 1.00, 0.98, 1.00, 0.97, 0.93, 0.96, 0.98, 1.06, 1.05, 1.15]
HOURS = list(range(11, 23))                                           # open 11:00-22:59
HOUR_W_WEEKDAY = [4, 12, 13, 6, 3.5, 3.5, 8, 12, 13, 10, 7, 4]
HOUR_W_WEEKEND = [4, 9, 10, 7, 6, 6, 9, 12, 14, 12, 8, 5]


def orders_for_day(d):
    t = (d - START).days / (END - START).days            # 0 .. 1 over two years
    base = 38.0 * (1 + 0.12 * t)                          # gentle growth
    mult = WEEKDAY_MULT[d.weekday()] * MONTH_MULT[d.month - 1]
    if d.month == 12 and d.day == 31:
        mult *= 1.6                                       # New Year's Eve rush
    if d.month == 2 and d.day == 14:
        mult *= 1.4                                       # Valentine's Day
    lam = base * mult
    return max(0, int(round(rng.gauss(lam, lam ** 0.5))))


def channel_for_hour(h):
    if h in (12, 13, 19, 20):
        w = [0.42, 0.25, 0.33]
    elif h >= 21:
        w = [0.22, 0.20, 0.58]
    else:
        w = [0.30, 0.35, 0.35]
    return weighted_choice(["Dine-In", "Takeaway", "Delivery"], w)


def lines_in_order():
    r = rng.random()
    if r < 0.003:
        return rng.randint(8, 14)          # rare party / office order
    return weighted_choice([1, 2, 3, 4, 5, 6], [50, 28, 12, 6, 2.5, 1.5])


def quantity():
    return weighted_choice([1, 2, 3, 4], [95, 4, 0.8, 0.2])


# ---------------------------------------------------------------------------
# 3. Customers: about 85% of orders come from loyalty members (Pareto-like)
# ---------------------------------------------------------------------------
N_CUSTOMERS = 6000
cust_ids = list(range(1001, 1001 + N_CUSTOMERS))
cust_weight = [1.0 / ((i + 8) ** 0.9) for i in range(N_CUSTOMERS)]
rng.shuffle(cust_weight)
ZONES = ["Koramangala", "Indiranagar", "HSR Layout", "Whitefield", "Jayanagar", "Malleshwaram"]
ZONE_W = [22, 20, 18, 15, 14, 11]
AGE_GROUPS = ["18-24", "25-34", "35-44", "45-54", "55+"]
AGE_W = [24, 38, 21, 11, 6]

# ---------------------------------------------------------------------------
# 4. Generate orders and order lines
# ---------------------------------------------------------------------------
rows = []
first_order = {}
order_id = 0
line_id = 0
d = START
while d <= END:
    if d in CLOSED_DAYS:
        d += timedelta(days=1)
        continue
    n = orders_for_day(d)
    weekend = d.weekday() >= 5
    hw = HOUR_W_WEEKEND if weekend else HOUR_W_WEEKDAY
    times = []
    for _ in range(n):
        h = weighted_choice(HOURS, hw)
        times.append((h, rng.randint(0, 59), rng.randint(0, 59)))
    times.sort()
    for (h, mi, se) in times:
        order_id += 1
        ts = datetime(d.year, d.month, d.day, h, mi, se)
        channel = channel_for_hour(h)
        cust = "" if rng.random() < 0.15 else weighted_choice(cust_ids, cust_weight)
        if cust != "" and cust not in first_order:
            first_order[cust] = d
        k = lines_in_order()
        chosen_types = []
        first = pick_pizza()
        chosen = [first]
        chosen_types.append(first[1])
        while len(chosen) < k:
            prev = chosen[-1][1]
            if prev in AFFINITY and rng.random() < 0.35:
                p = pick_pizza(rng.choice(AFFINITY[prev]))
            else:
                p = pick_pizza()
            if p[0] in [c[0] for c in chosen]:
                continue                   # the same pizza twice becomes a quantity, not a new line
            chosen.append(p)
        for p in chosen:
            line_id += 1
            q = quantity()
            price = p[7] if d >= PRICE_CHANGE_DATE else p[6]
            rows.append([line_id, order_id, cust, ts.strftime("%Y-%m-%d"), ts.strftime("%H:%M:%S"),
                         channel, p[0], p[1], p[2], p[3], p[5], p[4], q, f"{price:.2f}", f"{q * price:.2f}"])
    d += timedelta(days=1)

# ---------------------------------------------------------------------------
# 5. Inject realistic data-quality problems (documented in the guide)
# ---------------------------------------------------------------------------
H = {name: i for i, name in enumerate(["order_details_id", "order_id", "customer_id", "order_date", "order_time",
                                         "order_channel", "pizza_id", "pizza_type_id", "pizza_name", "pizza_category",
                                         "pizza_size", "pizza_ingredients", "quantity", "unit_price", "total_price"])}
idx = list(range(len(rows)))
rng.shuffle(idx)
cursor = 0


def take(n):
    global cursor
    out = idx[cursor:cursor + n]
    cursor += n
    return out


for i in take(40):                       # a) missing total_price
    rows[i][H["total_price"]] = ""
for i in take(90):                       # b) messy category text
    rows[i][H["pizza_category"]] = rng.choice([" " + rows[i][H["pizza_category"]],
                                               rows[i][H["pizza_category"]].upper(),
                                               rows[i][H["pizza_category"]].lower() + " "])
for i in take(120):                      # c) messy channel text
    rows[i][H["order_channel"]] = rng.choice([rows[i][H["order_channel"]].lower(),
                                              rows[i][H["order_channel"]].upper(),
                                              rows[i][H["order_channel"]] + " "])
for i in take(25):                       # d) voided lines with quantity 0
    rows[i][H["quantity"]] = "0"
    rows[i][H["total_price"]] = "0.00"
for i in take(6):                        # e) test lines typed by staff, pizza not on the menu
    rows[i][H["pizza_id"]] = "test_pizza"
    rows[i][H["pizza_type_id"]] = "test"
    rows[i][H["pizza_name"]] = "TEST ITEM - IGNORE"
for i in take(60):                       # f) messy size text
    rows[i][H["pizza_size"]] = rng.choice([" " + rows[i][H["pizza_size"]].lower(), rows[i][H["pizza_size"]] + " "])

dupes = [list(rows[i]) for i in take(150)]  # g) exact duplicate rows (double export)
for drow in dupes:
    rows.insert(rng.randint(0, len(rows)), drow)

# ---------------------------------------------------------------------------
# 6. Write files
# ---------------------------------------------------------------------------
with open(os.path.join(OUT_DIR, "pizza_sales_raw.csv"), "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(list(H.keys()))
    w.writerows(rows)

with open(os.path.join(OUT_DIR, "pizza_menu.csv"), "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["pizza_id", "pizza_type_id", "pizza_name", "pizza_category", "pizza_size",
                "current_price", "pizza_ingredients"])
    for p in pizzas:
        w.writerow([p[0], p[1], p[2], p[3], p[5], f"{p[7]:.2f}", p[4]])

with open(os.path.join(OUT_DIR, "customers.csv"), "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["customer_id", "signup_date", "zone", "age_group"])
    for c in sorted(first_order):
        signup = first_order[c] - timedelta(days=rng.randint(0, 45))
        age = "" if rng.random() < 0.02 else weighted_choice(AGE_GROUPS, AGE_W)
        w.writerow([c, signup.strftime("%Y-%m-%d"), weighted_choice(ZONES, ZONE_W), age])

print("order lines written (incl. duplicates):", len(rows))
print("orders:", order_id, " customers:", len(first_order), " menu items:", len(pizzas))
