# Release Checklist

- [x] `python tools/validate.py` exits 0 (verified 2026-11-30: 135/135)
- [x] Godot headless suites green (CI): test_merge_engine, test_levels, test_save_economy + playthrough 21 checks, 0 failures on Godot 4.4 (CI image); scene smokes boot/gameplay zero SCRIPT ERRORs
- [ ] 30-level device walkthrough, no deadlocks (record in QA_REPORT.md)
- [ ] Background/resume + airplane-mode + low-memory pass
- [ ] Final art swap per ASSET_MANIFEST (or accept placeholders explicitly)
- [ ] AdMob: replace test IDs, native plugin, UMP geography test, consent revocation path
- [ ] Privacy policy URL (placeholder marked in InfoPanel privacy text)
- [ ] Version bump + changelog, release keystore via CI secrets (never committed)
- [ ] APK size + startup + FPS recorded
- [ ] Play upload ONLY with owner authorization
