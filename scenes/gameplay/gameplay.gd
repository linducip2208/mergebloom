extends Control
## Gameplay: board view + drag&drop + tap-select + generators + HUD + objective.
## Owns a BoardModel (pure state) and renders MergeItemView cells.

const ItemView = preload("res://scenes/gameplay/merge_item.gd")
const ItemDefsRef = preload("res://scripts/merge/item_defs.gd")
const BoardModelRef = preload("res://scripts/merge/board_model.gd")

var board
var level: Dictionary = {}
var level_id: int = 1
var grid: GridContainer
var views: Dictionary = {}  # cell -> MergeItemView
var selected: Array = []    # selected cell indices (same identity)
var hud_labels: Dictionary = {}
var objective_label: Label
var deliver_btn: Button
var hint_btn: Button
var root_box: VBoxContainer
var _drag_from: int = -1
var _drag_ghost: Label
var _paused := false

func _ready() -> void:
	level_id = GameState.current_level_id
	level = LevelManager.get_level(level_id)
	if level.is_empty():
		push_error("Gameplay: unknown level")
		return
	_build_chrome()
	_setup_board()
	_build_generator_bar()
	_render_board()
	_maybe_tutorial()
	_refresh_all()
	AudioService.play_music("res://assets/audio/music_theme.wav")
	AdService.preload_rewarded()
	AdService.preload_interstitial()

# ---------- Setup ----------
func _setup_board() -> void:
	board = BoardModelRef.new()
	var cols := int(ProjectSettings.get_setting("gameplay/board_cols", 7))
	var rows := int(ProjectSettings.get_setting("gameplay/board_rows", 8))
	board.board_changed.connect(_on_board_changed)
	board.merged.connect(_on_merged)
	board.merge_rejected.connect(_on_rejected)
	# Resume in-progress board if the player left mid-level (offline resume).
	var initial := _seed_items()
	var snap: Dictionary = SaveSystem.get_player_value("board", {})
	if int(snap.get("level", 0)) == level_id and snap.has("items"):
		initial = snap["items"]
	board.setup(cols, rows, ItemDB.db, initial)

func _seed_items() -> Array:
	## Deterministic starter kit so every level is solvable without waiting:
	## 3x t1 of primary chain + one tier T-2 + one tier T-3 when T>=4.
	var out: Array = []
	var obj: Dictionary = level.get("objective", {})
	var chain := str(obj.get("chain", "garden"))
	var gens: Array = level.get("generators", ["garden_pot"])
	if obj.get("type") == "deliver":
		var rec: Dictionary = ItemDB.get_by_id(str(obj.get("item_id", "")))
		chain = str(rec.get("chain_id", "garden"))
	var t1: String = ItemDefsRef.item_id_of(chain, 1, ItemDB.db)
	var ci := 0
	for k in 3:
		out.append({"cell": ci, "item_id": t1, "chain": chain, "tier": 1})
		ci += 1
	var need_tier := int(obj.get("tier", 2)) if obj.get("type") == "collect_tier" else 3
	for t in [need_tier - 2, need_tier - 3]:
		if t >= 2:
			var iid: String = ItemDefsRef.item_id_of(chain, t, ItemDB.db)
			if iid != "":
				out.append({"cell": ci, "item_id": iid, "chain": chain, "tier": t})
				ci += 1
	# Second chain taster when multi-generator level.
	if gens.size() > 1:
		var g2: Dictionary = GeneratorDB.get_def(str(gens[1]))
		var c2 := str(g2.get("chain_id", ""))
		if c2 != "" and c2 != chain:
			var i2: String = ItemDefsRef.item_id_of(c2, 1, ItemDB.db)
			out.append({"cell": ci, "item_id": i2, "chain": c2, "tier": 1})
	return out

# ---------- Chrome (HUD + board + panels, all code-built) ----------
func _build_chrome() -> void:
	var bg_tex := load("res://assets/backgrounds/gameplay.svg") as Texture2D
	if bg_tex != null:
		var bg := TextureRect.new()
		bg.texture = bg_tex
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)
	else:
		var bg := ColorRect.new()
		bg.color = Color(0.13, 0.09, 0.26)
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(bg)
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 6)
	add_child(root)
	root_box = root
	# Top HUD
	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 10)
	root.add_child(hud)
	for key in ["level", "energy", "coins", "gems"]:
		var l := Label.new()
		l.add_theme_font_size_override("font_size", 20)
		hud.add_child(l)
		hud_labels[key] = l
	var pause := Button.new()
	pause.text = "II"
	pause.custom_minimum_size = Vector2(56, 44)
	pause.pressed.connect(_toggle_pause)
	hud.add_child(pause)
	objective_label = Label.new()
	objective_label.add_theme_font_size_override("font_size", 22)
	objective_label.add_theme_color_override("font_color", Color(1, 0.93, 0.6))
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(objective_label)
	# Board in centered aspect box
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(center)
	grid = GridContainer.new()
	grid.columns = int(ProjectSettings.get_setting("gameplay/board_cols", 7))
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	center.add_child(grid)
	# Action row: hint + deliver + menu
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	root.add_child(actions)
	hint_btn = Button.new()
	hint_btn.text = "💡 Hint"
	hint_btn.custom_minimum_size = Vector2(160, 56)
	hint_btn.pressed.connect(_on_hint)
	actions.add_child(hint_btn)
	deliver_btn = Button.new()
	deliver_btn.text = "📦 Deliver"
	deliver_btn.custom_minimum_size = Vector2(200, 56)
	deliver_btn.pressed.connect(_on_deliver)
	actions.add_child(deliver_btn)
	var back := Button.new()
	back.text = "‹ Menu"
	back.custom_minimum_size = Vector2(160, 56)
	back.pressed.connect(func() -> void:
		SaveSystem.autosave()
		get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn"))
	actions.add_child(back)
	# Quest quick button row
	var qrow := HBoxContainer.new()
	qrow.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(qrow)
	var qb := Button.new()
	qb.text = "📜 Quests"
	qb.pressed.connect(func() -> void: _show_panel("quests"))
	qrow.add_child(qb)
	var cb := Button.new()
	cb.text = "🃏 Orders"
	cb.pressed.connect(func() -> void: _show_panel("orders"))
	qrow.add_child(cb)

func _build_generator_bar() -> void:
	var bar := HBoxContainer.new()
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 10)
	root_box.add_child(bar)
	for gid in level.get("generators", []):
		var d: Dictionary = GeneratorDB.get_def(str(gid))
		var b := Button.new()
		b.text = "⚗ %s" % str(d.get("display_name", gid))
		b.custom_minimum_size = Vector2(200, 60)
		b.pressed.connect(_on_generate.bind(str(gid)))
		b.tooltip_text = "Tap to generate • costs energy"
		bar.add_child(b)

# ---------- Rendering ----------
func _render_board() -> void:
	for c in grid.get_children():
		c.queue_free()
	views.clear()
	for i in board.total_cells():
		var v: MergeItemView = ItemView.new(i, board.get_cell(i))
		v.pressed_view.connect(_on_cell_tapped)
		grid.add_child(v)
		views[i] = v
		if not board.get_cell(i).is_empty():
			v.pop_in()
	_apply_selection_visual()

func _on_board_changed() -> void:
	SaveSystem.mark_dirty()
	var snap: Dictionary = board.to_snapshot()
	snap["level"] = level_id
	SaveSystem.set_player_value("board", snap)
	for i in views.keys():
		var mv: MergeItemView = views[i] as MergeItemView
		mv.item = board.get_cell(i)
		mv.refresh()
	_apply_selection_visual()
	_refresh_all()
	_check_win()

func _apply_selection_visual() -> void:
	for i in views.keys():
		(views[i] as MergeItemView).set_selected(i in selected)

func _refresh_all() -> void:
	hud_labels["level"].text = "Lv %d" % level_id
	hud_labels["energy"].text = "⚡%d" % EnergyService.current()
	hud_labels["coins"].text = "🪙%d" % EconomyService.coins()
	hud_labels["gems"].text = "💎%d" % EconomyService.gems()
	objective_label.text = "🎯 " + _objective_text()
	deliver_btn.visible = str(level.get("objective", {}).get("type", "")) == "deliver"

func _objective_text() -> String:
	var obj: Dictionary = level.get("objective", {})
	if obj.get("type") == "deliver":
		var rec: Dictionary = ItemDB.get_by_id(str(obj.get("item_id", "")))
		var st: Dictionary = OrderManager.level_delivery(level_id)
		return "Deliver %d× %s (%d/%d)" % [int(obj.get("qty", 1)), str(rec.get("display_name", "?")), int(st.get("delivered", 0)), int(obj.get("qty", 1))]
	var chain := str(obj.get("chain", ""))
	var tier := int(obj.get("tier", 1))
	var rec2: Dictionary = ItemDefsRef.get_item(chain, tier, ItemDB.db)
	var n: int = board.count_chain_tier_at_least(chain, tier) if board else 0
	return "Have %d× %s (tier %d+) — %d/%d" % [int(obj.get("qty", 1)), str(rec2.get("display_name", "?")), tier, n, int(obj.get("qty", 1))]

# ---------- Input: tap-select + drag&drop ----------
func _on_cell_tapped(ci: int) -> void:
	if _paused:
		return
	var tapped: Dictionary = board.get_cell(ci)
	if tapped.is_empty():
		if selected.size() == 1:
			_do_move(selected[0], ci)
		else:
			selected.clear()
			_apply_selection_visual()
		return
	if selected.is_empty():
		selected = [ci]
		AudioService.sfx("select")
		_apply_selection_visual()
		return
	var first: Dictionary = board.get_cell(selected[0])
	if ci in selected:
		selected.erase(ci)
		_apply_selection_visual()
		return
	if _same_identity(first, tapped):
		selected.append(ci)
		AudioService.sfx("select")
		if selected.size() >= 3:
			_do_merge(selected.slice(0, 3))
		else:
			_apply_selection_visual()
	else:
		# Different item: drag-like move/swap onto it, select new.
		_do_move(selected[0], ci)

func _same_identity(a: Dictionary, b: Dictionary) -> bool:
	return str(a.get("item_id", "")) == str(b.get("item_id", "")) and not a.is_empty()

func _do_move(from_c: int, to_c: int) -> void:
	var res: Dictionary = board.move_or_swap(from_c, to_c)
	selected.clear()
	if res.get("ok"):
		AudioService.sfx("move")
		GameState.moves_made += 1
		# After a swap, a triple may now exist at target — try auto merge hint only.
	else:
		AudioService.sfx("error")
	_apply_selection_visual()

func _do_merge(triple: Array) -> void:
	selected.clear()
	var res: Dictionary = board.try_merge(triple)
	if res.get("ok"):
		AudioService.sfx("merge")
		GameState.merges_made += 1
		var v: MergeItemView = views.get(int(triple[2])) as MergeItemView
		if v:
			v.flash_merge()
		EventBus.item_merged.emit(str(res.get("chain", "")), int(res.get("tier", 1)) - 1, int(res.get("tier", 1)), 3)
		CollectionTracker.register(str(res.get("item_id", "")))
		QuestManager.on_event("merged", {"count": 1, "chain": str(res.get("chain", ""))})
		AnalyticsService.track("item_merged", {"chain": str(res.get("chain", "")), "tier": int(res.get("tier", 0))})
		_check_evolution_reward(int(res.get("tier", 0)))
	else:
		AudioService.sfx("error")

func _on_merged(_c: String, _f: int, _t: int, _cell: int, _id: String) -> void:
	pass

func _on_rejected(reason: String) -> void:
	AudioService.sfx("error")
	_flash_objective("Can't do that: %s" % reason)

func _flash_objective(msg: String) -> void:
	objective_label.text = msg
	await get_tree().create_timer(1.2).timeout
	if is_instance_valid(objective_label):
		_refresh_all()

# ---------- Generators / hint / deliver ----------
func _on_generate(gid: String) -> void:
	if _paused:
		return
	var res: Dictionary = GeneratorDB.produce(board, -1, gid)
	if res.get("ok"):
		AudioService.sfx("generate")
		QuestManager.on_event("generated", {"count": 1})
	else:
		AudioService.sfx("error")
		var r := str(res.get("reason", ""))
		if r == "no_energy":
			_offer_energy_ad()
		else:
			_flash_objective("Generator not ready (%s)" % r)

func _offer_energy_ad() -> void:
	AdService.show_rewarded("low_energy", func(result: Dictionary) -> void:
		if result.get("ok") and bool(result.get("verified", false)):
			EnergyService.add(30)
			_refresh_all()
		else:
			_flash_objective("Not enough energy — wait for regen"))

func _on_hint() -> void:
	AudioService.sfx("button")
	var m: Dictionary = board.auto_find_merge()
	if m.is_empty():
		_flash_objective("No merge available — generate more items!")
		return
	var cells3: Array = m["cells"]
	for ci in cells3:
		var v: MergeItemView = views.get(ci) as MergeItemView
		if v:
			v.flash_merge()
	_flash_objective("Try merging those %s!" % str(m.get("chain", "")))

func _on_deliver() -> void:
	var orders := OrderManager.orders_for_level(level_id)
	if orders.is_empty():
		return
	var res: Dictionary = OrderManager.deliver(board, level_id, orders[0])
	if res.get("ok"):
		AudioService.sfx("reward")
		_refresh_all()
		_check_win()
	else:
		AudioService.sfx("error")
		_flash_objective("Need more items to deliver")

# ---------- Win / pause / tutorial ----------
func _check_win() -> void:
	if GameState.phase != GameState.Phase.PLAYING:
		return
	var chk: Dictionary = LevelManager.check_objective(board, level_id)
	if bool(chk.get("done", false)):
		var stars := 3 if GameState.moves_made <= 30 else (2 if GameState.moves_made <= 60 else 1)
		AudioService.sfx("complete")
		GameState.complete_level(level_id, stars)
		RestorationManager.refresh_from_progress()
		SaveSystem.autosave()
		_show_complete(stars)
		if AdService.interstitial_eligible():
			AdService.show_interstitial("level_complete")

func _check_evolution_reward(tier: int) -> void:
	if tier >= 5:
		EconomyService.add_coins(10 * tier, "evolution_bonus")

func _toggle_pause() -> void:
	_paused = not _paused
	_show_panel("pause" if _paused else "")
	if not _paused:
		for c in get_children():
			if c.name == "InfoPanel":
				c.queue_free()

func _show_complete(stars: int) -> void:
	var scr: GDScript = load("res://scenes/ui/info_panel.gd")
	var p: Control = scr.new()
	p.setup("complete", self, {"stars": stars, "level": level_id})
	add_child(p)

func _show_panel(kind: String) -> void:
	if kind == "":
		return
	var scr: GDScript = load("res://scenes/ui/info_panel.gd")
	var p: Control = scr.new()
	p.setup(kind, self)
	add_child(p)

func _maybe_tutorial() -> void:
	var steps: Array = level.get("tutorial", [])
	if steps.is_empty():
		return
	var done: Array = SaveSystem.get_player_value("tutorial_done", [])
	var fresh: Array = steps.filter(func(s): return not (s in done))
	if fresh.is_empty():
		return
	var scr: GDScript = load("res://scenes/ui/info_panel.gd")
	var p: Control = scr.new()
	p.setup("tutorial", self, {"steps": fresh})
	add_child(p)
	for s in fresh:
		done.append(s)
	SaveSystem.set_player_value("tutorial_done", done)
	SaveSystem.autosave()

func _unhandled_input(event: InputEvent) -> void:
	var pressed := false
	var released := false
	var pos := Vector2.ZERO
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = event.pressed
		released = not event.pressed
		pos = event.position
	elif event is InputEventScreenTouch:
		pressed = event.pressed
		released = not event.pressed
		pos = event.position
	else:
		return
	if pressed:
		_drag_from = _cell_at(pos)
	elif released:
		if _drag_from >= 0:
			var to := _cell_at(pos)
			if to >= 0 and to != _drag_from:
				_drag_move(_drag_from, to)
		_drag_from = -1

func _cell_at(pos: Vector2) -> int:
	for i in views.keys():
		var v: Control = views[i] as Control
		if v != null and v.get_global_rect().has_point(pos):
			return i
	return -1

func _drag_move(from_c: int, to_c: int) -> void:
	var a: Dictionary = board.get_cell(from_c)
	var b: Dictionary = board.get_cell(to_c)
	if a.is_empty():
		return
	if b.is_empty():
		_do_move(from_c, to_c)
		return
	if _same_identity(a, b):
		# Drag-onto-same: merge if a third identical exists anywhere.
		var cells: Array = []
		for i in board.total_cells():
			if _same_identity(board.get_cell(i), a):
				cells.append(i)
		if cells.size() >= 3:
			# Prefer the drop target as landing cell; consume 3 DISTINCT cells.
			cells.erase(to_c)
			cells.erase(from_c)
			_do_merge([from_c, cells[0], to_c] if from_c != to_c else cells.slice(0, 3))
		else:
			_flash_objective("Need 3 identical to merge")
	else:
		_do_move(from_c, to_c)
