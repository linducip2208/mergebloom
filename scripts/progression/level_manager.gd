extends Node
## LevelManager: data-driven 30-level progression.
## Levels from data/levels/levels.json. Unlock: previous level completed.

const ItemDefsRef := preload("res://scripts/merge/item_defs.gd")

var levels: Array = []
var by_id: Dictionary = {}

func _ready() -> void:
	var res := ConfigLoader.load_json("levels/levels.json")
	if res["ok"]:
		levels = (res["data"] as Dictionary).get("levels", [])
		for lv in levels:
			by_id[int(lv.get("id", 0))] = lv

func count() -> int:
	return levels.size()

func get_level(level_id: int) -> Dictionary:
	return by_id.get(level_id, {})

func is_unlocked(level_id: int) -> bool:
	if level_id <= 1:
		return true
	var completed: Array = SaveSystem.get_player_value("completed_levels", [])
	return (level_id - 1) in completed or is_completed(level_id)

func is_completed(level_id: int) -> bool:
	var completed: Array = SaveSystem.get_player_value("completed_levels", [])
	return level_id in completed

func current_level() -> int:
	return int(SaveSystem.get_player_value("current_level", 1))

func register_completion(level_id: int, stars: int) -> void:
	var completed: Array = SaveSystem.get_player_value("completed_levels", [])
	if not (level_id in completed):
		completed.append(level_id)
	SaveSystem.set_player_value("completed_levels", completed)
	var star_map: Dictionary = SaveSystem.get_player_value("level_stars", {})
	star_map[str(level_id)] = maxi(int(star_map.get(str(level_id), 0)), stars)
	SaveSystem.set_player_value("level_stars", star_map)
	var lv := get_level(level_id)
	if not lv.is_empty():
		EconomyService.grant_reward(lv.get("reward", {}), "level_%d" % level_id)
	# Fresh board for the next level; snapshots never leak across levels.
	SaveSystem.set_player_value("board", {})
	if level_id >= current_level():
		SaveSystem.set_player_value("current_level", mini(level_id + 1, 30))
	QuestManager.on_event("level_completed", {"level_id": level_id})
	SaveSystem.autosave()

func check_objective(board, level_id: int) -> Dictionary:
	## objective: {type: deliver|collect_tier|merge_to, chain, tier, item_id, qty}
	var lv := get_level(level_id)
	if lv.is_empty():
		return {"done": false}
	var obj: Dictionary = lv.get("objective", {})
	var otype := str(obj.get("type", "collect_tier"))
	match otype:
		"collect_tier":
			var n: int = board.count_chain_tier_at_least(str(obj.get("chain", "")), int(obj.get("tier", 1)))
			return {"done": n >= int(obj.get("qty", 1)), "progress": n, "need": int(obj.get("qty", 1))}
		"deliver":
			# Delivery handled by OrderManager consuming items; progress tracked there.
			var st: Dictionary = OrderManager.level_delivery(level_id)
			return {"done": int(st.get("delivered", 0)) >= int(obj.get("qty", 1)), "progress": int(st.get("delivered", 0)), "need": int(obj.get("qty", 1))}
		_:
			var n2: int = board.count_item(str(obj.get("item_id", "")))
			return {"done": n2 >= int(obj.get("qty", 1)), "progress": n2, "need": int(obj.get("qty", 1))}

func validate_all(item_db: Dictionary) -> Array:
	## Returns list of error strings (empty = all solvable). Checks every order
	## item is producible from the level's generators.
	var errors: Array = []
	var prod: Dictionary = {}  # level_id -> set of reachable item_ids
	var gen_defs: Dictionary = GeneratorDB.defs
	for lv in levels:
		var lid := int(lv.get("id", 0))
		var reachable := {}
		for gid in lv.get("generators", []):
			var gd: Dictionary = gen_defs.get(str(gid), {})
			var chain := str(gd.get("chain_id", ""))
			for t in range(1, 9):
				var iid: String = ItemDefsRef.item_id_of(chain, t, item_db)
				if iid != "":
					reachable[iid] = true
		prod[lid] = reachable
		var obj: Dictionary = lv.get("objective", {})
		if obj.get("type") == "deliver":
			if not reachable.has(str(obj.get("item_id", ""))):
				errors.append("L%d: deliver item %s not producible" % [lid, str(obj.get("item_id", ""))])
		for req in lv.get("requires_items", []):
			if not reachable.has(str(req)):
				errors.append("L%d: required item %s not producible" % [lid, str(req)])
	return errors
