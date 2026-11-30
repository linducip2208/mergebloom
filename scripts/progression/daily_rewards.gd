extends Node
## DailyRewards: 7-day cycle, one claim per calendar day (UTC date string).

const REWARDS := [
	{"day": 1, "coins": 100, "gems": 0, "energy": 20},
	{"day": 2, "coins": 150, "gems": 2, "energy": 20},
	{"day": 3, "coins": 200, "gems": 0, "energy": 40},
	{"day": 4, "coins": 250, "gems": 3, "energy": 40},
	{"day": 5, "coins": 300, "gems": 0, "energy": 60},
	{"day": 6, "coins": 400, "gems": 5, "energy": 60},
	{"day": 7, "coins": 600, "gems": 10, "energy": 100},
]

func _today() -> String:
	return Time.get_date_string_from_system()

func streak() -> int:
	return int(SaveSystem.get_player_value("daily_streak", 0))

func can_claim() -> bool:
	return str(SaveSystem.get_player_value("last_daily_reward", "")) != _today()

func claim(double_with_ad: bool = false) -> Dictionary:
	## double_with_ad MUST only be true after a verified rewarded callback
	## (AdService on_user_earned_reward). Never set from a tap/close path.
	if not can_claim():
		return {"ok": false, "reason": "already_claimed"}
	var last := str(SaveSystem.get_player_value("last_daily_reward", ""))
	var s := streak()
	# Streak continues if last claim was yesterday; else reset to 1.
	s = s + 1 if _is_consecutive(last) else 1
	if s > 7:
		s = 1
	SaveSystem.set_player_value("daily_streak", s)
	SaveSystem.set_player_value("last_daily_reward", _today())
	var reward: Dictionary = REWARDS[s - 1].duplicate()
	if double_with_ad:
		reward["coins"] = int(reward["coins"]) * 2
	EconomyService.grant_reward(reward, "daily_%d" % s)
	SaveSystem.autosave()
	return {"ok": true, "day": s, "reward": reward}

func _is_consecutive(last: String) -> bool:
	if last == "":
		return false
	var a := Time.get_unix_time_from_datetime_string(last + "T00:00:00")
	var b := Time.get_unix_time_from_datetime_string(_today() + "T00:00:00")
	return int(b - a) == 86400
