extends Node
## GameState: session-level state (current level run, board snapshot, pause).
## Persistent progression lives in SaveSystem; this holds the live run.

enum Phase { MENU, LEVEL_INTRO, PLAYING, PAUSED, LEVEL_COMPLETE, LEVEL_FAILED }

var phase: int = Phase.MENU
var current_level_id: int = 1
var board_snapshot: Dictionary = {}
var moves_made: int = 0
var merges_made: int = 0
var started_at: float = 0.0

func start_level(level_id: int) -> void:
	current_level_id = level_id
	moves_made = 0
	merges_made = 0
	started_at = Time.get_ticks_msec() / 1000.0
	phase = Phase.PLAYING
	EventBus.level_started.emit(level_id)
	AnalyticsService.track("level_started", {"level_id": level_id})

func complete_level(level_id: int, stars: int) -> void:
	phase = Phase.LEVEL_COMPLETE
	LevelManager.register_completion(level_id, stars)
	EventBus.level_completed.emit(level_id, stars)
	AnalyticsService.track("level_completed", {"level_id": level_id, "stars": stars})

func fail_level(level_id: int, reason: String) -> void:
	phase = Phase.LEVEL_FAILED
	EventBus.level_failed.emit(level_id, reason)
	AnalyticsService.track("level_failed", {"level_id": level_id, "reason": reason})

func session_seconds() -> float:
	if started_at <= 0.0:
		return 0.0
	return Time.get_ticks_msec() / 1000.0 - started_at

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		SaveSystem.autosave()
