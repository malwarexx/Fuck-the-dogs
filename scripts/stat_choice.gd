extends CanvasLayer
# Menú de estadísticas: se abre con T, reparte los puntos guardados y pausa la partida.

signal stat_chosen(kind: String)
signal closed

const OPTIONS := [
	{"id": "dmg", "title": "DAÑO", "color": Color(1.0, 0.42, 0.30), "desc": "+7% de daño en todos tus ataques"},
	{"id": "energy", "title": "ENERGÍA", "color": Color(0.30, 0.82, 1.0), "desc": "+8% carga de especial, -4% recarga del dash"},
	{"id": "res", "title": "RESISTENCIA", "color": Color(0.48, 0.92, 0.48), "desc": "+1 vida máxima, -3% daño recibido"},
]

var _title: Label = null
var _points: Label = null
var _rows: Dictionary = {}   # id -> {valor, boton}

func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS

func _label(padre: Node, tam: int, color: Color, texto := "") -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	padre.add_child(l)
	return l

func _style(borde: Color, fondo: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fondo
	sb.border_color = borde
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(12)
	return sb

func _build() -> void:
	if _title != null:
		return
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.015, 0.03, 0.75)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(1.0, 0.82, 0.35), Color(0.08, 0.06, 0.10, 0.97)))
	center.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)
	_title = _label(col, 24, Color(1.0, 0.86, 0.38))
	_points = _label(col, 16, Color.WHITE)
	for i in OPTIONS.size():
		var opt: Dictionary = OPTIONS[i]
		var caja := PanelContainer.new()
		caja.add_theme_stylebox_override("panel", _style(Color(opt.color, 0.6), Color(0.11, 0.09, 0.14)))
		col.add_child(caja)
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 16)
		caja.add_child(fila)
		var textos := VBoxContainer.new()
		textos.custom_minimum_size = Vector2(350, 0)
		fila.add_child(textos)
		_label(textos, 19, opt.color, opt.title)
		_label(textos, 12, Color(0.85, 0.82, 0.78), opt.desc)
		var valor := _label(fila, 22, Color.WHITE)
		valor.custom_minimum_size = Vector2(46, 0)
		valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var b := Button.new()
		b.text = "+  [%d]" % (i + 1)
		b.custom_minimum_size = Vector2(80, 44)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_choose.bind(opt.id))
		fila.add_child(b)
		_rows[opt.id] = {"valor": valor, "boton": b}
	_label(col, 12, Color(0.72, 0.68, 0.60), "Clic o teclas 1 / 2 / 3  •  T o Esc para cerrar")

func open(char_name: String, level: int, stats: Dictionary, points: int) -> void:
	_build()
	_title.text = "%s  ·  NIVEL %d" % [char_name, level]
	_points.text = "Puntos disponibles: %d" % points
	for id in _rows:
		_rows[id].valor.text = str(int(stats.get(id, 0)))
		_rows[id].boton.disabled = points <= 0
	visible = true

func close() -> void:
	if visible:
		visible = false
		closed.emit()

func _choose(kind: String) -> void:
	if visible and not _rows[kind].boton.disabled:
		stat_chosen.emit(kind)

func _input(event: InputEvent) -> void:
	if not visible or not (event is InputEventKey):
		return
	get_viewport().set_input_as_handled()
	if not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE or Controls.matches_event("stats", event):
		close()
		return
	match event.keycode:
		KEY_1, KEY_KP_1: _choose("dmg")
		KEY_2, KEY_KP_2: _choose("energy")
		KEY_3, KEY_KP_3: _choose("res")
