"""Playthrough simulator: proves all 30 levels solvable within economy budget.
Mirrors gameplay.gd seed kit + GeneratorDB output scaling + EnergyService math.
Exit 0 = every level completable; prints per-level taps/energy/wait/coins."""
import json, os, sys
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
items = json.load(open(os.path.join(ROOT, "data/items/items.json")))["items"]
levels = json.load(open(os.path.join(ROOT, "data/levels/levels.json")))["levels"]
gens = {g["generator_id"]: g for g in json.load(open(os.path.join(ROOT, "data/generators/generators.json")))["generators"]}
orders = json.load(open(os.path.join(ROOT, "data/quests/orders.json")))["orders"]
by_id = {i["item_id"]: i for i in items}
order_by_level = {}
for o in orders:
    order_by_level.setdefault(o["level_id"], []).append(o)

def out_tier(gen_level):
    return min(4, 1 + (gen_level - 1) // 2)

def upgrade_cost_to(target):
    return sum(100 * l for l in range(1, target))  # 100*lvl per upgrade step

def seed_kit(level):
    """Mirror of gameplay.gd _seed_items(). Returns Counter of (chain,tier)."""
    o = level["objective"]
    if o["type"] == "deliver":
        chain = by_id[o["item_id"]]["chain_id"]
        need_tier = 3
    else:
        chain = o["chain"]
        need_tier = o["tier"]
    inv = Counter({(chain, 1): 3})
    for t in (need_tier - 2, need_tier - 3):
        if t >= 2:
            inv[(chain, t)] += 1
    return inv

def merges_needed(have, chain, target_tier, count, gen_tier):
    """Greedy: returns (generates_of_gen_tier, max_concurrent_items)."""
    inv = Counter(have)
    gen = 0
    peak = sum(inv.values())
    def merge_all():
        changed = True
        while changed:
            changed = False
            for (c, t), n in list(inv.items()):
                while inv[(c, t)] >= 3 and t < 8:
                    inv[(c, t)] -= 3
                    inv[(c, t + 1)] += 1
                    changed = True
    merge_all()
    have_target = sum(n for (c, t), n in inv.items() if c == chain and t >= target_tier)
    while have_target < count:
        inv[(chain, gen_tier)] += 1
        gen += 1
        peak = max(peak, sum(inv.values()))
        merge_all()
        have_target = sum(n for (c, t), n in inv.items() if c == chain and t >= target_tier)
        if gen > 5000:
            raise RuntimeError("runaway generation")
    return gen, peak

coins = 500
fails = []
total_wait = 0
print(f"{'Lv':>3} {'objective':<28} {'gen':>4} {'taps':>5} {'energy':>7} {'wait':>7} {'coins':>6}")
for lv in levels:
    lid = lv["id"]
    o = lv["objective"]
    chain = by_id[o["item_id"]]["chain_id"] if o["type"] == "deliver" else o["chain"]
    tier = by_id[o["item_id"]]["tier"] if o["type"] == "deliver" else o["tier"]
    need = o["qty"]
    gid = [g for g in lv["generators"] if gens[g]["chain_id"] == chain][0]
    g = gens[gid]
    # choose cheapest generator level whose energy fits budget (coins permitting)
    chosen = None
    for gl in range(1, 12):
        if upgrade_cost_to(gl) > coins and gl > 1:
            break
        try:
            gen_count, peak = merges_needed(seed_kit(lv), chain, tier, need, out_tier(gl))
        except RuntimeError:
            continue
        energy = gen_count * g["energy_cost"]
        cycles = (gen_count + g["max_charges"] - 1) // g["max_charges"] if gen_count else 1
        wait = (cycles - 1) * g["cooldown_s"]
        budget = 100 + wait / 180.0 + 30  # cap + regen-while-waiting + one ad
        if energy <= budget and peak <= 56:
            chosen = (gl, gen_count, energy, wait, peak)
            break
    if chosen is None:
        fails.append(lid)
        print(f"{lid:>3} FAILED")
        continue
    gl, gen_count, energy, wait, peak = chosen
    coins -= upgrade_cost_to(gl)
    total_wait += wait
    coins += lv["reward"]["coins"]
    for oo in order_by_level.get(lid, []):
        coins += oo["reward"]["coins"]
    label = f"{need}x {chain} T{tier}"
    print(f"{lid:>3} {label:<28} L{gl:<3} {gen_count:>5} {energy:>7.0f} {wait / 60:>6.1f}m {coins:>6.0f}")

print(f"\nlevels failed: {fails}")
print(f"total cooldown waiting across 30 levels: {total_wait / 3600:.1f}h (spread over days of casual play)")
sys.exit(1 if fails else 0)
