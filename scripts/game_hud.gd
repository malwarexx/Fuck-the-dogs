extends Control
# HUD compacto y visual. Lee los datos de las etiquetas que ya actualiza main.

var main: Node = null
var _clock := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for l in [main.hp_label, main.hp_bar, main.wave_label, main.enemies_left_label, main.score_label, main._weapon_label]:
		if l:
			l.modulate.a = 0.0
	main.fps_label.position = Vector2(get_viewport_rect().size.x - 110.0, 152.0)
	if main.controls_label:   # las teclas se ven al empezar y luego se van
		main.controls_label.position.y = 160.0
		var tw := create_tween()
		tw.tween_interval(9.0)
		tw.tween_property(main.controls_label, "self_modulate:a", 0.0, 1.0)

func _process(delta: float) -> void:
	_clock += delta
	if _clock >= 0.1:   # 10 veces por segundo alcanza
		_clock = 0.0
		queue_redraw()

func _text(pos: Vector2, text: String, font_size: int, col: Color) -> void:
	var font := ThemeDB.fallback_font
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 5, Color.BLACK)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, col)

func _panel(r: Rect2) -> void:
	draw_rect(r, Color(0.05, 0.03, 0.07, 0.82))
	draw_rect(r, Color(0.55, 0.42, 0.22), false, 2.0)

# corazón de píxeles; fill de 0 a 1
const HEART_RED := Color(0.86, 0.10, 0.18)
const ICONS := {
	"cat": [["...XXXX", "...X..X", "...X..X", ".XXX..X", "XXXX.XX", ".XX.XXX"], Color(0.95, 0.20, 0.30)],
	"pelu": [[".X...X.", "XXX.XXX", ".X...X.", "..XXX..", ".XXXXX.", ".XX.XX."], Color(1.0, 0.45, 0.70)],
	"negro": [["...X...", "..XX...", ".XXXX..", ".XXXXX.", "XXX.XXX", ".XXXXX."], Color(0.20, 0.85, 0.35)],
	"diamond": [["..XXX..", ".XXXXX.", "XXXXXXX", ".XXXXX.", "..XXX..", "...X..."], Color(0.20, 0.85, 0.85)],
	"mago": [["..XXX..", "...X...", "..XXX..", ".XXXXX.", "XXXXXXX", ".XXXXX."], Color(0.68, 0.38, 1.0)],
	"catknight": [["XXXXXXX", "XXXXXXX", "XXXXXXX", ".XXXXX.", "..XXX..", "...X..."], Color(0.30, 0.55, 1.0)],
}

func _heart(at: Vector2, fill: float, tone: Color = HEART_RED) -> void:
	var rows := [".XX.XX.", "XXXXXXX", "XXXXXXX", ".XXXXX.", "..XXX..", "...X..."]
	var id: String = main.player.character_id
	if ICONS.has(id) and tone == HEART_RED:   # cada gato con su símbolo
		rows = ICONS[id][0]
		tone = ICONS[id][1]
	for y in rows.size():
		for x in 7:
			if rows[y][x] == "X":
				var on: bool = x < roundi(fill * 7.0)
				var col := tone if on else Color(0.20, 0.08, 0.11)
				if on and y == 1 and x == 1:
					col = Color(1.0, 0.65, 0.65)
				draw_rect(Rect2(at + Vector2(x, y) * 3.0, Vector2(3, 3)), col)

func _number(text: String) -> String:
	var found := ""
	for ch in text:
		if ch >= "0" and ch <= "9":
			found += ch
		elif found != "":
			break
	return found

func _draw() -> void:
	var p = main.player
	if not is_instance_valid(p):
		return
	# vida: un corazón cada 2 puntos
	var hearts := ceili(p.max_hp / 2.0)
	_panel(Rect2(14, 14, maxf(190.0, 16 + mini(hearts, 10) * 25), 34 + 22 * ((hearts - 1) / 10)))
	for i in hearts:
		_heart(Vector2(24 + (i % 10) * 25, 22 + (i / 10) * 22), clampf((p.hp_exact - i * 2) / 2.0, 0.0, 1.0))
	var top := 58.0 + 22 * ((hearts - 1) / 10)
	var gold := ceili(p.dia_gold / 2.0)   # corazones dorados de las manzanas
	for i in gold:
		_heart(Vector2(24 + (i % 10) * 25, top - 4 + (i / 10) * 22), clampf((p.dia_gold - i * 2) / 2.0, 0.0, 1.0), Color(1.0, 0.78, 0.15))
	if gold > 0:
		top += 22.0 * ((gold - 1) / 10 + 1)
	_text(Vector2(18, top + 12), main.wave_label.text, 15, Color(0.95, 0.80, 0.45))
	# enemigos restantes (calavera) y derrotados (espadas)
	var left := _number(main.enemies_left_label.text)
	var y := top + 24.0
	if left != "":
		draw_circle(Vector2(27, y + 7), 8.0, Color(0.88, 0.85, 0.75))
		draw_rect(Rect2(23, y + 12, 8, 6), Color(0.88, 0.85, 0.75))
		for dx in [-3.0, 3.0]:
			draw_circle(Vector2(27 + dx, y + 7), 2.2, Color.BLACK)
		_text(Vector2(40, y + 14), left, 16, Color.WHITE)
	var k := Vector2(86, y + 9)
	draw_line(k + Vector2(-8, -8), k + Vector2(8, 8), Color(0.75, 0.78, 0.85), 3.0)
	draw_line(k + Vector2(8, -8), k + Vector2(-8, 8), Color(0.75, 0.78, 0.85), 3.0)
	_text(Vector2(100, y + 14), _number(main.score_label.text), 16, Color.WHITE)
	# objetos seleccionables con Q: ataque y bombas
	if p.bombs > 0:
		var right: float = size.x - 20.0 - (p.unlocked_weapons.size() * 54.0 + 12.0 if p.character_id == "cat" else 0.0)
		var slot := Rect2(right - 48.0, size.y - 70.0, 48, 48)
		_panel(slot)
		var mid := slot.get_center()
		draw_circle(mid + Vector2(-2, 3), 13.0, Color(0.12, 0.12, 0.18))
		draw_circle(mid + Vector2(-7, -2), 3.0, Color(0.55, 0.55, 0.7))
		draw_line(mid + Vector2(5, -7), mid + Vector2(12, -15), Color(0.8, 0.65, 0.4), 3.0)
		draw_circle(mid + Vector2(13, -16), 4.0, Color(1.0, 0.6, 0.1))
		_text(slot.position + Vector2(28, 45), str(p.bombs), 16, Color.WHITE)
		_text(slot.position + Vector2(2, -8), "[%s]" % Controls.binding_name("weapon_next"), 12, Color(0.95, 0.85, 0.55))
		if p.holding_bomb:
			draw_rect(slot.grow(2), Color.WHITE, false, 3.0)
	# armas del Gatillo Guerrero, en casillas
	if p.character_id == "cat":
		var x: float = size.x - 20.0 - p.unlocked_weapons.size() * 54.0
		for i in p.unlocked_weapons.size():
			var id: String = p.unlocked_weapons[i]
			var r := Rect2(x + i * 54.0, size.y - 70.0, 48, 48)
			_panel(r)
			if id == p.current_weapon:
				draw_rect(r.grow(2), Color.WHITE, false, 3.0)
			var c: Vector2 = r.get_center()
			match id:
				"guitar":
					draw_circle(c + Vector2(-6, 7), 9.0, Color(0.85, 0.15, 0.3))
					draw_line(c + Vector2(-4, 5), c + Vector2(13, -13), Color(0.8, 0.65, 0.4), 4.0)
				"crossbow":
					draw_arc(c, 14.0, -2.4, 0.8, 12, Color(0.7, 0.5, 0.25), 4.0)
					draw_line(c + Vector2(-12, 12), c + Vector2(13, -13), Color.WHITE, 2.0)
				"staff":
					draw_line(c + Vector2(-12, 14), c + Vector2(8, -8), Color(0.6, 0.45, 0.3), 4.0)
					draw_circle(c + Vector2(10, -10), 6.0, Color(0.75, 0.35, 1.0))
				_:
					draw_line(c + Vector2(-13, 10), c + Vector2(6, -6), Color(0.55, 0.55, 0.6), 6.0)
					draw_circle(c + Vector2(9, -8), 7.0, Color(0.9, 0.7, 0.25))
			_text(r.position + Vector2(4, 14), str(i + 1), 12, Color(0.95, 0.85, 0.55))
