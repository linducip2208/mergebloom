extends Node
## QuestManager: progress from gameplay events. Data: data/quests/quests.json.
## State persisted per quest id: {progress, done, claimed}.

var quests: Array = []

func _ready() -> void:
	var res := ConfigLoader.load_json("quests/quests.json")
	if res["ok"]:
		quests = (res["data"] as Dictionary).get("quests", [])

func state(qid: String) -> Dictionary:
	var all: Dictionary = SaveSystem.get_player_value("quests", {})
	if not all.has(qid):
		all[qid] = {"progress": 0, "done": false, "claimed": false}
		SaveSystem.set_player_value("quests", all)
	return all[qid]

func on_event(kind: String, payload: Dictionary = {}) -> void:
	var all: Dictionary = SaveSystem.get_player_value("quests", {})
	var changed := false
	for q in quests:
		var qid := str(q.get("id", ""))
		if str(q.get("event", "")) != kind:
			continue
		var st: Dictionary = state(qid)
		if bool(st.get("done", false)):
			continue
		# Optional filters: chain / tier / level_min.
		if q.has("chain") and str(payload.get("chain", "")) != str(q["chain"]):
			continue
		var need := int(q.get("need", 1))
		st["progress"] = int(st.get("progress", 0)) + int(payload.get("count", 1))
		if st["progress"] >= need:
			st["progress"] = need
			st["done"] = true
			EventBus.quest_completed.emit(qid)
			AnalyticsService.track("quest_completed", {"quest_id": qid})
		all[qid] = st
		changed = true
	if changed:
		SaveSystem.set_player_value("quests", all)
		SaveSystem.autosave()

func claim(qid: String) -> Dictionary:
	var all: Dictionary = SaveSystem.get_player_value("quests", {})
	if not all.has(qid):
		return {"ok": false, "reason": "unknown"}
	var st: Dictionary = all[qid]
	if not bool(st.get("done", false)):
		return {"ok": false, "reason": "not_done"}
	if bool(st.get("claimed", false)):
		return {"ok": false, "reason": "already_claimed"}
	st["claimed"] = true
	all[qid] = st
	SaveSystem.set_player_value("quests", all)
	var reward := {}
	for q in quests:
		if str(q.get("id", "")) == qid:
			reward = q.get("reward", {})
	EconomyService.grant_reward(reward, "quest_" + qid)
	SaveSystem.autosave()
	return {"ok": true, "reward": reward}
