# Economy Balance

Config: `data/economy/economy.json` + `gameplay/*` settings in `project.godot`.

## Resources
- Energy: cap 100, +1 per 180s, persisted timestamp, backwards-clock safe. Generator costs 1–3. Objectives simulated to fit within cap + regen + quest/ad top-ups (validator §3–4).
- Coins: ~10,430 total across 30 level rewards + quest/order income. Sinks: generator upgrades (100×level). Never required to complete a level.
- Gems: premium, earned via 15+ level rewards + quests (~100 total). Optional accelerators only. No gem paywall by design (no gem costs exist on the completion path).

## 30-level simulation
Worst case (L29/L30, tier 6): 3^5=243 T1 taps ÷ ~3 (gen output scaling + seed kit) ≈ 70–80 generates × 3⚡ ≈ 240⚡ ≈ cap + full regen cycle + one rewarded ad. Acceptable for a finale; earlier levels fit in a single session. See `tools/validate.py`.

## Anti-exploit
Ledger mutations only via services; quest claim-once flags; order delivery consumes items; energy regen clamps negative clock deltas; save checksum detects tampering.
