extends Node
## EnergyService: capped energy with wall-clock regen (integer seconds only,
## so save/load round-trips are exact). Clock-skew safe.

func max_energy() -> int:
	return int(SaveSystem.get_player_value("max_energy", 100))

func regen_seconds() -> int:
	return int(ProjectSettings.get_setting("gameplay/energy_regen_seconds", 180))

func _now() -> int:
	return int(Time.get_unix_time_from_system())

func current() -> int:
	_apply_regen()
	return int(SaveSystem.get_player_value("energy", 0))

func _apply_regen() -> void:
	var cap := max_energy()
	var energy := int(SaveSystem.get_player_value("energy", 0))
	var regen := regen_seconds()
	var now := _now()
	var last := int(SaveSystem.get_player_value("energy_updated_at", now))
	if energy >= cap:
		if last != now:
			SaveSystem.set_player_value("energy_updated_at", now)
			SaveSystem.autosave()
		return
	var delta := now - last
	if delta < 0:
		# Clock moved backwards: do not grant energy, reset anchor.
		SaveSystem.set_player_value("energy_updated_at", now)
		SaveSystem.autosave()
		return
	var gained := int(delta / regen)
	if gained > 0:
		energy = mini(cap, energy + gained)
		SaveSystem.set_player_value("energy", energy)
		SaveSystem.set_player_value("energy_updated_at", now if energy >= cap else last + gained * regen)
		SaveSystem.autosave()
		EventBus.energy_changed.emit(energy, gained)

func spend(n: int, _reason: String = "") -> bool:
	_apply_regen()
	var cap := max_energy()
	var energy := int(SaveSystem.get_player_value("energy", 0))
	if n <= 0:
		return true
	if energy < n:
		return false
	var was_full := energy >= cap
	energy -= n
	SaveSystem.set_player_value("energy", energy)
	if was_full:
		# Restart the regen anchor when dropping below a full cap,
		# otherwise banked full-cap time would instantly refill.
		SaveSystem.set_player_value("energy_updated_at", _now())
	SaveSystem.autosave()
	EventBus.energy_changed.emit(energy, -n)
	return true

func add(n: int) -> int:
	_apply_regen()
	var energy := mini(max_energy(), int(SaveSystem.get_player_value("energy", 0)) + n)
	SaveSystem.set_player_value("energy", energy)
	SaveSystem.autosave()
	EventBus.energy_changed.emit(energy, n)
	return energy

func seconds_to_full() -> int:
	_apply_regen()
	var missing := max_energy() - int(SaveSystem.get_player_value("energy", 0))
	if missing <= 0:
		return 0
	return missing * regen_seconds()
