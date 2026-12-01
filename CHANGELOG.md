# Changelog — Merge & Bloom

## [1.0.0] — 2026-11-30 (MVP, code 1)
### Added
- Merge-3 core on 7×8 board (drag + tap, 500ms dedup), 5 chains × 8 tiers (40 items, SVG placeholders).
- 30 data-driven levels with tutorials, objectives (collect/deliver), rewards; level select + progression.
- Generators (5, cooldown/charges/upgrade), energy (regen, clock-skew safe), coins/gems ledger.
- Quests (6), orders (8), world restoration (5 areas), daily rewards (7-day), collection book.
- Save v3 (versioned + canonical FNV-1a checksum + atomic replace + backup restore), board snapshot resume.
- Rewarded + interstitial ads (Poing v5.1 native + stub fallback, test IDs, verified-only rewards, 180s cooldown + 4/day cap, UMP consent + revocation).
- Audio (9 procedural WAVs), merge/spawn animations, analytics local log, settings/privacy panels.
- Offline QA: `tools/validate.py`, `tools/simulate_playthrough.py`, 4 headless Godot suites; Android APK (76.8 MB) + AAB (25.7 MB) exported, signed, content-verified, on-device E2E green.
### Fixed
- Board-cell tap mapping (stretch transform), MergeItem mouse-filter + emulated double-delivery dedup.
- Save checksum canonicalization (JSON float/int + key order round-trip), full-cap energy exploit anchor reset.
- Global-class load order, `Object.get` override, boot scene-change timing, tier key `"1.0"` normalization.

## [Unreleased] — Play release cut
### Fixed (static audit 2026-11-30 + device proof 2026-12-01, no engine needed unless noted)
- CRITICAL progression: `Array in/has` uses strict typed compare (`1 in [1.0]` → false), so every save reload (JSON floats) locked all levels past L1. Fixed by normalizing `completed_levels` to int on load (`save_system.gd`); verified in-engine + on device.
- Save backup-restore path now uses canonical checksum (was non-canonical → valid backups rejected).
- Drag-onto-same merge now always consumes 3 distinct cells (was duplicate-index risk).
- Generator `produce` returns `no_result_item` for unknown chain (was placing empty item id).
- Merge glyph index clamped 1..8 (was crash risk on tier ≤ 0).
- Rewarded ads blocked when consent DENIED; energy-grant callbacks require `verified`.
- `export_presets.cfg` export paths fixed to `export/` (were `../export/`); `ANDROID_BUILD.md` + `QA_REPORT.md` version refs aligned to Godot 4.7.2.
### Must do (owner-gated)
- [ ] Replace AdMob test IDs with production IDs (AdMob console app + units); UMP geography test.
- [ ] Host privacy policy, replace `<owner-email-placeholder>` + link URL in Play listing and InfoPanel.
- [ ] Create separate release keystore via CI secrets (never commit); bump `version/code` + `version/name`.
- [ ] Final ComfyUI art swap per `docs/ASSET_MANIFEST.md` (or accept placeholders explicitly).
- [ ] Physical-device pass: 30-level walkthrough, background/resume, airplane-mode, low-memory; record APK size + startup + FPS in QA_REPORT.
- [ ] Play upload ONLY with owner authorization.
