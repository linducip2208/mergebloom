# AdMob Integration

## Architecture
Game ↔ `AdService` (interface, stub backend default) ↔ `android/AdMobPlugin.gd` (native boundary). No gameplay file references any SDK.

## Behavior (implemented)
- Rewarded: energy top-up, daily doubling hook, settings bonus. Reward granted ONLY inside verified callback (`result.verified`), never on click.
- Interstitial: natural breaks only (level-complete screen), never mid-merge/tutorial; cooldown 180s + 4/day cap (central settings `ads/*`); consent-gated.
- Test IDs used (Google official samples); production IDs must be injected at release — never hardcoded.

## Status: NATIVE INTEGRATED (Poing v5.1.0, Godot 4.7.2 template) + stub fallback
AdService.backend auto-selects "native" when the PoingGodotAdMob singleton exists (Android export with plugin); otherwise the stub simulates the full contract. Runtime flow (Google test IDs in dev): boot -> UMP consent update -> consent form if required -> MobileAds.initialize -> preload rewarded + interstitial. Rewarded: RewardedAdLoader -> show(reward_listener) -> grant ONLY on OnUserEarnedReward -> destroy on dismiss/fail. Interstitial: InterstitialAdLoader, shown only at natural breaks (180s cooldown, 4/day cap).
Production cutover: fill PROD_*_ID in AdService, register the real app ID in the AdMob console, run the UMP geography test. Never ship test IDs.
UMP consent flow: native form via UserMessagingPlatform; privacy panel has a re-check button. Stub backend keeps full offline playability.
