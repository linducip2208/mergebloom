extends Node
## Global event bus — decoupled signal communication.
## All cross-system events go through here; no direct God object references.

signal game_started
signal level_started(level_id: int)
signal level_completed(level_id: int, stars: int)
signal level_failed(level_id: int, reason: String)
signal item_generated(item_id: String, source: String)
signal item_merged(chain_id: String, from_tier: int, to_tier: int, count: int)
signal item_consumed(item_id: String, reason: String)
signal coins_changed(new_balance: int, delta: int)
signal gems_changed(new_balance: int, delta: int)
signal energy_changed(new_energy: int, delta: int)
signal quest_completed(quest_id: String)
signal order_completed(order_id: String)
signal restoration_stage_done(area_id: String, stage: int)
signal reward_granted(reward_id: String, payload: Dictionary)
signal ad_reward_earned(placement: String)
signal save_written
signal save_loaded
signal save_corrupted(reason: String)
signal tutorial_step_done(step_id: String)
signal audio_setting_changed
