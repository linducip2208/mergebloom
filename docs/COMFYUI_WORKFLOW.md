# ComfyUI Workflow (documented, NOT executed — no ComfyUI in this environment)

## Status
No ComfyUI/Wan 2.1 available here; game ships with procedural SVG placeholders (`tools/gen_assets.py`). Nothing claims to be AI-generated final art.

## Production workflow (for the art machine)
1. Base: SDXL-class cozy-fantasy checkpoint, 1024px, transparent background (layer-diffusion or rembg post).
2. Per chain, one master prompt + seed, vary only subject token per tier:
   `cozy mobile game icon, <SUBJECT>, soft rim light, pastel, centered, chibi-fantasy, transparent background, no text`
3. One subject per render (never grids); 8 tiers × 5 chains + 5 generators + logo + icon + 2 backgrounds + 5 restoration backdrops.
4. Post: trim, 128/256px PNG, TinyPNG pass, filename = `<item_id>.png`.
5. Animation: Wan 2.1 short loops → frame sequences → Godot AnimatedSprite2D/SpriteFrames (merge burst, generator pulse, chest open, ambient). Keep < 12 frames, < 300KB per effect for APK size.

## Manifest
See `docs/ASSET_MANIFEST.md` for the file-by-file swap list.
