# QA Report

## Automated — engine-verified (Godot 4.7.2 stable, headless, 2026-11-30)
- Re-verified 2026-11-30 on this machine with Godot **4.4 stable** (`toolchain/`, CI image version):
- `godot --headless -s tests/test_merge_engine.gd` → **0 failures**.
- `godot --headless -s tests/test_levels.gd` → **0 failures** (all 30 levels).
- `godot --headless -s tests/test_save_economy.gd` → **0 failures**.
- `tests/test_playthrough.tscn` → **0 failures, 21 checks** (DB, energy, generate→merge, L1/L4 deliver, snapshot resume, autosave→reload, rewarded stub).
- Scene smokes (`boot.tscn` 60f, `gameplay.tscn` 120f) → **zero SCRIPT ERRORs** (only benign headless-quit warnings).
- Found & fixed during re-verify: `gameplay.gd:200` type-inference parse error (snapshot fix side-effect) — explicit `Dictionary` type; import + gameplay smoke clean after fix.
- `godot --headless -s tests/test_merge_engine.gd` → **0 failures** (12 checks: identical/cross-chain/cross-tier/max-tier/empty/move/swap/bounds/find-merge).
- `godot --headless -s tests/test_levels.gd` → **0 failures** (all 30 levels: id sequence, generator refs, deliver-producibility, tier caps).
- `godot --headless -s tests/test_save_economy.gd` → **0 failures** (checksum, tamper, overspend, regen math, ad gating).
- `tests/test_playthrough.tscn` (scene driver, real autoloads) → **0 failures, 21 checks**: DB load, energy spend, generate→merge→objective (L1), deliver consume (L4), snapshot resume, autosave→reload round-trip, rewarded stub.
- Scene smoke runs (`boot.tscn`, `gameplay.tscn`, 120–180 frames headless) → **zero SCRIPT ERRORs**.
- Bugs found & fixed by engine runs: global-class load order (→ explicit preloads), `Object.get` override, Variant inference, boot scene-change timing (→ deferred), JSON-float tier keys (`"1.0"` → normalized), non-canonical save checksum (→ canonical form), full-cap energy exploit (→ anchor reset), missing board snapshot (→ persisted + resumed).

## Automated — offline (no engine needed)
- `python tools/validate.py` → **135 passed, 0 failed** (re-run 2026-11-30 on this machine: schema, 5×8 chains, 30-level validity, deliver-producibility, energy-budget sim, merge-rule mirrors, GDScript balance, scene wiring, autoloads, audio/docs/CI presence, signal arity, decoupling rules, export-preset completeness, APK/AAB content checks).
- `python tools/simulate_playthrough.py` → **all 30 levels solvable** (failed: []; worst case L29/L30 taps + ~4 min wait, affordable upgrades).

## Coverage map (spec §18)
Merge rules ✓ · generator (energy/cooldown/charges/upgrade — logic in GeneratorDB, covered by validator budget sim + headless on engine) · levels (all 30 validated, incl. deadlock-free producibility) · save (checksum/tamper/migration/backup — SaveSystem + headless) · economy (no negative, no double-claim flags, validator totals) · ads (stub contract: verified-only reward, offline/unavailable path, cooldown+cap) · UI (all buttons wired; overflow: scroll containers + min sizes; portrait layout) · performance (no video, pooled SFX, <25MB art budget; device profiling pending toolchain).

## Android export — SUCCESS (2026-11-30, local toolchain, Godot 4.7.2)
- `export/merge_bloom.apk`: **80,568,923 bytes (76.8 MB)**, arm64-v8a, `com.mergebloom.game` v1.0.0 (code 1).
- Signed (debug cert `CN=MergeBloom Debug`, verified via `apksigner verify`), adaptive + legacy icons, portrait manifest, 16 KB-page aligned native libs.
- Contents: engine lib, full game data (all 30 levels validated inside), **no** build-template/dev/test/script sources.
- `tools/check_apk.py` → 9/9 PASS. On-device testing: DONE (see section below).
- `export/merge_bloom.aab`: **26,943,168 bytes (25.7 MB)**, valid bundle (`BundleConfig.pb`, base + installTime manifests).
- **AAB**: `export/merge_bloom.aab` — **25.8 MB**, valid bundle (`BundleConfig.pb`, base + installTime manifests, 366 files), same signing/contents pipeline. `bundletool`-level validation pending device-side install test.

## On-device E2E — re-verified (2026-12-01, this machine, emulator mb_host + host GPU RTX 4060)
- Rebooted AVD with `-gpu host` (gfxstream, OpenGL ES 3.0): canvas shaders link, game renders. (Software-GPU instance hits the known SwiftShader uniform-cap limitation — emulator-only, see KNOWN_ISSUES.)
- `tools/device_smoke.py` → all PASS (online, install, launch, menu screenshot, no native crashes, memory sane).
- Full loop on `export/merge_bloom.apk` (shipped debug artifact): menu → Play → L1 board → 3-tap merge at measured cell coords → Tier-2 Sprout → objective 1/1 → **Level Complete ★★★, Reward 50/0/10** → **native AdMob interstitial TEST ad served at natural break, closed via X** → kill + relaunch → progress persisted (Level 2, 7/30, 850 coins). Screenshots: `export/smoke_host*.png`.
- NOTE: device proof ran against the pre-fix debug APK; the 9 subsequent code fixes are covered by headless suites + static audit. Re-export from current source pending JDK 17 + 4.4 export templates (downloading to `toolchain/`).
## On-device E2E — portrait rebuild (2026-12-01, emulator mb_pixel SDK 34 + mb_test)
- Root-caused the landscape lock: `project.godot` had `window/handheld/orientation="portrait"` (Godot 3 string form). Godot 4 reads this setting as INT, so the string cast to 0 = landscape and the manifest shipped `screenOrientation=0`. Fixed to `window/handheld/orientation=1`; rebuilt APK now ships `screenOrientation=1` (verified via aapt2) and runs rotation 0, app 1080x2201 portrait.
- Portrait exposed a real UI bug: main-menu VBox used `PRESET_CENTER` (top-left anchored at screen center → right half cut off). Fixed with a full-rect CenterContainer; menu verified centered via screenshot.
- Merge→complete→interstitial full cycle re-verified in portrait: fresh L1 board (3× T1 seeds) → 3 taps → T2 Sprout, objective 1/1 → Level Complete ★★★ → `showing interstitial (level_complete)` in logcat → real Google test interstitial rendered full-screen → dismissed via system Back → reloaded (`interstitial LOADED and ready`), back to game intact. Screenshots: `export/smoke_backkey.png` (+ `smoke_game0/g1` interstitial open/close pair).
- Rewarded: `rewarded LOADED and ready` on every launch; settings "Watch ad for +30" path reached. Full show+grant still to be captured (see blockers).
- Blockers (environment, not app): (1) this machine's emulator-5554 is shared with a WA-Sender tool (`wasender_test` AVD) — it rebooted the emulator mid-run and `deletePackageX`-uninstalled our app; moved device work to a dedicated `mb_test` AVD on port 5584 (1080x2400, -memory 2048). (2) Fresh emulator Chrome/WebView first-run shows a "Welcome to Chrome" page inside the ad WebView and swallows taps; complete Chrome setup (or reuse a warmed emulator) before ad E2E. (3) Screenshot eyeballing is unreliable — always measure control positions programmatically before tapping (Continue bar text was at y≈980, menu row at y≈2200 in 1080x2400 space). (4) A stray Godot export from a prior session (Temp\godot472, started 00:20, wedged 1h+) was killed so it could not clobber `export/merge_bloom.apk`; `android/build` + `.build_version` reinstalled clean to 4.7.2.stable after a duplicate-resource failure from stale artifacts.
- Rewarded lifecycle fix (2026-12-01): first native show played the test video to the "Reward granted" end card, but the +30 never landed — logcat had `showing` with no reward line and the save stayed 100/100. `AdService.show_rewarded` now retains the `OnUserEarnedRewardListener` in a member, wires `FullScreenContentCallback` (destroy + IDLE + preload on dismiss/fail), and logs `rewarded EARNED (verified)` / `DISMISSED` / `show FAILED`. Retest on mb_test: `show_rewarded: showing (settings_bonus)` → `rewarded EARNED (verified)` → `rewarded DISMISSED` → `rewarded LOADED and ready`. Grant check CLOSED (dedicated mb_test AVD, energy drained 88 → 64 via generator taps): second watch produced the same show → EARNED → DISMISSED logcat sequence, the save moved 64 → 94 (+30, no clamp), and the menu HUD refreshed live to ⚡94 via the new `energy_changed` hookup. Screenshots: `export/smoke_w1.png` (rewarded end card with SDK "Reward granted"), `export/smoke_w2.png` (settings + ⚡94 HUD).
## Manual (remaining: physical-device pass)
Smoke on a physical mid-range phone: install → tutorial L1–5 → background/resume → airplane-mode play → 30-level walkthrough → low-memory. Emulator coverage above is comprehensive; record physical-device results here before store submission.

## Verdict
Code+data+engine+emulator QA green. Automated coverage real (Godot 4.7 headless + 132-check offline gate). On-device: install, render, navigation, merge, rewards, persistence all verified on emulator with host GPU.
