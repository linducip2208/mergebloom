extends Node
## ConfigLoader: reads JSON data files from res://data/ into Dictionaries.
## Single place for data-driven content. Validates required keys.

const DATA_ROOT := "res://data/"
const SAVE_VERSION := 3

var _cache: Dictionary = {}

func load_json(relative_path: String) -> Dictionary:
	var result := {"ok": false, "data": {}, "error": ""}
	if _cache.has(relative_path):
		result["ok"] = true
		result["data"] = _cache[relative_path]
		return result
	var full := DATA_ROOT + relative_path
	if not FileAccess.file_exists(full):
		result["error"] = "missing file: " + full
		return result
	var f := FileAccess.open(full, FileAccess.READ)
	if f == null:
		result["error"] = "cannot open: " + full
		return result
	var text := f.get_as_text()
	var parsed = JSON.parse_string(text)
	if parsed == null:
		result["error"] = "invalid JSON: " + full
		return result
	_cache[relative_path] = parsed
	result["ok"] = true
	result["data"] = parsed
	return result

func get_required(data: Dictionary, key: String, context: String) -> Variant:
	if not data.has(key):
		push_error("Config missing key '%s' in %s" % [key, context])
		return null
	return data[key]

func clear_cache() -> void:
	_cache.clear()
