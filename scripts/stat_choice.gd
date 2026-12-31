extends CanvasLayer
# Panel de subida de nivel: elige entre DAÑO / ENERGÍA / RESISTENCIA.
# Mientras está abierto la partida queda en pausa; se elige con clic o teclas 1-3.

signal stat_chosen(kind: String)

const OPTIONS := [
	{
		"id": "dmg", "title": "DAÑO", "glyph": "ATQ", "color": Color(1.0, 0.42, 0.30),
		"desc": "+7% de daño en todos tus ataques.",
	},
	{
		"id": "energy", "title": "ENERGÍA", "glyph": "MAG", "color": Color(0.30, 0.82, 1.0),
		"desc": "+8% de carga de especial y -4% de recarga del dash.",
	},
	{
		"id": "res", "title": "RESISTENCIA", "glyph": "VID", "color": Color(0.48, 0.92, 0.48),
		"desc": "+1 de vida máxima y -3% de daño recibido.",
	},
]

var _built := false
var _root: Control = null
var _title: Label = null
var _subtitle: Label = null
var _cards: Dictionary = {}
var _current_labels: Dictionary = {}

func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

func _build() -> void:
	if _built:
		return
	_built = true
	var root := Control.new()
	root.name = "Root"
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	_root = root

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.015, 0.03, 0.78)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 16)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(col)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 28)
	_title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.38))
	_title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	_title.add_theme_constant_override("shadow_offset_y", 3)
	col.add_child(_title)

	_subtitle = Label.new()
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.add_theme_font_size_override("font_size", 15)
	_subtitle.add_theme_color_override("font_color", Color(0.90, 0.84, 0.72))
	col.add_child(_subtitle)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 26)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(row)

	for i in range(OPTIONS.size()):
		var opt: Dictionary = OPTIONS[i]
		var kind: String = opt["id"]
		var tint: Color = opt["color"]
		var card := Button.new()
		card.custom_minimum_size = Vector2(236, 306)
		card.focus_mode = Control.FOCUS_NONE
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.add_theme_stylebox_override("normal", _card_style(tint, 0.16, 2))
		card.add_theme_stylebox_override("hover", _card_style(tint, 0.30, 3))
		card.add_theme_stylebox_override("pressed", _card_style(tint, 0.42, 3))
		card.pressed.connect(_choose.bind(kind))
		row.add_child(card)
		_cards[kind] = card

		var inner := VBoxContainer.new()
		inner.set_anchors_preset(Control.PRESET_FULL_RECT)
		inner.offset_left = 16.0
		inner.offset_right = -16.0
		inner.offset_top = 14.0
		inner.offset_bottom = -14.0
		inner.alignment = BoxContainer.ALIGNMENT_CENTER
		inner.add_theme_constant_override("separation", 8)
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(inner)

		var key_lbl := Label.new()
		key_lbl.text = "[%d]" % (i + 1)
		key_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		key_lbl.add_theme_font_size_override("font_size", 14)
		key_lbl.add_theme_color_override("font_color", Color(0.92, 0.86, 0.66))
		key_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(key_lbl)

		var glyph := Label.new()
		glyph.text = opt["glyph"]
		glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		glyph.add_theme_font_size_override("font_size", 40)
		glyph.add_theme_color_override("font_color", tint)
		glyph.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
		glyph.add_theme_constant_override("shadow_offset_y", 3)
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(glyph)

		var title := Label.new()
		title.text = opt["title"]
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 23)
		title.add_theme_color_override("font_color", tint)
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(title)

		var current := Label.new()
		current.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		current.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		current.add_theme_font_size_override("font_size", 13)
		current.add_theme_color_override("font_color", Color(0.95, 0.90, 0.76))
		current.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(current)
		_current_labels[kind] = current

		var sep := ColorRect.new()
		sep.color = Color(tint.r, tint.g, tint.b, 0.45)
		sep.custom_minimum_size = Vector2(150, 2)
		sep.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(sep)

		var desc := Label.new()
		desc.text = opt["desc"]
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.custom_minimum_size = Vector2(196, 0)
		desc.add_theme_font_size_override("font_size", 14)
		desc.add_theme_color_override("font_color", Color(0.92, 0.90, 0.86))
		desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(desc)

	var hint := Label.new()
	hint.text = "Elige con clic o con las teclas 1 / 2 / 3  •  la partida está en pausa"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.72, 0.68, 0.60))
	col.add_child(hint)

func _card_style(tint: Color, bg_alpha: float, border: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07 + tint.r * 0.05, 0.055 + tint.g * 0.04, 0.08 + tint.b * 0.05, 0.96)
	sb.border_color = Color(tint.r, tint.g, tint.b, bg_alpha + 0.45)
	sb.set_border_width_all(border)
	sb.set_corner_radius_all(7)
	sb.shadow_color = Color(tint.r, tint.g, tint.b, bg_alpha * 0.5)
	sb.shadow_size = 8
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	return sb

func open(char_name: String, level: int, stats: Dictionary) -> void:
	_build()
	_title.text = "¡NIVEL %d ALCANZADO!" % level
	_subtitle.text = "Elige una estadística para %s" % char_name
	var dmg := int(stats.get("dmg", 0))
	var energy := int(stats.get("energy", 0))
	var res := int(stats.get("res", 0))
	var cur: Dictionary = _current_labels
	(cur["dmg"] as Label).text = "Actual: +%d%% de daño" % (dmg * 7)
	(cur["energy"] as Label).text = "Actual: +%d%% de carga · -%d%% dash" % [energy * 8, mini(40, energy * 4)]
	(cur["res"] as Label).text = "Actual: +%d de vida · -%d%% de daño recibido" % [res, mini(30, res * 3)]
	visible = true
	if _root != null:
		_root.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_root, "modulate:a", 1.0, 0.14)

func close() -> void:
	visible = false
	if _root != null:
		_root.modulate.a = 1.0

func _choose(kind: String) -> void:
	if not visible:
		return
	visible = false
	stat_chosen.emit(kind)

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kind := ""
		match event.keycode:
			KEY_1, KEY_KP_1: kind = "dmg"
			KEY_2, KEY_KP_2: kind = "energy"
			KEY_3, KEY_KP_3: kind = "res"
		if kind != "":
			get_viewport().set_input_as_handled()
			_choose(kind)
