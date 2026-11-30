extends Node
## GeneratorDB + runtime generator state (cooldown, charges, level).
## Config from data/generators/generators.json; runtime persisted in SaveSystem.

const ItemDefsRef := preload("res://scripts/merge/item_defs.gd")

var defs: Dictionary = {}  # generator_id -> def

func _ready() -> void:
	var res := ConfigLoader.load_json("generators/generators.json")
	if res["ok"]:
		for g in (res["data"] as Dictionary).get("generators", []):
			defs[str(g.get("generator_id", ""))] = g

func get_def(generator_id: String) -> Dictionary:
	return defs.get(generator_id, {})

func state_for(generator_id: String) -> Dictionary:
	var gens: Dictionary = SaveSystem.get_player_value("generators", {})
	if not gens.has(generator_id):
		var d := get_def(generator_id)
		gens[generator_id] = {
			"level": 1,
			"charges": int(d.get("max_charges", 10)),
			"ready_at": 0,
			"max_charges": int(d.get("max_charges", 10)),
		}
		SaveSystem.set_player_value("generators", gens)
	return gens[generator_id]

func _save_state(generator_id: String, st: Dictionary) -> void:
	var gens: Dictionary = SaveSystem.get_player_value("generators", {})
	gens[generator_id] = st
	SaveSystem.set_player_value("generators", gens)
	SaveSystem.autosave()

func can_produce(generator_id: String) -> Dictionary:
	var d := get_def(generator_id)
	if d.is_empty():
		return {"ok": false, "reason": "unknown_generator"}
	var st := state_for(generator_id)
	var now := int(Time.get_unix_time_from_system())
	if int(st.get("charges", 0)) <= 0 and now < int(st.get("ready_at", 0)):
		return {"ok": false, "reason": "cooldown", "wait_s": int(st["ready_at"]) - now}
	if int(st.get("charges", 0)) <= 0:
		st["charges"] = int(st.get("max_charges", 10))
	var cost := int(d.get("energy_cost", 1))
	if EnergyService.current() < cost:
		return {"ok": false, "reason": "no_energy"}
	return {"ok": true, "reason": "", "cost": cost}

func produce(board, cell: int, generator_id: String) -> Dictionary:
	## board: BoardModel (untyped to avoid load-order coupling). cell: -1 = first empty.
	var chk := can_produce(generator_id)
	if not chk["ok"]:
		return chk
	var d := get_def(generator_id)
	var target := cell
	if target < 0:
		target = board.first_empty()
	if target < 0:
		return {"ok": false, "reason": "board_full"}
	if not EnergyService.spend(int(chk["cost"]), "generator:" + generator_id):
		return {"ok": false, "reason": "no_energy"}
	var st := state_for(generator_id)
	st["charges"] = int(st.get("charges", 1)) - 1
	if int(st["charges"]) <= 0:
		st["ready_at"] = int(Time.get_unix_time_from_system()) + int(d.get("cooldown_s", 60))
	_save_state(generator_id, st)
	var chain := str(d.get("chain_id", ""))
	# Higher generator level yields higher-tier items (up to tier 4),
	# so late-game objectives stay reachable without endless tapping.
	var lvl_out: int = mini(4, 1 + int(int(st.get("level", 1)) - 1) / 2)
	var tier := lvl_out
	var item_id: String = ItemDefsRef.item_id_of(chain, tier, ItemDB.db)
	if item_id == "":
		return {"ok": false, "reason": "no_result_item"}
	var item := {"item_id": item_id, "chain": chain, "tier": tier}
	if not board.place(item, target):
		return {"ok": false, "reason": "cell_blocked"}
	EventBus.item_generated.emit(item_id, generator_id)
	AnalyticsService.track("item_generated", {"item_id": item_id, "source": generator_id})
	return {"ok": true, "reason": "", "item_id": item_id, "cell": target}

func upgrade(generator_id: String) -> Dictionary:
	var d := get_def(generator_id)
	if d.is_empty():
		return {"ok": false, "reason": "unknown_generator"}
	var st := state_for(generator_id)
	var lvl := int(st.get("level", 1))
	var cost := 100 * lvl
	if not EconomyService.spend_coins(cost, "generator_upgrade"):
		return {"ok": false, "reason": "no_coins", "cost": cost}
	st["level"] = lvl + 1
	st["max_charges"] = int(st.get("max_charges", 10)) + 2
	st["charges"] = int(st["max_charges"])
	_save_state(generator_id, st)
	return {"ok": true, "level": lvl + 1, "cost": cost}
