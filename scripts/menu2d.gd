extends Control
# Menú principal 2D, estilo caricatura de trazo grueso. Sin nada en 3D.

const OLD = preload("res://scripts/start_menu.gd")   # solo para los datos de cada gato
const INK := Color(0.09, 0.05, 0.08)
const CHARS := ["cat", "pelu", "negro", "diamond", "mago", "catknight"]
const FUR := {"cat": Color(0.38, 0.34, 0.48), "pelu": Color(1.0, 0.62, 0.76), "negro": Color(0.20, 0.18, 0.24),
	"diamond": Color(0.35, 0.90, 0.92), "mago": Color(0.58, 0.37, 0.24), "catknight": Color(0.96, 0.82, 0.58)}

var _vista := "inicio"     # inicio | gatos | controles
var _foco := 0
var _t := 0.0
var _zonas: Array = []     # [rect, Callable]
var _esperando := ""       # acción que se está reasignando
var _jugando := false

func _ready() -> void:
	preload("res://scripts/mouse_look.gd").apply_cursor()
	if not Controls._instance:
		add_child(Controls.new())
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if not Player.CHARACTERS.has(Player.selected_character):
		Player.selected_character = "cat"
	if not SoundManager.is_music_playing():
		SoundManager.play_menu_music()

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

# ── acciones ───────────────────────────────────────────────
func _botones() -> Array:
	return [["¡JUGAR!", _jugar], ["GATITOS", _ir.bind("gatos")], ["CONTROLES", _ir.bind("controles")],
		["OPCIONES", Ajustes.alternar], ["SALIR", get_tree().quit]]

func _ir(v: String) -> void:
	_vista = v
	_foco = CHARS.find(Player.selected_character) if v == "gatos" else 0
	_esperando = ""
	SoundManager.play_hit()

func _jugar() -> void:
	if _jugando:
		return
	_jugando = true
	SoundManager.play_laser()
	get_tree().root.add_child(preload("res://scripts/loading_overlay.gd").new())

func _elegir(id: String) -> void:
	Player.selected_character = id
	_foco = CHARS.find(id)
	SoundManager.play_hit()

func _reiniciar_controles() -> void:
	Controls.reset_to_defaults()

# ── entrada ────────────────────────────────────────────────
func _asignar(tipo: String, valor: int) -> void:
	Controls.bindings[_esperando] = {"type": tipo, "value": valor}
	Controls.save()
	_esperando = ""

func _input(event: InputEvent) -> void:
	if _esperando == "" or not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey:
		if event.keycode == KEY_ESCAPE:
			_esperando = ""
		else:
			_asignar("key", event.keycode)
	elif event is InputEventMouseButton:
		_asignar("mouse_button", event.button_index)
	else:
		return
	get_viewport().set_input_as_handled()

func _gui_input(event: InputEvent) -> void:
	if _jugando or not (event is InputEventMouse):
		return
	var p: Vector2 = (event.position - _origen()) / _escala()
	for i in _zonas.size():
		if _zonas[i][0].has_point(p):
			if event is InputEventMouseMotion and _vista == "inicio":
				_foco = i
			elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				_zonas[i][1].call()
			return

func _unhandled_input(event: InputEvent) -> void:
	if _jugando or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var paso := 0
	if event.keycode in [KEY_UP, KEY_W, KEY_LEFT, KEY_A]: paso = -1
	if event.keycode in [KEY_DOWN, KEY_S, KEY_RIGHT, KEY_D]: paso = 1
	if event.keycode == KEY_ESCAPE:
		if _vista != "inicio": _ir("inicio")
	elif _vista == "inicio":
		_foco = posmod(_foco + paso, 5)
		if event.keycode in [KEY_ENTER, KEY_SPACE]: _botones()[_foco][1].call()
	elif _vista == "gatos":
		if paso != 0: _elegir(CHARS[posmod(_foco + paso, CHARS.size())])
		if event.keycode in [KEY_ENTER, KEY_SPACE]: _ir("inicio")

# ── dibujo ─────────────────────────────────────────────────
func _escala() -> float:
	return minf(size.x / 1024.0, size.y / 768.0)

func _origen() -> Vector2:
	return (size - Vector2(1024, 768) * _escala()) * 0.5

func _forma(puntos: Array, color: Color, borde := 5.0) -> void:
	var p := PackedVector2Array(puntos)
	draw_colored_polygon(p, color)
	p.append(p[0])
	draw_polyline(p, INK, borde, true)

func _bola(c: Vector2, r: float, color: Color) -> void:
	draw_circle(c, r + 5.0, INK)
	draw_circle(c, r, color)

func _texto(s: String, c: Vector2, tam: int, color := Color.WHITE, borde := 12) -> void:
	var f := ThemeDB.fallback_font
	var pos := c - Vector2(f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x * 0.5, -tam * 0.35)
	draw_string_outline(f, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, borde, INK)
	draw_string(f, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)

func _boton(r: Rect2, s: String, accion: Callable, activo: bool, tam := 30) -> void:
	_zonas.append([r, accion])
	var g := r.grow(6.0) if activo else r
	var inclinado := sin(_t * 8.0) * 4.0 if activo else 3.0
	draw_rect(Rect2(g.position + Vector2(6, 8), g.size), INK)
	_forma([g.position + Vector2(0, inclinado), g.position + Vector2(g.size.x, 0), g.end - Vector2(0, inclinado), g.position + Vector2(0, g.size.y)],
		Color(1.0, 0.82, 0.16) if activo else Color(0.86, 0.22, 0.20))
	_texto(s, g.get_center(), tam)

# Gatito cabezón de caricatura, con su accesorio
func _gato(id: String, pies: Vector2, k: float, fase: float) -> void:
	var salto := absf(sin(_t * 3.0 + fase)) * 9.0
	draw_set_transform(_origen() + pies * _escala(), 0.0, Vector2.ONE * _escala() * k)
	draw_circle(Vector2(0, 2), 42.0, Color(0, 0, 0, 0.25))
	var c: Color = FUR[id]
	var o := Vector2(0, -salto)
	for x in [-18.0, 18.0]:
		_bola(Vector2(x, -10) + o, 11.0, c.darkened(0.2))
	_forma([o + Vector2(-28, -62), o + Vector2(28, -62), o + Vector2(36, -12), o + Vector2(-36, -12)], c.darkened(0.08))
	for s in [-1.0, 1.0]:
		_forma([o + Vector2(s * 52, -122), o + Vector2(s * 55, -178), o + Vector2(s * 14, -150)], c)
	_bola(o + Vector2(0, -108), 52.0, c)
	var parpadea := fmod(_t + fase, 3.0) > 2.85
	for s in [-1.0, 1.0]:
		var ojo := o + Vector2(s * 20, -112)
		if parpadea:
			draw_line(ojo - Vector2(10, 0), ojo + Vector2(10, 0), INK, 5.0)
		else:
			_bola(ojo, 11.0, Color.WHITE)
			draw_circle(ojo + Vector2(s * -2, 2), 6.0, INK)
	draw_polyline(PackedVector2Array([o + Vector2(-13, -88), o + Vector2(-6, -82), o + Vector2(0, -89), o + Vector2(6, -82), o + Vector2(13, -88)]), INK, 4.0)
	match id:
		"mago":
			_forma([o + Vector2(-56, -150), o + Vector2(56, -150), o + Vector2(12, -162), o + Vector2(24, -226), o + Vector2(-22, -162)], Color(0.45, 0.22, 0.70))
		"catknight":
			_forma([o + Vector2(-34, -150), o + Vector2(-24, -176), o + Vector2(24, -176), o + Vector2(52, -150)], Color.WHITE)
		"cat":
			_forma([o + Vector2(-34, -66), o + Vector2(34, -66), o + Vector2(52, -40), o + Vector2(14, -50)], Color(0.85, 0.12, 0.20))
	# arma en la pata
	var h := o + Vector2(44, -40)
	var hoja := Color(0.5, 1.0, 1.0) if id == "diamond" else Color(0.88, 0.90, 0.95)
	if id == "cat":   # su guitarra
		draw_line(h + Vector2(-4, -6), h + Vector2(34, -80), INK, 15.0)
		draw_line(h + Vector2(-4, -6), h + Vector2(34, -80), Color(0.55, 0.32, 0.18), 7.0)
		_bola(h + Vector2(-14, 8), 22.0, Color(0.85, 0.12, 0.20))
		_bola(h + Vector2(0, -12), 15.0, Color(0.85, 0.12, 0.20))
		draw_circle(h + Vector2(-9, 2), 7.0, INK)
	if id in ["diamond", "catknight"]:
		_forma([h + Vector2(-6, 0), h + Vector2(34, -82), h + Vector2(46, -92), h + Vector2(44, -76), h + Vector2(8, 6)], hoja, 4.0)
		draw_line(h + Vector2(-10, -12), h + Vector2(20, 2), INK, 9.0)
	_bola(h, 10.0, c)
	draw_set_transform(_origen(), 0.0, Vector2.ONE * _escala())

func _draw() -> void:
	_zonas.clear()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.20, 0.55, 0.92))
	draw_set_transform(_origen(), 0.0, Vector2.ONE * _escala())
	for i in 12:   # rayos de sol girando
		var a := _t * 0.08 + i * TAU / 12.0
		var c := Vector2(512, 420)
		draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a) * 900.0, c + Vector2.from_angle(a + TAU / 24.0) * 900.0]), Color(0.36, 0.70, 1.0))
	# castillo y colinas
	var piedra := Color(0.62, 0.56, 0.72)
	for x in [250.0, 700.0]:
		_forma([Vector2(x, 600), Vector2(x, 330), Vector2(x + 26, 330), Vector2(x + 26, 355), Vector2(x + 50, 355), Vector2(x + 50, 330), Vector2(x + 76, 330), Vector2(x + 76, 600)], piedra)
		_forma([Vector2(x - 8, 330), Vector2(x + 38, 260), Vector2(x + 84, 330)], Color(0.82, 0.24, 0.30))
	_forma([Vector2(326, 600), Vector2(326, 420), Vector2(700, 420), Vector2(700, 600)], piedra.darkened(0.1))
	_forma([Vector2(470, 600), Vector2(470, 500), Vector2(512, 470), Vector2(554, 500), Vector2(554, 600)], Color(0.35, 0.20, 0.14))
	_forma([Vector2(-200, 900), Vector2(-200, 610), Vector2(200, 560), Vector2(520, 610), Vector2(820, 555), Vector2(1224, 620), Vector2(1224, 900)], Color(0.40, 0.76, 0.24), 7.0)
	var id: String = Player.selected_character
	var info: Dictionary = OLD.CHAR_INFO[id]
	match _vista:
		"inicio":
			_texto("FUCK THE DOGS", Vector2(512, 112 + sin(_t * 2.0) * 7.0), 82, Color(1.0, 0.82, 0.16), 28)
			var lista := _botones()
			for i in lista.size():
				_boton(Rect2(90, 222 + i * 90, 300, 66), lista[i][0], lista[i][1], i == _foco)
			_gato(id, Vector2(730, 680), 1.75, 0.0)
			_texto(String(info["name"]), Vector2(730, 720), 34)
		"gatos":
			_texto("ELIGE TU GATITO", Vector2(512, 70), 54, Color(1.0, 0.82, 0.16), 20)
			for i in CHARS.size():
				var r := Rect2(28 + i * 162, 150, 158, 200)
				_zonas.append([r, _elegir.bind(CHARS[i])])
				draw_rect(r.grow(5), INK)
				draw_rect(r, Color(1.0, 0.82, 0.16) if CHARS[i] == id else Color(0.96, 0.92, 0.80))
				_gato(CHARS[i], r.position + Vector2(68, 188), 0.72, i)
			draw_rect(Rect2(107, 398, 810, 206), INK)
			draw_rect(Rect2(112, 403, 800, 196), Color(0.96, 0.92, 0.80))
			_texto(String(info["name"]), Vector2(512, 438), 40, info["accent"])
			draw_multiline_string(ThemeDB.fallback_font, Vector2(140, 490), String(info["desc"]), HORIZONTAL_ALIGNMENT_CENTER, 744, 20, 3, INK)
			for i in info["stats"].size():
				var st: Array = info["stats"][i]
				var x: float = 150.0 + i * 190.0
				_texto(st[0], Vector2(x + 70, 558), 17, Color.WHITE, 6)
				for n in 5:
					_bola(Vector2(x + 22 + n * 24, 584), 6.0, Color(0.9, 0.2, 0.2) if n < int(st[1]) else Color(0.6, 0.6, 0.6))
			_boton(Rect2(362, 660, 300, 66), "¡LISTO!", _ir.bind("inicio"), true)
		"controles":
			_texto("CONTROLES", Vector2(512, 60), 48, Color(1.0, 0.82, 0.16), 18)
			var defs: Array = Controls.get_action_defs()
			for i in defs.size():
				var pos := Vector2(52 + (i / 8) * 480, 112 + (i % 8) * 68)
				var d: String = defs[i]["id"]
				_boton(Rect2(pos, Vector2(440, 52)), "%s:  %s" % [defs[i]["label"], "..." if _esperando == d else Controls.binding_name(d)],
					func(): _esperando = d, _esperando == d, 18)
			_boton(Rect2(190, 680, 300, 56), "RESTAURAR", _reiniciar_controles, false, 24)
			_boton(Rect2(534, 680, 300, 56), "VOLVER", _ir.bind("inicio"), false, 24)
