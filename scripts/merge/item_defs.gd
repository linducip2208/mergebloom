extends RefCounted
class_name ItemDefs
## Helpers over the item database dictionary (chain -> tier -> item record).

static func result_item_id(chain: String, tier: int, item_db: Dictionary) -> String:
	if not item_db.has(chain):
		return ""
	var tiers: Dictionary = item_db[chain]
	var key := str(tier)
	if not tiers.has(key):
		return ""
	return str(tiers[key].get("item_id", ""))

static func get_item(chain: String, tier: int, item_db: Dictionary) -> Dictionary:
	if item_db.has(chain) and (item_db[chain] as Dictionary).has(str(tier)):
		return (item_db[chain] as Dictionary)[str(tier)]
	return {}

static func item_id_of(chain: String, tier: int, item_db: Dictionary) -> String:
	var it := get_item(chain, tier, item_db)
	return str(it.get("item_id", ""))

static func sell_value(chain: String, tier: int, item_db: Dictionary) -> int:
	var it := get_item(chain, tier, item_db)
	return int(it.get("sell_value", 0))

static func max_tier(chain: String, item_db: Dictionary) -> int:
	if not item_db.has(chain):
		return 0
	var m := 0
	for k in (item_db[chain] as Dictionary).keys():
		m = maxi(m, int(k))
	return m

static func chains(item_db: Dictionary) -> Array:
	return item_db.keys()
