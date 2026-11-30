extends Control
## LevelSelect: 30 buttons in scrollable grid, locked/completed/stars states.

func _ready() -> void:
	_build()

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.13, 0.08, 0.24)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 8)
	add_child(vb)
	var top := HBoxContainer.new()
	vb.add_child(top)
	var back := Button.new()
	back.text = "‹ Back"
	back.custom_minimum_size = Vector2(140, 56)
	back.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn"))
	top.add_child(back)
	var title := Label.new()
	title.text = "Select Level"
	title.add_theme_font_size_override("font_size", 36)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)
	var stars: Dictionary = SaveSystem.get_player_value("level_stars", {})
	for lv in LevelManager.levels:
		var lid := int(lv.get("id", 0))
		var b := Button.new()
		var unlocked := LevelManager.is_unlocked(lid)
		var st := int(stars.get(str(lid), 0))
		b.text = "%d\n%s%s" % [lid, str(lv.get("name", "")), ("\n" + "★".repeat(st)) if st > 0 else ""]
		b.custom_minimum_size = Vector2(200, 120)
		b.add_theme_font_size_override("font_size", 22)
		b.disabled = not unlocked
		if not unlocked:
			b.text = "%d\n🔒" % lid
		else:
			b.pressed.connect(_play.bind(lid))
		grid.add_child(b)

func _play(lid: int) -> void:
	AudioService.sfx("button")
	GameState.start_level(lid)
	get_tree().change_scene_to_file("res://scenes/gameplay/gameplay.tscn")
