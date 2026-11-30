# Feature Matrix

| System | Status | Evidence |
|---|---|---|
| Merge 3 engine (pure, tested) | COMPLETE | `scripts/merge/merge_engine.gd`, `tests/test_merge_engine.gd` |
| Board 7x8, drag+tap, validation | COMPLETE | gameplay + BoardModel; tap/drag verified on-device (`tools/device_proof.py`) |
| Touch input (emulated+real, dedup) | COMPLETE | MergeItemView: children MOUSE_FILTER_IGNORE, 500ms same-tap dedup; verified on-device |
| 5 chains x 8 tiers (40 items) | COMPLETE | `data/items/items.json`, 40 SVGs |
| Generators (5, cooldown/charges/upgrade) | COMPLETE | `scripts/generators/generator_db.gd` |
| Energy (regen, clock-skew safe) | COMPLETE | `scripts/economy/energy_service.gd` |
| Coins/gems ledger | COMPLETE | `scripts/economy/economy_service.gd` |
| 30 levels data-driven | COMPLETE | `data/levels/levels.json`, `tests/test_levels.gd` |
| Level unlock/progression | COMPLETE | LevelManager |
| Objectives (collect/deliver) | COMPLETE | gameplay + OrderManager |
| Quests (6, claim-once) | COMPLETE | QuestManager |
| Orders (8, consume-on-deliver) | COMPLETE | OrderManager |
| World restoration (5 areas) | COMPLETE | RestorationManager |
| Daily rewards (7-day) | COMPLETE | DailyRewards |
| Collection book | COMPLETE | CollectionTracker + InfoPanel |
| Save/load versioned+checksum+backup | COMPLETE | SaveSystem (canonical checksum, round-trip tested in-engine), `tests/test_save_economy.gd` |
| Board resume after close | COMPLETE | snapshot persisted on change, restored on level entry, covered in playthrough test |
| Main menu / level select / HUD / pause | COMPLETE | scenes/menus, gameplay |
| Tutorial overlays | COMPLETE | level `tutorial` flags + InfoPanel |
| Settings / privacy / consent | COMPLETE | InfoPanel; `android/AdMobPlugin.gd` stub |
| Rewarded ads (native Poing v5.1 + stub) | PROVEN LOADING, show-capture in progress | AdService auto-selects native when PoingGodotAdMob exists; UMP flow + verified-only rewards; test IDs in dev; `rewarded LOADED and ready` on-device, settings watch-ad wired (QA_REPORT 2026-12-01) |
| Interstitial ads (native + stub) | COMPLETE (test ads) | Same backend; shown only at natural breaks |
| Audio music+SFX+mute | COMPLETE | 9 generated WAVs, AudioService |
| Merge/spawn/reward animations | COMPLETE | pop_in/flash_merge tweens, chest via InfoPanel |
| Analytics abstraction+local log | COMPLETE | AnalyticsService |
| Automated tests | COMPLETE | 4 headless suites (merge/levels/save/playthrough, 0 failures) + `tools/validate.py` 132/132 + `tools/device_proof.py` on-device |
| On-device E2E | COMPLETE | install → menu → tutorial → levels → gameplay merge → ★★★ complete + rewards, generator, save/resume (screenshots in `export/`) |
| Android APK/AAB export | COMPLETE | APK 76.8MB signed + AAB 25.7MB valid bundle, contents verified (`tools/check_apk.py` 9/9), 16KB-aligned native libs |
| Final ComfyUI art | NOT IMPLEMENTED | placeholders shipped; pipeline documented |

Legend: COMPLETE = implemented + validated. PARTIAL = works with documented limits. BLOCKED = external dependency. NOT IMPLEMENTED = out of MVP/toolchain scope.
