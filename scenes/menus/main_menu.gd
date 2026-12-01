extends Control
## Main Menu: logo, Play, level progress, collection, settings, daily reward, mute.

var _daily_btn: Button
var _status: Label

func _ready() -> void:
	if not EventBus.energy_changed.is_connected(_on_balances_changed):
		EventBus.energy_changed.connect(_on_balances_changed)
		EventBus.coins_changed.connect(_on_balances_changed)
		EventBus.gems_changed.connect(_on_balances_changed)
	_build()
	_refresh()

func _on_balances_changed(_a: int = 0, _b: int = 0) -> void:
	if is_instance_valid(_status):
		_refresh()

func _build() -> void:
	var bg_tex := load("res://assets/backgrounds/menu.svg") as Texture2D
	if bg_tex != null:
		var tbg := TextureRect.new()
		tbg.texture = bg_tex
		tbg.set_anchors_preset(Control.PRESET_FULL_RECT)
		tbg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tbg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tbg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tbg)
	else:
		var bg := ColorRect.new()
		bg.color = Color(0.16, 0.10, 0.28)
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	add_child(box)
	var title := Label.new()
	title.text = "MERGE & BLOOM"
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(1, 0.9, 0.55))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var sub := Label.new()
	sub.text = "A cozy magical merge adventure • PIPELINE-PROBE"
	sub.add_theme_font_size_override("font_size", 24)
	sub.add_theme_color_override("font_color", Color(0.9, 0.85, 1))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)
	_status = Label.new()
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 22)
	box.add_child(_status)
	for def in [
		["▶  Play", "_on_play"],
		["🗺  Levels", "_on_levels"],
		["📖  Collection", "_on_collection"],
		["🌍  Restoration", "_on_restoration"],
		["🎁  Daily Reward", "_on_daily"],
		["⚙  Settings", "_on_settings"],
	]:
		var b := Button.new()
		b.text = def[0]
		b.custom_minimum_size = Vector2(420, 64)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.add_theme_font_size_override("font_size", 28)
		b.pressed.connect(Callable(self, def[1]))
		box.add_child(b)
		if def[1] == "_on_daily":
			_daily_btn = b
	var mute := Button.new()
	mute.text = "🔊 Sound: On"
	mute.custom_minimum_size = Vector2(420, 56)
	mute.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mute.pressed.connect(_on_mute.bind(mute))
	box.add_child(mute)
	AudioService.play_music("res://assets/audio/music_theme.wav")

func _refresh() -> void:
	var completed: Array = SaveSystem.get_player_value("completed_levels", [])
	_status.text = "Level %d   •   %d / 30 complete   •   🪙%d  💎%d  ⚡%d" % [
		LevelManager.current_level(), completed.size(),
		EconomyService.coins(), EconomyService.gems(), EnergyService.current()]
	if _daily_btn:
		_daily_btn.disabled = not DailyRewards.can_claim()
		_daily_btn.text = "🎁  Daily Reward (Day %d)" % (mini(DailyRewards.streak() + 1, 7))

func _on_play() -> void:
	AudioService.sfx("button")
	var lv: int = LevelManager.current_level()
	if not LevelManager.is_unlocked(lv):
		lv = 1
	_open_gameplay(lv)

func _on_levels() -> void:
	AudioService.sfx("button")
	get_tree().change_scene_to_file("res://scenes/menus/level_select.tscn")

func _on_collection() -> void:
	AudioService.sfx("button")
	_show_panel("collection")

func _on_restoration() -> void:
	AudioService.sfx("button")
	_show_panel("restoration")

func _on_daily() -> void:
	AudioService.sfx("reward")
	var r: Dictionary = DailyRewards.claim()
	_refresh()
	_toast("Daily reward claimed! Day %d" % int(r.get("day", 1)) if r.get("ok") else "Already claimed — come back tomorrow!")

func _on_settings() -> void:
	AudioService.sfx("button")
	_show_panel("settings")

func _on_mute(b: Button) -> void:
	var s: Dictionary = SaveSystem.get_player_value("settings", {})
	AudioService.set_muted(not bool(s.get("muted", false)))
	var s2: Dictionary = SaveSystem.get_player_value("settings", {})
	b.text = "🔇 Sound: Off" if bool(s2.get("muted", false)) else "🔊 Sound: On"

func _open_gameplay(lv: int) -> void:
	GameState.start_level(lv)
	get_tree().change_scene_to_file("res://scenes/gameplay/gameplay.tscn")

func _show_panel(kind: String) -> void:
	var scr: GDScript = load("res://scenes/ui/info_panel.gd")
	var p: Control = scr.new()
	p.setup(kind, self)
	add_child(p)

func _toast(msg: String) -> void:
	var t := Label.new()
	t.text = msg
	t.add_theme_font_size_override("font_size", 24)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	t.position.y -= 140
	add_child(t)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_callback(t.queue_free)
