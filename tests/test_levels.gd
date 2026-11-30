extends SceneTree
## Headless test: 30-level data validity + solvability. Run: godot --headless -s tests/test_levels.gd

var _fails := 0

func _check(name: String, cond: bool, detail: String = "") -> void:
	print(("PASS " if cond else "FAIL ") + name + (" — " + detail if detail != "" and not cond else ""))
	if not cond:
		_fails += 1

func _load_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	return JSON.parse_string(f.get_as_text())

func _init() -> void:
	var levels: Array = (_load_json("res://data/levels/levels.json") as Dictionary).get("levels", [])
	_check("30 levels", levels.size() == 30, str(levels.size()))
	var ids: Array = []
	for l in levels:
		ids.append(int((l as Dictionary).get("id", 0)))
	ids.sort()
	_check("ids 1..30", ids.size() == 30 and ids[0] == 1 and ids[29] == 30)
	var gens: Dictionary = {}
	for g in ((_load_json("res://data/generators/generators.json") as Dictionary).get("generators", [])):
		gens[str((g as Dictionary).get("generator_id", ""))] = g
	var items: Dictionary = {}
	for i in ((_load_json("res://data/items/items.json") as Dictionary).get("items", [])):
		items[str((i as Dictionary).get("item_id", ""))] = i
	# every deliver item producible; every objective tier <= 6
	for l in levels:
		var d := l as Dictionary
		var o: Dictionary = d.get("objective", {})
		for gid in d.get("generators", []):
			_check("L%d generator %s exists" % [int(d["id"]), gid], gens.has(str(gid)))
		if str(o.get("type", "")) == "deliver":
			var rec: Dictionary = items.get(str(o.get("item_id", "")), {})
			var chain := str(rec.get("chain_id", "?"))
			var ok := false
			for gid in d.get("generators", []):
				if str((gens.get(str(gid), {}) as Dictionary).get("chain_id", "")) == chain:
					ok = true
			_check("L%d deliver producible" % int(d["id"]), ok)
		else:
			_check("L%d tier sane" % int(d["id"]), int(o.get("tier", 1)) <= 6)
	print("test_levels: %d failures" % _fails)
	quit(_fails)
