extends Node
## ItemDB: loads data/items/items.json -> { chain: { tier: record } }.
## Record: item_id, chain_id, tier, display_name, description, rarity,
## sell_value, unlock_level, icon.

var db: Dictionary = {}
var by_id: Dictionary = {}

func _ready() -> void:
	reload()

func reload() -> bool:
	var res := ConfigLoader.load_json("items/items.json")
	if not res["ok"]:
		push_error("ItemDB: " + str(res["error"]))
		return false
	return ingest(res["data"])

func ingest(data: Dictionary) -> bool:
	db.clear()
	by_id.clear()
	for item in data.get("items", []):
		var chain := str(item.get("chain_id", ""))
		var tier := str(int(item.get("tier", 0)))
		if chain == "" or tier == "0":
			continue
		if not db.has(chain):
			db[chain] = {}
		db[chain][tier] = item
		by_id[str(item.get("item_id", ""))] = item
	return true

func chains() -> Array:
	return db.keys()

func fetch(chain: String, tier: int) -> Dictionary:
	if db.has(chain) and (db[chain] as Dictionary).has(str(tier)):
		return (db[chain] as Dictionary)[str(tier)]
	return {}

func get_by_id(item_id: String) -> Dictionary:
	return by_id.get(item_id, {})

func unlocked_items(player_level: int) -> Array:
	var out: Array = []
	for id in by_id.keys():
		if int(by_id[id].get("unlock_level", 1)) <= player_level:
			out.append(by_id[id])
	return out
