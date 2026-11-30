# Asset Manifest

## Shipped (procedural, legal, swappable)
- `icon.svg` — logo/app icon source.
- `assets/audio/*.wav` (9): merge, generate, reward, button, select, move, error, complete, music_theme (8s loop).
- `assets/items/*.svg` (40): `<item_id>.svg` placeholders, chain-hue coded.
- Backgrounds: code-drawn ColorRects (no files needed).

## To produce (ComfyUI, filenames fixed by contract)
- `assets/items/<item_id>.png` × 40 (transparent, 256px) → update `icon` field in `data/items/items.json`.
- `assets/generators/<generator_id>.png` × 5, `assets/backgrounds/{menu,gameplay,restoration_*}.png`, `assets/ui/{logo,chest,coin,gem,energy,button_*}.png`.
- VFX frame sequences → `assets/vfx/<effect>/f%02d.png` + `.tres` SpriteFrames.

Total MVP art budget target: < 25MB added APK weight.
