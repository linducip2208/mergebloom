extends Node
## RestorationManager: 5 areas x stages. Unlock stages by level completion.
## Data: data/restoration/restoration.json. Visual state = area+stage -> texture key.

var areas: Array = []

func _ready() -> void:
	var res := ConfigLoader.load_json("restoration/restoration.json")
	if res["ok"]:
		areas = (res["data"] as Dictionary).get("areas", [])

func stage(area_id: String) -> int:
	var all: Dictionary = SaveSystem.get_player_value("restoration", {})
	return int(all.get(area_id, 0))

func refresh_from_progress() -> Array:
	## Recompute earned stages from completed levels; returns newly unlocked.
	var completed: Array = SaveSystem.get_player_value("completed_levels", [])
	var all: Dictionary = SaveSystem.get_player_value("restoration", {})
	var newly: Array = []
	for a in areas:
		var aid := str(a.get("id", ""))
		var want := 0
		for s in a.get("stages", []):
			if int(s.get("unlock_level", 99)) in completed:
				want = maxi(want, int(s.get("stage", 0)))
		if want > int(all.get(aid, 0)):
			all[aid] = want
			newly.append({"area": aid, "stage": want})
			EventBus.restoration_stage_done.emit(aid, want)
			AnalyticsService.track("restoration_completed", {"area": aid, "stage": want})
	if not newly.is_empty():
		SaveSystem.set_player_value("restoration", all)
		SaveSystem.autosave()
	return newly

func visual_key(area_id: String) -> String:
	return "restoration/%s_stage%d" % [area_id, stage(area_id)]
