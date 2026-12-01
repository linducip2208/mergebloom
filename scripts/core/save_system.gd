extends Node
## SaveSystem: versioned, validated, atomic offline save.
## Format: { version:int, saved_at:int, player:{...}, checksum:String }
## Checksum = simple FNV-1a hash of payload string to detect corruption.

const SAVE_VERSION := 3
const BACKUP_SUFFIX := ".bak"

var save_path: String = "user://merge_bloom_save_v3.dat"
var data: Dictionary = {}
var _dirty := false

func _ready() -> void:
	save_path = str(ProjectSettings.get_setting("save/save_path", save_path))
	load_game()

func default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"saved_at": 0,
		"player": {
			"coins": int(ProjectSettings.get_setting("gameplay/starting_coins", 500)),
			"gems": int(ProjectSettings.get_setting("gameplay/starting_gems", 20)),
			"energy": int(ProjectSettings.get_setting("gameplay/max_energy", 100)),
			"max_energy": int(ProjectSettings.get_setting("gameplay/max_energy", 100)),
			"energy_updated_at": int(Time.get_unix_time_from_system()),
			"current_level": 1,
			"completed_levels": [],
			"level_stars": {},
			"inventory": {},
			"generators": {},
			"quests": {},
			"orders": {},
			"board": {},
			"restoration": {},
			"collection": [],
			"last_daily_reward": "",
			"settings": {"music": 0.8, "sfx": 0.9, "muted": false},
			"tutorial_done": [],
		},
	}

func load_game() -> bool:
	data = default_data()
	if not FileAccess.file_exists(save_path):
		EventBus.save_loaded.emit()
		return true
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		_push_backup_restore("cannot open save file")
		return false
	var text := f.get_as_text()
	var parsed = JSON.parse_string(text)
	if parsed == null or not (parsed is Dictionary):
		_push_backup_restore("invalid JSON in save")
		return false
	var ok := _validate_and_migrate(parsed)
	if ok:
		EventBus.save_loaded.emit()
	return ok

func _validate_and_migrate(parsed: Dictionary) -> bool:
	if not parsed.has("payload") or not parsed.has("checksum"):
		# Legacy plain format (v1/v2): migrate if it has player.
		if parsed.has("player"):
			data = default_data()
			var legacy: Dictionary = parsed["player"]
			for k in legacy.keys():
				data["player"][k] = legacy[k]
			data["player"]["energy_updated_at"] = Time.get_unix_time_from_system()
			save_game(true)
			return true
		_push_backup_restore("missing payload/checksum")
		return false
	var payload: Dictionary = parsed["payload"]
	var expect: String = str(parsed["checksum"])
	if _checksum(JSON.stringify(_canonical(payload))) != expect:
		_push_backup_restore("checksum mismatch")
		return false
	var v := int(payload.get("version", 1))
	if v < SAVE_VERSION:
		payload = _migrate(payload, v)
	data = default_data()
	# Deep-merge player keys so new keys always exist.
	for k in payload.get("player", {}).keys():
		data["player"][k] = payload["player"][k]
	# JSON has no int/float distinction: every number reloads as float, but
	# Array `in`/`has` uses strict typed comparison (1 not in [1.0]), which
	# broke ALL level unlocks after every restart. Normalize id lists to int.
	var comp: Array = data["player"].get("completed_levels", [])
	var fixed: Array = []
	for c in comp:
		fixed.append(int(c))
	data["player"]["completed_levels"] = fixed
	print("[FixProbe] normalized completed=", fixed)
	data["version"] = SAVE_VERSION
	data["saved_at"] = payload.get("saved_at", 0)
	return true

func _migrate(payload: Dictionary, from_v: int) -> Dictionary:
	var p := payload.duplicate(true)
	p["version"] = SAVE_VERSION
	if not p.has("player"):
		p["player"] = {}
	return p

func save_game(force: bool = false) -> bool:
	if not _dirty and not force:
		return true
	data["saved_at"] = int(Time.get_unix_time_from_system())
	var payload := {"version": SAVE_VERSION, "saved_at": data["saved_at"], "player": data["player"]}
	var record := {"payload": payload, "checksum": _checksum(JSON.stringify(_canonical(payload)))}
	var tmp := save_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("SaveSystem: cannot write tmp save")
		return false
	f.store_string(JSON.stringify(record))
	f.close()
	# Backup previous good save, then replace atomically (copy-over tmp).
	if FileAccess.file_exists(save_path):
		var prev := FileAccess.open(save_path, FileAccess.READ)
		if prev != null:
			var b := FileAccess.open(save_path + BACKUP_SUFFIX, FileAccess.WRITE)
			if b != null:
				b.store_string(prev.get_as_text())
				b.close()
			prev.close()
	var t := FileAccess.open(tmp, FileAccess.READ)
	var d := FileAccess.open(save_path, FileAccess.WRITE)
	if t == null or d == null:
		push_error("SaveSystem: atomic replace failed")
		return false
	d.store_string(t.get_as_text())
	t.close()
	d.close()
	var dir := ProjectSettings.globalize_path(tmp)
	if FileAccess.file_exists(tmp):
		DirAccess.remove_absolute(dir)
	_dirty = false
	EventBus.save_written.emit()
	return true

func mark_dirty() -> void:
	_dirty = true

func autosave() -> bool:
	_dirty = true
	return save_game(true)

func _push_backup_restore(reason: String) -> void:
	EventBus.save_corrupted.emit(reason)
	push_warning("SaveSystem corrupted (%s); trying backup." % reason)
	var bak := save_path + BACKUP_SUFFIX
	if FileAccess.file_exists(bak):
		var f := FileAccess.open(bak, FileAccess.READ)
		if f != null:
			var parsed = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary and parsed.has("payload"):
				var payload: Dictionary = parsed["payload"]
				if _checksum(JSON.stringify(_canonical(payload))) == str(parsed.get("checksum", "")):
					data = default_data()
					for k in payload.get("player", {}).keys():
						data["player"][k] = payload["player"][k]
					EventBus.save_loaded.emit()
					return
	data = default_data()

func _checksum(s: String) -> String:
	# FNV-1a 32-bit, hex.
	var h := 2166136261
	for i in s.length():
		h = h ^ s.unicode_at(i)
		h = (h * 16777619) & 0xFFFFFFFF
	return "%08x" % h

func _canonical(v: Variant) -> Variant:
	## Canonical form for checksums: sorted keys + snapped floats, so a
	## JSON save/parse round-trip always reproduces the identical string
	## (Godot parses every JSON number as float and may reorder keys).
	if v is Dictionary:
		var keys: Array = (v as Dictionary).keys()
		keys.sort()
		var out := {}
		for k in keys:
			out[k] = _canonical((v as Dictionary)[k])
		return out
	if v is Array:
		var arr: Array = []
		for e in (v as Array):
			arr.append(_canonical(e))
		return arr
	if v is float:
		var s := snappedf(v, 0.000001)
		# Whole floats (JSON has no int/float distinction) normalize to int
		# so pre-write ints and post-parse floats canonicalize identically.
		if s == floor(s) and absf(s) < 9000000000000000.0:
			return int(s)
		return s
	return v

# --- Convenience accessors used by services ---
func p() -> Dictionary:
	return data["player"]

func get_player_value(key: String, fallback: Variant = null) -> Variant:
	return data["player"].get(key, fallback)

func set_player_value(key: String, value: Variant) -> void:
	data["player"][key] = value
	mark_dirty()
