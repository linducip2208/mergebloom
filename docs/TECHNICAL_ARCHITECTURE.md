# Technical Architecture

## Principles
- Data-driven content (JSON in `data/`), logic in typed GDScript services.
- One system, one owner file. No God object. Signal bus (EventBus) instead of direct coupling.
- Merge rules (`MergeEngine`) are pure and UI-free; `BoardModel` owns validated state; `gameplay.gd` only renders + routes input.
- Core game never touches ad SDKs — only `AdService` interface.

## Autoloads (order matters)
EventBus → ConfigLoader → SaveSystem → GameState → ItemDB → GeneratorDB → EconomyService → EnergyService → LevelManager → QuestManager → OrderManager → RestorationManager → DailyRewards → AdService → AnalyticsService → AudioService → CollectionTracker.

## Key flows
- **Generate**: button → `GeneratorDB.produce(board, -1, id)` → energy check → charges/cooldown → `board.place` → events.
- **Merge**: tap×3 / drag-onto-same → `BoardModel.try_merge` → `MergeEngine.apply_merge` (atomic duplicate-commit) → reward/quest/analytics.
- **Win**: `LevelManager.check_objective` → `GameState.complete_level` → rewards, stars, restoration refresh, autosave → complete panel → optional interstitial (never mid-play).
- **Save**: payload+checksum JSON, atomic tmp-write, backup of last good, migration v<3, corruption → backup → defaults.

## Board
7 cols × 8 rows (project settings `gameplay/board_cols/rows`), tap-select + drag&drop, GridContainer of MergeItemView, safe-area via stretch `canvas_items/expand`.

## Scaling for 100s of levels
Add entries to `data/levels/levels.json` (+ quests/orders/restoration). No gameplay code changes needed.
