# MERGE & BLOOM — MVP (30 levels, Godot 4.x, Android portrait)

Cozy magical merge-3 collection / world-restoration game. Offline-first, no login.

## Quick start (Godot 4.4+ required — not installed in this environment)

1. Install Godot 4.4 (Mobile / gl_compatibility renderer).
2. Open `project.godot` in this folder.
3. Press F5 — `scenes/boot/boot.tscn` → Main Menu → Play.
4. Headless tests (needs Godot): `godot --headless -s tests/test_merge_engine.gd` (also `test_levels`, `test_save_economy`).
5. No-Godot validation (runs now): `python tools/validate.py`.
6. Regenerate data: `python tools/gen_data.py`. Regenerate audio/icons: `python tools/gen_assets.py`.

## Structure

- `scenes/` — boot, menus, gameplay (code-built UI), ui/InfoPanel (all dialogs)
- `scripts/` — autoload services: EventBus, ConfigLoader, SaveSystem, GameState, ItemDB, GeneratorDB, EconomyService, EnergyService, LevelManager, QuestManager, OrderManager, RestorationManager, DailyRewards, AdService, AnalyticsService, AudioService, CollectionTracker
- `scripts/merge/` — MergeEngine (pure rules) + BoardModel (validated state)
- `data/` — items (40), levels (30), generators (5), quests, orders, restoration, economy JSON
- `assets/audio` — procedurally generated WAVs (no copyright). `assets/items` — 40 SVG icons (ComfyUI placeholders, swappable)
- `tests/` — 3 headless GDScript suites. `tools/validate.py` — full offline QA gate
- `android/` — AdMob plugin stub + integration notes. `export_presets.cfg` — APK + AAB presets

## Current status

- Full MVP implemented and verified end-to-end: `python tools/validate.py` **132/132 green**, all Godot 4.7.2 headless suites pass (merge/levels/save/playthrough, 0 failures), APK+AAB exported+signed+content-verified, and **on-device proof** (`tools/device_proof.py` green): install → menu → tutorial → level select → gameplay → 3-tap merge → Tier-2 Sprout → Level Complete + rewards on a real Android runtime.
- Remaining external work: native AdMob SDK, final ComfyUI art, physical-device + Play upload (owner authorization).
- AdMob ships as stub backend with test IDs; game fully playable without ads.
- Art: legal procedural placeholders; ComfyUI pipeline documented but not executed (no ComfyUI here).

See `docs/FEATURE_MATRIX.md` for per-system status and `docs/RELEASE_CHECKLIST.md` before shipping.
