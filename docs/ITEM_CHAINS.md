# Item Chains (5 × 8 tiers)

Source of truth: `data/items/items.json`. Icons: `assets/items/<chain>_t<1-8>.svg` (procedural placeholders; swap with ComfyUI exports of the same filename).

## 1. Enchanted Garden (unlock 1) — garden_t1..t8
Seed → Sprout → Tiny Plant → Flower Bud → Blooming Flower → Magical Flower → Crystal Flower → Eternal Bloom.
Generator: Garden Pot (1⚡, 45s, 12 charges).

## 2. Mystic Kitchen (unlock 6) — kitchen_t1..t8
Wild Berry → Berry Basket → Sweet Ingredient → Mixing Bowl → Fresh Pastry → Magical Cake → Royal Dessert → Enchanted Feast.
Generator: Kitchen Table (2⚡, 60s, 12 charges).

## 3. Forest Workshop (unlock 11) — workshop_t1..t8
Twig → Wood Bundle → Wooden Plank → Tool Set → Crafted Furniture → Fine Workshop → Artisan Workshop → Masterwork.
Generator: Workshop Bench (2⚡, 75s, 10 charges).

## 4. Crystal Alchemy (unlock 16) — crystal_t1..t8
Crystal Dust → Small Crystal → Blue Crystal → Crystal Cluster → Magic Stone → Enchanted Gem → Royal Crystal → Heart of Magic.
Generator: Crystal Shrine (3⚡, 90s, 10 charges).

## 5. Fairy Sanctuary (unlock 21) — fairy chain ids `sanctuary_t1..t8`
Fairy Dust → Fairy Seed → Fairy Flower → Fairy Home → Fairy Lantern → Fairy Garden → Fairy Sanctuary → Eternal Sanctuary.
Generator: Fairy Tree (3⚡, 120s, 8 charges).

Rarities: T1–T3 common, T4–T5 uncommon, T6 rare, T7 epic, T8 legendary. Sell value doubles per tier from 5. Merge rule: 3× same tier → next tier, same chain only, T8 terminal.
