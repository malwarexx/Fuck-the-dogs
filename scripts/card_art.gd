extends RefCounted
# Carta de mejora estilo piedra: marco, tablilla brillante, texto y tecla rápida

const SYMBOL := {
	"faster_attack": "rayo", "more_damage": "espada", "multishot": "orbes", "move_speed": "bota", "heal_and_hp": "corazon",
	"pogo_shield": "escudo", "homing_shots": "estrella", "piercing_shots": "flecha", "vampiric_fang": "colmillo", "dash_nova": "nota",
	"bullet_size": "bomba", "crit_pact": "estrella", "diamond_sweep": "espada", "diamond_knockback": "rayo",
}
const KIND := {"icon_faster_attack": "rayo", "icon_more_damage": "espada", "icon_multishot": "orbes", "icon_move_speed": "bota", "icon_heal_and_hp": "corazon", "icon_pogo_shield": "escudo"}

static func _tex(name: String) -> Texture2D:
	return load("res://assets/cards/%s.png" % name)

static func _image(parent: Control, name: String, at: Rect2, tint: Color = Color.WHITE) -> void:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.texture = _tex(name)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.position = at.position
	t.size = at.size
	t.modulate = tint
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)

static func _label(parent: Control, text: String, at: Rect2, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("line_spacing", -1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	l.position = at.position
	l.size = at.size
	return l

# Devuelve una carta de 240x320; on_pick se llama al hacer click o pulsar su número
static func make(data: Dictionary, number: int, on_pick: Callable) -> Control:
	var card := Control.new()
	card.custom_minimum_size = Vector2(240, 320)
	card.size = Vector2(240, 320)
	var col: Color = data["color"]
	_image(card, "marco", Rect2(0, 0, 240, 320))
	_label(card, data["title"], Rect2(18, 12, 204, 38), 16, Color(0.93, 0.87, 0.80))
	_image(card, "brillo", Rect2(52, 45, 136, 136), Color(col, 1.0).lerp(Color(0.55, 0.20, 0.85), 0.35))
	var symbol: String = data.get("symbol", SYMBOL.get(data["id"], KIND.get(data.get("tex_id", ""), "estrella")))
	_image(card, symbol, Rect2(72, 46, 96, 128))
	var parts: PackedStringArray = String(data["desc"]).split("\n", true, 1)
	var flavor: String = parts[1] if parts.size() > 1 else ""
	_label(card, flavor, Rect2(20, 176, 200, 42), 12, Color(0.72, 0.65, 0.63))
	_label(card, parts[0], Rect2(20, 220, 200, 56), 14, col.lightened(0.15))
	_label(card, "[%d]  Usar" % number, Rect2(20, 283, 200, 22), 13, Color(0.82, 0.76, 0.66))
	var btn := Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		btn.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	btn.size = Vector2(240, 320)
	var key := InputEventKey.new()
	key.keycode = KEY_0 + number
	var shortcut := Shortcut.new()
	shortcut.events = [key]
	btn.shortcut = shortcut
	btn.shortcut_feedback = false
	btn.mouse_entered.connect(func(): card.modulate = Color(1.35, 1.3, 1.2, card.modulate.a))
	btn.mouse_exited.connect(func(): card.modulate = Color(1, 1, 1, card.modulate.a))
	btn.pressed.connect(on_pick)
	card.add_child(btn)
	preload("res://scripts/rarity.gd").decorate(card, data["id"], 240.0, 320.0)
	card.move_child(btn, -1)
	return card
