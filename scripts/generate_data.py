from pathlib import Path
import numpy as np
import pandas as pd

rng = np.random.default_rng(42)
OUT = Path(__file__).resolve().parent.parent / "data"
OUT.mkdir(exist_ok=True)
months = pd.date_range("2025-12-01", periods=12, freq="MS")

cats = {"Atasan": (79, 249), "Bawahan": (119, 349), "Dress": (149, 449),
        "Sepatu": (199, 699), "Aksesori": (39, 149)}
products, pid = [], 1
for cat, (lo, hi) in cats.items():
    for i in range(1, 21):
        products.append((pid, f"{cat} {i:02d}", cat, int(rng.integers(lo, hi + 1)) * 1000))
        pid += 1
products = pd.DataFrame(products, columns=["product_id", "product_name", "category", "price"])
price = dict(zip(products.product_id, products.price))

users, events, orders, items = [], [], [], []
uid = sid = oid = eid = 0
for m_idx, month in enumerate(months):
    for _ in range(700 + 90 * m_idx):
        uid += 1
        signup = month + pd.Timedelta(days=int(rng.integers(0, month.days_in_month)))
        device = rng.choice(["Android", "iOS"], p=[0.62, 0.38])
        users.append((uid, signup.date(), device,
                      rng.choice(["Instagram", "TikTok", "Referral", "Organic"], p=[.3, .3, .15, .25]),
                      rng.choice(["Jakarta", "Bandung", "Surabaya", "Medan", "Yogyakarta"], p=[.4, .18, .2, .12, .1])))
        loyalty = rng.gamma(2.0, 0.5)
        quality = 0.6 if signup >= pd.Timestamp("2026-06-01") else 1.0
        for k, active_month in enumerate(months[m_idx:]):
            if k > 0:
                p = min(0.9, 0.48 * (0.82 ** (k - 1)) * loyalty * quality)
                if rng.random() > p:
                    continue
            first_day = signup.day if k == 0 else 1
            n_sessions = 1 + rng.poisson(1.6 if k == 0 else 1.2)
            for _ in range(n_sessions):
                sid += 1
                day = int(rng.integers(first_day, active_month.days_in_month + 1))
                t = active_month + pd.Timedelta(days=day - 1, seconds=int(rng.integers(6 * 3600, 23 * 3600)))
                product = int(rng.integers(1, len(products) + 1))

                def log(kind, when, method=None):
                    global eid
                    eid += 1
                    events.append((eid, sid, uid, product, kind, when, device, method))

                log("view_product", t)
                if rng.random() > 0.45:
                    continue
                t += pd.Timedelta(seconds=int(rng.integers(20, 300)))
                log("add_to_cart", t)
                if rng.random() > 0.66:
                    continue
                t += pd.Timedelta(seconds=int(rng.integers(20, 400)))
                method = str(rng.choice(["E-Wallet", "Virtual Account", "Kartu", "COD"], p=[.45, .30, .15, .10]))
                log("checkout", t, method)
                pay = 0.82
                if device == "Android" and method == "E-Wallet" and t >= pd.Timestamp("2026-08-01"):
                    pay = 0.25
                if rng.random() > pay:
                    continue
                t += pd.Timedelta(seconds=int(rng.integers(30, 600)))
                log("payment_success", t, method)
                oid += 1
                basket = [product]
                for _ in range(rng.choice([0, 1, 2], p=[.7, .22, .08])):
                    extra = int(rng.integers(1, len(products) + 1))
                    if extra not in basket:
                        basket.append(extra)
                total = 0
                for prod in basket:
                    qty = int(rng.choice([1, 2], p=[.88, .12]))
                    items.append((oid, prod, qty, price[prod]))
                    total += qty * price[prod]
                orders.append((oid, sid, uid, t, total))

users = pd.DataFrame(users, columns=["user_id", "signup_date", "device", "channel", "city"])
events = pd.DataFrame(events, columns=["event_id", "session_id", "user_id", "product_id", "event_type", "event_time", "device", "payment_method"])
dupes = events.sample(frac=0.005, random_state=7)
events = pd.concat([events, dupes]).sort_values(["event_time", "event_id"])
orders = pd.DataFrame(orders, columns=["order_id", "session_id", "user_id", "order_time", "total_amount"])
items = pd.DataFrame(items, columns=["order_id", "product_id", "quantity", "unit_price"])

for name, df in [("users", users), ("products", products), ("orders", orders),
                 ("order_items", items), ("events", events)]:
    df.to_csv(OUT / f"{name}.csv", index=False)
    print(f"{name}: {len(df):,} rows")
