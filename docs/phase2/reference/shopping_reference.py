"""Reference implementation of the shopping-list rules in 03_shopping_list.md.
Usage: shopping_reference.py plan.json recipes.json START_WEEK N_WEEKS [--people N] [--freezer] [--home-curd]
Covers whole plan weeks; the app maps dates to plan weeks with the plan clock."""
import argparse, json, math
from collections import defaultdict

ap = argparse.ArgumentParser()
ap.add_argument("plan"); ap.add_argument("recipes"); ap.add_argument("start_week", type=int); ap.add_argument("n_weeks", type=int)
ap.add_argument("--people", type=int, default=1); ap.add_argument("--freezer", action="store_true"); ap.add_argument("--home-curd", action="store_true")
a = ap.parse_args()
plan = json.load(open(a.plan)); rc = json.load(open(a.recipes))
start_week, n_weeks = a.start_week, a.n_weeks
ING, FOODS = rc["ingredients"], rc["foods"]
ADD31 = {"roti (lunch)": ("lunch", "roti"), "roti or bhakri (dinner)": ("dinner", "roti"), "banana (pre-gym)": ("pre", "banana")}

def week_need(week):
    need = defaultdict(float)
    for day, slots in plan["mealPlan"].items():
        foods = [f for items in slots.values() for f in items]
        if week >= 31:
            foods += [ADD31[a][1] for a in plan["mealPlanWeek31Add"]]
        for f in foods:
            for it in FOODS[f]["ingredients"]:
                need[it["id"]] += it["qty"] * a.people
    if a.home_curd:
        need["curd"] += 2 * need.pop("hung_curd", 0)
        need["milk"] += need.pop("curd", 0)
    return need

def shelf(k):
    if a.freezer and k in ("chicken_breast", "fish"): return "short"
    return ING[k]["shelfLife"]

from itertools import product
def best_packs(qty, sizes):
    """Mix of pack sizes covering qty with least waste, then fewest packs."""
    best = None
    ranges = [range(0, math.ceil(qty / s - 1e-9) + 1) for s in sizes]
    for combo in product(*ranges):
        tot = sum(c * s for c, s in zip(combo, sizes))
        if tot + 1e-9 < qty: continue
        key = (tot - qty, sum(combo))
        if best is None or key < best[0]: best = (key, combo)
    return [(c, s) for c, s in zip(best[1], sizes) if c]

def buy(qty, ing):
    u = ing["unit"]
    if ing["looseStep"]:
        st = ing["looseStep"]; q = math.ceil(qty / st - 1e-9) * st
        return fmt_qty(q, u) + " loose", q - qty, q
    packs = best_packs(qty, ing["packSizes"]); tot = sum(c * s for c, s in packs)
    return " + ".join(f"{c} x {fmt_qty(s, u)}" for c, s in packs), tot - qty, tot

def fmt_qty(q, unit):
    if unit == "g" and q >= 1000: return f"{q/1000:.2f} kg".replace(".00", "")
    if unit == "ml" and q >= 1000: return f"{q/1000:.2f} L".replace(".00", "")
    return f"{q:.0f} {unit}" if unit in ("g", "ml") else f"{math.ceil(q - 1e-9)} {unit}"

weeks = list(range(start_week, start_week + n_weeks))
per_week = {w: week_need(w) for w in weeks}
total = defaultdict(float)
for w in weeks:
    for k, v in per_week[w].items(): total[k] += v

stock, topups, pantry = [], [], []
for k, q in sorted(total.items(), key=lambda x: (ING[x[0]]["category"], ING[x[0]]["name"])):
    ing = ING[k]
    if ing["category"] == "spices":
        pantry.append((ing["name"], fmt_qty(q, ing["unit"]))); continue
    sl = shelf(k)
    if n_weeks == 1 or sl == "long" or (sl == "short" and n_weeks <= 2):
        b, waste, tot = buy(q, ing)
        flag = "  <-- low use: consider swapping" if not ing["minor"] and sl != "long" and tot > 0 and waste / tot > 0.6 else ""
        stock.append((ing["category"], ing["name"], fmt_qty(q, ing["unit"]), b + flag))
    else:
        # perishable in a multi-week list: buy per week (fresh) or per 2 weeks (short),
        # using the real amount for each chunk (menus change at week 31)
        every = 1 if sl == "fresh" else 2
        chunks = []
        for i in range(0, n_weeks, every):
            ws = weeks[i:i + every]
            chunks.append((ws[0], sum(per_week[w].get(k, 0) for w in ws)))
        parts, flag = [], ""
        for w0, cq in chunks:
            if cq <= 0: parts.append((w0, "none")); continue
            b, waste, tot = buy(cq, ing)
            if not ing["minor"] and tot > 0 and waste / tot > 0.6: flag = "  <-- low use: consider swapping"
            parts.append((w0, f"{fmt_qty(cq, ing['unit'])} -> {b}"))
        if len({p for _, p in parts}) == 1:
            topups.append((ing["category"], ing["name"], f"every {every} wk:", parts[0][1] + flag))
        else:
            topups.append((ing["category"], ing["name"], f"every {every} wk:", "; ".join(f"wk {w}: {p}" for w, p in parts) + flag))

print(f"# Weeks {weeks[0]}-{weeks[-1]} ({n_weeks} wk)")
print("## Buy now"); [print(" |", *r) for r in stock]
if topups: print("## Fresh top-ups"); [print(" |", *r) for r in topups]
print("## Spices / pantry check"); print(", ".join(f"{a} ({b})" for a, b in pantry))
