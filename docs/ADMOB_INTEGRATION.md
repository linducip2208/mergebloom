# AdMob Integration

## Architecture
Game ↔ `AdService` (interface, stub backend default) ↔ `android/AdMobPlugin.gd` (native boundary). No gameplay file references any SDK.

## Behavior (implemented)
- Rewarded: energy top-up, daily doubling hook, settings bonus. Reward granted ONLY inside verified callback (`result.verified`), never on click.
- Interstitial: natural breaks only (level-complete screen), never mid-merge/tutorial; cooldown 180s + 4/day cap (central settings `ads/*`); consent-gated.
- Test IDs used (Google official samples); production IDs must be injected at release — never hardcoded.

## Status: PARTIAL (stub backend; native path toolchain-ready)
Android toolchain verified (JDK 17, SDK android-34, Gradle export working). Remaining native work: add the Godot Mobile Ads plugin files under `android/`, wire the UMP form, swap `AdService.backend` to `"native"`, inject production IDs. Stub backend simulates the full callback contract so all flows are testable today. Game is fully playable offline with zero ads.
UMP consent flow: UI implemented (privacy panel); real UMP form requires the native SDK.
