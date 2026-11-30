# Animation Pipeline

Implemented in code (no video backgrounds, mobile-safe):
- Spawn: `pop_in` scale tween (BACK ease). Merge: `flash_merge` punch + sfx + evolution coin bonus popup via objective flash.
- Selection: border highlight. Invalid: shake-free — error sfx + objective message (avoids motion sickness).
- Reward/complete: InfoPanel cards + `reward`/`complete` sfx. Music loop + pooled SFX (6 voices).
- Restoration: stage label progression in panel; backdrop swap hook `RestorationManager.visual_key()` ready for final art.

Wan 2.1 upgrade path: replace tweens with `AnimatedSprite2D` frame sequences at the same call sites (`flash_merge`, generator pulse) — no gameplay changes.
Volumes + mute persist in save; respected on boot.
