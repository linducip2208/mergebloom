extends Node
## Scene-based integration driver (autoloads guaranteed in scene mode).
## Run: godot --headless --path . tests/test_playthrough.tscn --quit-after 600

var _fails := 0

func _check(name: String, cond: bool) -> void:
	print(("PASS " if cond else "FAIL ") + name)
	if not cond:
		_fails += 1

func _ready() -> void:
	# Isolated save so tests never touch the developer/player profile.
	SaveSystem.save_path = "user://test_playthrough_save.dat"
	SaveSystem.load_game()
	_check("autoloads present", true)
	_check("item db 40", ItemDB.by_id.size() == 40)
	_check("gen defs 5", GeneratorDB.defs.size() == 5)
	_check("levels 30", LevelManager.count() == 30)

	var e0: int = EnergyService.current()
	_check("energy starts >= 0", e0 >= 0)
	if e0 > 0:
		_check("spend 1 energy", EnergyService.spend(1, "test"))
		_check("energy decremented", EnergyService.current() == e0 - 1)

	var b := BoardModel.new()
	b.setup(7, 8, ItemDB.db, [])
	_check("empty board", b.empty_count() == 56)

	var g: Dictionary = GeneratorDB.produce(b, -1, "garden_pot")
	_check("produce ok", g.get("ok") == true)
	_check("board has item", b.count_item("garden_t1") == 1)

	b.place({"item_id": "garden_t1", "chain": "garden", "tier": 1}, 1)
	b.place({"item_id": "garden_t1", "chain": "garden", "tier": 1}, 2)
	var m: Dictionary = b.try_merge([0, 1, 2])
	_check("merge ok", m.get("ok") == true)
	_check("result t2", str(m.get("item_id", "")) == "garden_t2")
	_check("board count 1", b.cells.size() == 1)
	var snap: Dictionary = b.to_snapshot()
	var b_resume := BoardModel.new()
	b_resume.setup(7, 8, ItemDB.db, [])
	b_resume.from_snapshot(snap)
	_check("snapshot resume", b_resume.count_item("garden_t2") == 1)

	GameState.current_level_id = 1
	var chk: Dictionary = LevelManager.check_objective(b, 1)
	_check("L1 objective done", chk.get("done") == true)

	var b2 := BoardModel.new()
	b2.setup(7, 8, ItemDB.db, [])
	b2.place({"item_id": "garden_t3", "chain": "garden", "tier": 3}, 0)
	b2.place({"item_id": "garden_t3", "chain": "garden", "tier": 3}, 1)
	var ords: Array = OrderManager.orders_for_level(4)
	_check("L4 has order", ords.size() == 1)
	var dv: Dictionary = OrderManager.deliver(b2, 4, ords[0])
	_check("deliver ok", dv.get("ok") == true)
	_check("items consumed", b2.count_item("garden_t3") == 0)

	_check("autosave", SaveSystem.autosave())
	_check("reload", SaveSystem.load_game())

	var got := [false]
	AdService.set_consent(true)
	AdService.show_rewarded("test", func(r: Dictionary) -> void: got[0] = bool(r.get("ok", false)))
	_check("rewarded stub grants", got[0])

	SaveSystem.save_path = "user://merge_bloom_save_v3.dat"
	DirAccess.remove_absolute("user://test_playthrough_save.dat")
	print("test_playthrough: %d failures" % _fails)
	get_tree().quit(_fails)
