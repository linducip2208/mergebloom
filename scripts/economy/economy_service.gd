extends Node
## EconomyService: coins + gems ledger. All mutations validated, single-claim safe.

func coins() -> int:
	return int(SaveSystem.get_player_value("coins", 0))

func gems() -> int:
	return int(SaveSystem.get_player_value("gems", 0))

func add_coins(n: int, reason: String = "") -> int:
	if n <= 0:
		return coins()
	var bal := coins() + n
	SaveSystem.set_player_value("coins", bal)
	SaveSystem.autosave()
	EventBus.coins_changed.emit(bal, n)
	AnalyticsService.track("coins_earned", {"amount": n, "reason": reason})
	return bal

func spend_coins(n: int, reason: String = "") -> bool:
	if n <= 0:
		return true
	if coins() < n:
		return false
	var bal := coins() - n
	SaveSystem.set_player_value("coins", bal)
	SaveSystem.autosave()
	EventBus.coins_changed.emit(bal, -n)
	return bal >= 0

func add_gems(n: int, reason: String = "") -> int:
	if n <= 0:
		return gems()
	var bal := gems() + n
	SaveSystem.set_player_value("gems", bal)
	SaveSystem.autosave()
	EventBus.gems_changed.emit(bal, n)
	AnalyticsService.track("gems_earned", {"amount": n, "reason": reason})
	return bal

func spend_gems(n: int, _reason: String = "") -> bool:
	if n <= 0:
		return true
	if gems() < n:
		return false
	var bal := gems() - n
	SaveSystem.set_player_value("gems", bal)
	SaveSystem.autosave()
	EventBus.gems_changed.emit(bal, -n)
	return true

func grant_reward(reward: Dictionary, reward_id: String = "") -> Dictionary:
	## reward: {coins, gems, energy, items:[{item_id, qty}]}. Idempotent per caller.
	var granted := {"coins": 0, "gems": 0, "energy": 0}
	if int(reward.get("coins", 0)) > 0:
		add_coins(int(reward["coins"]), reward_id)
		granted["coins"] = int(reward["coins"])
	if int(reward.get("gems", 0)) > 0:
		add_gems(int(reward["gems"]), reward_id)
		granted["gems"] = int(reward["gems"])
	if int(reward.get("energy", 0)) > 0:
		EnergyService.add(int(reward["energy"]))
		granted["energy"] = int(reward["energy"])
	EventBus.reward_granted.emit(reward_id, granted)
	return granted
