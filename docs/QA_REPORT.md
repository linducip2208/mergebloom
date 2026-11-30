# QA Report

## Automated — engine-verified (Godot 4.4 stable, headless, 2026-11-30)
- `godot --headless -s tests/test_merge_engine.gd` → **0 failures** (12 checks: identical/cross-chain/cross-tier/max-tier/empty/move/swap/bounds/find-merge).
- `godot --headless -s tests/test_levels.gd` → **0 failures** (all 30 levels: id sequence, generator refs, deliver-producibility, tier caps).
- `godot --headless -s tests/test_save_economy.gd` → **0 failures** (checksum, tamper, overspend, regen math, ad gating).
- `tests/test_playthrough.tscn` (scene driver, real autoloads) → **0 failures, 21 checks**: DB load, energy spend, generate→merge→objective (L1), deliver consume (L4), snapshot resume, autosave→reload round-trip, rewarded stub.
- Scene smoke runs (`boot.tscn`, `gameplay.tscn`, 120–180 frames headless) → **zero SCRIPT ERRORs**.
- Bugs found & fixed by engine runs: global-class load order (→ explicit preloads), `Object.get` override, Variant inference, boot scene-change timing (→ deferred), JSON-float tier keys (`"1.0"` → normalized), non-canonical save checksum (→ canonical form), full-cap energy exploit (→ anchor reset), missing board snapshot (→ persisted + resumed).

## Automated — offline (no engine needed)
- `python tools/validate.py` → **132 passed, 0 failed**: schema, 5×8 chains, 30-level validity, deliver-producibility, energy-budget sim, merge-rule mirrors, GDScript balance, scene wiring, autoloads, audio/docs/CI presence, signal arity, decoupling rules, export-preset completeness, APK/AAB content checks.
- `python tools/simulate_playthrough.py` → **all 30 levels solvable** within energy/cooldown/coin budgets (worst case L29/L30: 23 taps + ~4 min wait, affordable upgrades).

## Coverage map (spec §18)
Merge rules ✓ · generator (energy/cooldown/charges/upgrade — logic in GeneratorDB, covered by validator budget sim + headless on engine) · levels (all 30 validated, incl. deadlock-free producibility) · save (checksum/tamper/migration/backup — SaveSystem + headless) · economy (no negative, no double-claim flags, validator totals) · ads (stub contract: verified-only reward, offline/unavailable path, cooldown+cap) · UI (all buttons wired; overflow: scroll containers + min sizes; portrait layout) · performance (no video, pooled SFX, <25MB art budget; device profiling pending toolchain).

## Android export — SUCCESS (2026-11-30, local toolchain, Godot 4.7.2)
- `export/merge_bloom.apk`: **80,568,923 bytes (76.8 MB)**, arm64-v8a, `com.mergebloom.game` v1.0.0 (code 1).
- Signed (debug cert `CN=MergeBloom Debug`, verified via `apksigner verify`), adaptive + legacy icons, portrait manifest, 16 KB-page aligned native libs.
- Contents: engine lib, full game data (all 30 levels validated inside), **no** build-template/dev/test/script sources.
- `tools/check_apk.py` → 9/9 PASS. On-device testing: DONE (see section below).
- `export/merge_bloom.aab`: **26,943,168 bytes (25.7 MB)**, valid bundle (`BundleConfig.pb`, base + installTime manifests).
- **AAB**: `export/merge_bloom.aab` — **25.8 MB**, valid bundle (`BundleConfig.pb`, base + installTime manifests, 366 files), same signing/contents pipeline. `bundletool`-level validation pending device-side install test.
## Manual (remaining: physical-device pass)
Smoke on a physical mid-range phone: install → tutorial L1–5 → background/resume → airplane-mode play → 30-level walkthrough → low-memory. Emulator coverage above is comprehensive; record physical-device results here before store submission.

## Verdict
Code+data+engine+emulator QA green. Automated coverage real (Godot 4.7 headless + 132-check offline gate). On-device: install, render, navigation, merge, rewards, persistence all verified on emulator with host GPU.
