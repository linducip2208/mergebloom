extends Node
## AdMob integration boundary — IMPLEMENTED natively via the
## Poing Studios godot-admob-plugin v5.1.0 (Godot 4.7.2 template).
##
## Install (documented, reproducible):
##  1. Copy `addons/admob` from the plugin release into the project
##     (sample/ and csharp/ omitted — GDScript-only game).
##  2. Extract `android-template-v4.7.2.zip` into `addons/admob/android/bin/`
##     (core `ads/` network only; no mediation adapters bundled).
##  3. Enable the AdMob editor plugin (project.godot [editor_plugins]);
##     its export plugins inject the manifest APPLICATION_ID + gradle deps.
##  4. Project settings used: admob/general/android/enabled=true,
##     admob/general/android/app_id (Google sample test app ID in dev).
##
## Runtime wiring lives in scripts/ads/ad_service.gd ("native" backend):
## UMP consent -> MobileAds.initialize -> preloaded Rewarded/Interstitial
## with test ad units. Rewards are granted ONLY on verified reward callbacks.
## Production: fill PROD_*_ID in AdService + register the real app ID in
## the AdMob console. Never ship test IDs to production.
