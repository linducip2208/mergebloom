extends Control
class_name MergeItemView
## Visual cell: rounded panel + emoji glyph + tier pips + selection highlight.
## Emoji glyphs are bundled text (no art dependency); ComfyUI icons swap in
## via ItemDB "icon" path when assets land (see ART_DIRECTION.md).

signal pressed_view(cell: int)

const GLYPHS := {
	"garden": ["🌱","🌿","🪴","🌷","🌸","🌺","💎","🌟"],
	"kitchen": ["🫐","🧺","🍯","🥣","🥐","🍰","👑","🎉"],
	"workshop": ["🪵","🪵","🪚","🧰","🪑","🏠","🏭","🏆"],
	"crystal": ["✨","🔮","💠","💠","🪨","💎","👑","💖"],
	"sanctuary": ["🧚","🌰","🌼","🏠","🏮","🌳","🏰","🌟"],
}
const CHAIN_COLORS := {
	"garden": Color(0.35, 0.85, 0.5), "kitchen": Color(1.0, 0.7, 0.35),
	"workshop": Color(0.85, 0.6, 0.35), "crystal": Color(0.5, 0.75, 1.0),
	"sanctuary": Color(0.9, 0.6, 1.0),
}

var cell_index: int = -1
var item: Dictionary = {}
var selected := false
## Last touch tap (cell + msec). Touch is the source of truth on mobile:
## a tap arrives as ScreenTouch plus an emulated MouseButton (sometimes much
## later on laggy devices). The emulated mouse echo on the same cell is
## ignored so one tap can never select-then-deselect.
var _last_tap := {"t": -100000, "c": -999}
var _panel: Panel
var _icon: TextureRect
var _glyph: Label
var _tier: Label

static var _tex_cache := {}

static func icon_for(item_id: String) -> Texture2D:
	if _tex_cache.has(item_id):
		return _tex_cache[item_id]
	var tex: Texture2D = null
	var rec: Dictionary = ItemDB.get_by_id(item_id)
	var path := str(rec.get("icon", ""))
	if path != "" and ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	_tex_cache[item_id] = tex
	return tex

func _init(p_cell: int = -1, p_item: Dictionary = {}) -> void:
	cell_index = p_cell
	item = p_item

func _ready() -> void:
	custom_minimum_size = Vector2(84, 84)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_panel = Panel.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	_icon = TextureRect.new()
	_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icon)
	_glyph = Label.new()
	_glyph.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_glyph.add_theme_font_size_override("font_size", 40)
	_glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_glyph)
	_tier = Label.new()
	_tier.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_tier.add_theme_font_size_override("font_size", 16)
	_tier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tier)
	gui_input.connect(_on_gui_input)
	refresh()

func refresh() -> void:
	if not is_node_ready():
		return
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(14)
	sb.border_width_bottom = 3
	sb.border_width_top = 1
	sb.border_width_left = 2
	sb.border_width_right = 2
	if item.is_empty():
		sb.bg_color = Color(1, 1, 1, 0.07)
		sb.border_color = Color(1, 1, 1, 0.15)
		_icon.texture = null
		_icon.visible = false
		_glyph.text = ""
		_glyph.visible = false
		_tier.text = ""
	else:
		var chain := str(item.get("chain", "garden"))
		var tier := int(item.get("tier", 1))
		var base: Color = CHAIN_COLORS.get(chain, Color(0.7, 0.7, 0.9))
		sb.bg_color = Color(base.r * 0.35 + 0.15, base.g * 0.35 + 0.15, base.b * 0.35 + 0.2, 1.0)
		sb.border_color = Color.YELLOW if selected else base.lightened(0.3)
		sb.border_width_bottom = 5 if selected else 3
		var glyphs: Array = GLYPHS.get(chain, ["❓"])
		var tex := icon_for(str(item.get("item_id", "")))
		if tex != null:
			_icon.texture = tex
			_icon.visible = true
			_glyph.visible = false
		else:
			# Fallback for missing art (e.g. unimported): emoji glyph.
			_icon.visible = false
			_glyph.visible = true
			_glyph.text = glyphs[clampi(tier, 1, 8) - 1]
		var rec: Dictionary = ItemDB.get_by_id(str(item.get("item_id", "")))
		_tier.text = "T%d" % tier
		_tier.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
		tooltip_text = str(rec.get("display_name", item.get("item_id", "")))
	_panel.add_theme_stylebox_override("panel", sb)

func set_selected(v: bool) -> void:
	selected = v
	refresh()

func pop_in() -> void:
	scale = Vector2(0.3, 0.3)
	pivot_offset = size / 2.0
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", Vector2.ONE, 0.28)

func flash_merge() -> void:
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.25, 1.25), 0.12)
	tw.tween_property(self, "scale", Vector2.ONE, 0.18)

func _on_gui_input(event: InputEvent) -> void:
	# input emulation on, a real tap can arrive as BOTH (either order). Accept
	# either, but drop the emulated duplicate on the same cell (500 ms) so
	# one tap never acts as select-then-instant-deselect.
	var is_tap := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		is_tap = true
	elif event is InputEventScreenTouch and event.pressed:
		is_tap = true
	if not is_tap:
		return
	var now := int(Time.get_ticks_msec())
	if now - int(_last_tap.get("t", -100000)) < 500 and int(_last_tap.get("c", -999)) == cell_index:
		return
	_last_tap = {"t": now, "c": cell_index}
	pressed_view.emit(cell_index)
