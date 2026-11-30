# Game Design Document (MVP)

## Pillars
Easy to learn (tap/drag merge-3), cozy magical fantasy, collection + restoration, mobile one-hand portrait play.

## Core loop
Menu → board+objective → generate (energy) → merge 3 → evolve → deliver/collect → rewards → restore areas → unlock next → repeat with new chains/mechanics.

## Board & rules
7×8 grid. Move to empty, swap with different, merge exactly 3 identical (same chain+tier, below max). Result lands on drop cell. Max-tier items are terminal. All mutations atomic; no duplication/loss (tested).

## Chains (5×8)
Enchanted Garden, Mystic Kitchen, Forest Workshop, Crystal Alchemy, Fairy Sanctuary — introduced at levels 1/6/11/16/21 with tutorial flags.

## Generators
Garden Pot, Kitchen Table, Workshop Bench, Crystal Shrine, Fairy Tree. Level-scaled output (higher gen level → up to tier-4 output), energy cost, charges + cooldown, coin upgrades.

## Economy
Coins (quest/order/level), gems (premium, optional, never required), energy (100 cap, 180s/point, clock-skew safe). No pay-to-win; ads only accelerate.

## Levels 1–30
Learning (1–5) → Exploration (6–10) → Strategy (11–15) → Expansion (16–20) → Mastery (21–25) → Finale (26–30). Objectives cap at tier 6; seeded starter kits keep every level solvable (see LEVEL_DESIGN_30.md, validator simulates budgets).

## Meta
6 quests, 8 deliver orders, 5 restoration areas (17 stages), 7-day daily rewards, collection book, settings/privacy/consent, rewarded+interstitial ads (stub backend; game fully playable offline without ads).
