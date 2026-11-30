extends Node
## OrderManager: "give items, get reward". Orders from data/quests/orders.json.
## Per-level delivery progress persisted in SaveSystem player.orders.

func _orders() -> Array:
	var res := ConfigLoader.load_json("quests/orders.json")
	if res["ok"]:
		return (res["data"] as Dictionary).get("orders", [])
	return []

func orders_for_level(level_id: int) -> Array:
	var out: Array = []
	for o in _orders():
		if int(o.get("level_id", 0)) == level_id:
			out.append(o)
	return out

func level_delivery(level_id: int) -> Dictionary:
	var all: Dictionary = SaveSystem.get_player_value("orders", {})
	return all.get("level_%d" % level_id, {"delivered": 0, "done": false})

func deliver(board, level_id: int, order: Dictionary) -> Dictionary:
	var item_id := str(order.get("item_id", ""))
	var qty := int(order.get("qty", 1))
	if board.count_item(item_id) < qty:
		return {"ok": false, "reason": "not_enough_items"}
	var rm: Dictionary = board.consume(item_id, qty)
	var all: Dictionary = SaveSystem.get_player_value("orders", {})
	var key := "level_%d" % level_id
	var st: Dictionary = all.get(key, {"delivered": 0, "done": false})
	st["delivered"] = int(st.get("delivered", 0)) + int(rm.get("removed", 0))
	EconomyService.grant_reward(order.get("reward", {}), str(order.get("id", "order")))
	EventBus.item_consumed.emit(item_id, "order")
	var need := int(LevelManager.get_level(level_id).get("objective", {}).get("qty", qty))
	if st["delivered"] >= need:
		st["done"] = true
		EventBus.order_completed.emit(str(order.get("id", "")))
		AnalyticsService.track("order_completed", {"order_id": str(order.get("id", ""))})
	all[key] = st
	SaveSystem.set_player_value("orders", all)
	QuestManager.on_event("order_completed", {"count": 1})
	SaveSystem.autosave()
	return {"ok": true, "delivered": st["delivered"]}
