extends Control
## InfoPanel: single reusable overlay for collection / restoration / settings /
## quests / orders / pause / tutorial / complete / privacy / daily.
## Keeps every screen reachable and every button functional.

var kind := ""
var host
var args: Dictionary = {}

const TUTORIAL_TEXT := {
	"drag": "👆 Drag an item onto an empty tile to move it.",
	"merge": "✨ Tap 3 identical items — or drag one onto another — to merge!",
	"generator": "⚗ Tap a generator to create new items. It costs energy.",
	"order": "📦 When you have enough items, press Deliver to finish the order.",
	"inventory": "🗂 Your board is your inventory — keep it tidy to make big merges!",
	"new_chain_kitchen": "🍰 New chain unlocked: Mystic Kitchen!",
	"new_chain_workshop": "🪚 New chain unlocked: Forest Workshop!",
	"new_chain_crystal": "🔮 New chain unlocked: Crystal Alchemy!",
	"new_chain_sanctuary": "🧚 New chain unlocked: Fairy Sanctuary!",
	"generator_upgrade": "⬆️ You can upgrade generators with coins for better items.",
}

func setup(p_kind: String, p_host, p_args: Dictionary = {}) -> void:
	kind = p_kind
	host = p_host
	args = p_args
	name = "InfoPanel"

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(560, 0)
	center.add_child(card)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)
	var title := Label.new()
	title.text = _title()
	title.add_theme_font_size_override("font_size", 32)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Scroll wrapper: long lists (e.g. 40-row collection) must never push
	# the Close button off-screen on small/portrait displays.
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(520, 560)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	vb.add_child(scroll)
	_fill(body)
	var close := Button.new()
	close.text = "Close" if kind != "complete" else "Continue ➜"
	close.custom_minimum_size = Vector2(200, 56)
	close.pressed.connect(_on_close)
	vb.add_child(close)

func _title() -> String:
	return {
		"collection": "📖 Collection", "restoration": "🌍 World Restoration",
		"settings": "⚙ Settings", "quests": "📜 Quests", "orders": "🃏 Orders",
		"pause": "⏸ Paused", "tutorial": "🧭 How to Play", "complete": "🎉 Level Complete!",
		"privacy": "🔒 Privacy",
	}.get(kind, kind.capitalize())

func _body_label(parent: VBoxContainer, text: String, size: int = 20) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l

func _slider(parent: VBoxContainer, label: String, value: float) -> HSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(140, 0)
	l.add_theme_font_size_override("font_size", 20)
	row.add_child(l)
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = clampf(value, 0.0, 1.0)
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sl)
	return sl

func _fill(body: VBoxContainer) -> void:
	match kind:
		"collection":
			var got: Array = SaveSystem.get_player_value("collection", [])
			var count := 0
			for id in ItemDB.by_id.keys():
				var rec: Dictionary = ItemDB.by_id[id]
				var seen: bool = id in got
				_body_label(body, "%s %s — %s" % ["✅" if seen else "⬜", str(rec.get("display_name", id)), str(rec.get("rarity", ""))], 18)
				count += 1
			_body_label(body, "Discovered via merges. %d items total." % count, 18)
		"restoration":
			for a in RestorationManager.areas:
				var aid := str(a.get("id", ""))
				var st := RestorationManager.stage(aid)
				var names := ["Ruined", "Stage 1", "Stage 2", "Stage 3", "Stage 4"]
				var art := load("res://assets/backgrounds/restoration_%s_s%d.svg" % [aid, st]) as Texture2D
				if art != null:
					var tr := TextureRect.new()
					tr.texture = art
					tr.custom_minimum_size = Vector2(480, 160)
					tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					body.add_child(tr)
				_body_label(body, "%s: %s" % [str(a.get("name", "")), names[mini(st, 4)]], 20)
			_body_label(body, "Finish levels to restore each area. Art transforms per stage.", 18)
		"settings":
			_body_label(body, "Progress saves automatically. Version 1.0.0 MVP.", 20)
			var s: Dictionary = SaveSystem.get_player_value("settings", {"music": 0.8, "sfx": 0.9, "muted": false})
			var mus := _slider(body, "🎵 Music", float(s.get("music", 0.8)))
			mus.value_changed.connect(func(v: float) -> void: AudioService.set_music(v))
			var sfx := _slider(body, "🔔 SFX", float(s.get("sfx", 0.9)))
			sfx.value_changed.connect(func(v: float) -> void: AudioService.set_sfx(v))
			var mute := Button.new()
			mute.text = "🔇 Unmute" if bool(s.get("muted", false)) else "🔊 Mute all"
			mute.pressed.connect(func() -> void:
				var cur: Dictionary = SaveSystem.get_player_value("settings", {})
				AudioService.set_muted(not bool(cur.get("muted", false)))
				var now: Dictionary = SaveSystem.get_player_value("settings", {})
				mute.text = "🔇 Unmute" if bool(now.get("muted", false)) else "🔊 Mute all")
			body.add_child(mute)
			var ad := Button.new()
			ad.text = "🎬 Watch ad for +30 ⚡"
			ad.pressed.connect(func() -> void:
				AdService.show_rewarded("settings_bonus", func(r: Dictionary) -> void:
					if r.get("ok") and bool(r.get("verified", false)):
						EnergyService.add(30)))
			body.add_child(ad)
			var pr := Button.new()
			pr.text = "🔒 Privacy & Consent"
			pr.pressed.connect(func() -> void:
				queue_free()
				var scr: GDScript = load("res://scenes/ui/info_panel.gd")
				var p: Control = scr.new()
				p.setup("privacy", host)
				host.add_child(p))
			body.add_child(pr)
		"quests":
			for q in QuestManager.quests:
				var st: Dictionary = QuestManager.state(str(q.get("id", "")))
				var line := "%s — %d/%d" % [str(q.get("name", "")), int(st.get("progress", 0)), int(q.get("need", 1))]
				if bool(st.get("done", false)) and not bool(st.get("claimed", false)):
					var cb := Button.new()
					cb.text = "Claim: " + line
					cb.pressed.connect(func() -> void:
						QuestManager.claim(str(q.get("id", "")))
						queue_free())
					body.add_child(cb)
				else:
					_body_label(body, ("✅ " if bool(st.get("claimed", false)) else "• ") + line, 18)
		"orders":
			var lv := GameState.current_level_id
			for o in OrderManager.orders_for_level(lv):
				var rec: Dictionary = ItemDB.get_by_id(str(o.get("item_id", "")))
				_body_label(body, "Give %d× %s → 🪙%d ⚡%d" % [int(o.get("qty", 1)), str(rec.get("display_name", "?")), int(o.get("reward", {}).get("coins", 0)), int(o.get("reward", {}).get("energy", 0))], 20)
			if OrderManager.orders_for_level(lv).is_empty():
				_body_label(body, "No orders on this level — focus on the objective!", 20)
		"pause":
			_body_label(body, "Take a breath. Progress is auto-saved. 🌸", 20)
			var pm := Button.new()
			var ps: Dictionary = SaveSystem.get_player_value("settings", {})
			pm.text = "🔇 Unmute" if bool(ps.get("muted", false)) else "🔊 Mute"
			pm.pressed.connect(func() -> void:
				var cur: Dictionary = SaveSystem.get_player_value("settings", {})
				AudioService.set_muted(not bool(cur.get("muted", false)))
				var now2: Dictionary = SaveSystem.get_player_value("settings", {})
				pm.text = "🔇 Unmute" if bool(now2.get("muted", false)) else "🔊 Mute")
			body.add_child(pm)
			var pq := Button.new()
			pq.text = "🏠 Quit to menu"
			pq.pressed.connect(func() -> void:
				SaveSystem.autosave()
				get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn"))
			body.add_child(pq)
		"tutorial":
			for s in args.get("steps", []):
				_body_label(body, str(TUTORIAL_TEXT.get(s, s)), 22)
				EventBus.tutorial_step_done.emit(s)
				AnalyticsService.track("tutorial_step", {"step": s})
		"complete":
			var rw: Dictionary = LevelManager.get_level(int(args.get("level", 1))).get("reward", {})
			_body_label(body, "Stars: %s" % "★".repeat(int(args.get("stars", 1))), 28)
			_body_label(body, "Reward: 🪙%d 💎%d ⚡%d" % [int(rw.get("coins", 0)), int(rw.get("gems", 0)), int(rw.get("energy", 0))], 22)
			var newly: Array = RestorationManager.refresh_from_progress()
			for n in newly:
				_body_label(body, "🌍 %s restored to stage %d!" % [str(n.get("area", "")), int(n.get("stage", 0))], 20)
		"privacy":
			_body_label(body, "Merge & Bloom works fully offline. No account, no personal data collection in MVP. Ads use Google test units in development builds; on Android the UMP consent form governs personalized ads. Hosted privacy policy URL: TBD before Play release (see Play listing).", 20)
			var ump := Button.new()
			ump.text = "🔍 Re-check ad consent (UMP)"
			ump.pressed.connect(func() -> void:
				AdService.recheck_privacy_options()
				queue_free())
			body.add_child(ump)
			var g := Button.new()
			g.text = "✅ Grant ad consent"
			g.pressed.connect(func() -> void: AdService.set_consent(true); queue_free())
			body.add_child(g)
			var d := Button.new()
			d.text = "❌ Decline (no ads)"
			d.pressed.connect(func() -> void: AdService.set_consent(false); queue_free())
			body.add_child(d)

func _on_close() -> void:
	AudioService.sfx("button")
	if kind == "complete":
		var next := mini(int(args.get("level", 1)) + 1, 30)
		if LevelManager.is_unlocked(next):
			GameState.start_level(next)
			get_tree().change_scene_to_file("res://scenes/gameplay/gameplay.tscn")
		else:
			get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
	elif kind == "pause" and is_instance_valid(host) and host.has_method("_toggle_pause"):
		host._toggle_pause()
		queue_free()
	else:
		queue_free()
