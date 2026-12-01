extends Node
## Temp regression probe (deleted after use): float completed_levels unlock.

func _ready() -> void:
	SaveSystem.save_path = "user://test_unlock_probe.dat"
	if FileAccess.file_exists(SaveSystem.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveSystem.save_path))
	SaveSystem.load_game()
	# Simulate a device save: every number reloaded from JSON as float.
	var payload := {
		"version": 3, "saved_at": 1,
		"player": {
			"coins": 600.0, "gems": 20.0, "energy": 100.0,
			"max_energy": 100, "energy_updated_at": 1,
			"current_level": 2.0, "completed_levels": [1.0, 1.0],
			"level_stars": {"1": 3.0},
		},
	}
	var cs: String = SaveSystem._checksum(JSON.stringify(SaveSystem._canonical(payload)))
	var ok: bool = SaveSystem._validate_and_migrate({"payload": payload, "checksum": cs})
	print("PROBE migrate ok=", ok)
	print("PROBE completed=", SaveSystem.get_player_value("completed_levels"))
	print("PROBE unlocked2=", LevelManager.is_unlocked(2))
	print("PROBE current=", LevelManager.current_level())
	get_tree().quit(0 if (ok and LevelManager.is_unlocked(2)) else 1)
