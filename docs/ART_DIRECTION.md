# Art Direction

Cozy magical fantasy: soft lighting, rounded shapes, pastel-on-deep-plum (#211640 base), gold accents. Consistent top-front 3/4 view, centered composition, transparent-background item sprites at 128px, readable at 84px cells.

## Chain palettes (also used by SVG placeholders)
- Garden: green hsl(140) · Kitchen: amber hsl(35) · Workshop: wood hsl(20) · Crystal: blue hsl(210) · Sanctuary: violet hsl(285).
- Complexity grows with tier: T1–T2 pebble, T3–T4 rounded box, T5–T6 star, T7–T8 gem + highlight.

## Swap plan
Export final ComfyUI PNGs (transparent) to `assets/items/<item_id>.png` and point `data/items/items.json` `icon` at them — filenames keyed by item_id so no code changes are needed. MergeItemView glyph layer is the only file to touch (replace emoji with TextureRect).
