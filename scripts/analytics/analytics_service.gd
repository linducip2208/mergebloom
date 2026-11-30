extends Node
## AnalyticsService: abstraction + local event log (works offline).
## External provider can be plugged in later without touching call sites.

var _log: Array = []
const MAX_LOG := 500

func track(event_name: String, params: Dictionary = {}) -> void:
	var entry := {
		"t": int(Time.get_unix_time_from_system()),
		"event": event_name,
		"params": params,
		"level": GameState.current_level_id if is_instance_valid(GameState) else 0,
	}
	_log.append(entry)
	if _log.size() > MAX_LOG:
		_log = _log.slice(_log.size() - MAX_LOG)

func events() -> Array:
	return _log.duplicate()

func dump_to_file() -> String:
	var path := "user://analytics_log.jsonl"
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return ""
	for e in _log:
		f.store_line(JSON.stringify(e))
	return path

func clear() -> void:
	_log.clear()
