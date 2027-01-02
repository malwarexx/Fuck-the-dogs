extends CanvasLayer
# Opciones de rendimiento (autoload "Ajustes"). O = abrir, F3 = modo papa, F4 = contador.

const RUTA := "user://ajustes.cfg"
const OPCIONES := [
	["escala", "Resolución 3D", [0.35, 0.5, 0.6, 0.72, 0.85, 1.0], ["35%", "50%", "60%", "72%", "85%", "100%"]],
	["fps", "Límite de FPS", [30, 60, 90, 120, 0], ["30", "60", "90", "120", "Sin límite"]],
	["vsync", "VSync", [false, true], ["No", "Sí"]],
	["completa", "Pantalla completa", [false, true], ["No", "Sí"]],
	["particulas", "Partículas", [0, 1, 2], ["Nada", "Pocas", "Todas"]],
	["sangre", "Sangre", [0, 1, 2], ["Nada", "Poca", "Toda"]],
	["pasto", "Pasto", [0, 1, 2], ["Nada", "Poco", "Todo"]],
	["psicodelia", "Psicodelia", [false, true], ["No", "Sí"]],
	["niebla", "Niebla", [false, true], ["No", "Sí"]],
	["luz_real", "Luz del gato", [false, true], ["Pintada", "Del motor"]],
	["contador", "Mostrar FPS", [false, true], ["No", "Sí"]],
]
const PRESETS := {
	"PAPA": {"pasto": 0, "escala": 0.35, "particulas": 0, "sangre": 0, "niebla": false, "luz_real": false},
	"BAJO": {"pasto": 1, "escala": 0.5, "particulas": 1, "sangre": 1, "niebla": true, "luz_real": false},
	"NORMAL": {"pasto": 2, "escala": 0.72, "particulas": 2, "sangre": 2, "niebla": true, "luz_real": true},
}

var escala := 0.72
var fps := 60
var vsync := false
var completa := true
var particulas := 2
var sangre := 2
var pasto := 2
var niebla := true
var psicodelia := true
var _tinte: ColorRect
var luz_real := true
var contador := false

var _panel: Control
var _borrar: Button
var _botones: Dictionary = {}
var _label: Label
var _reloj := 0.0
var _estaba_pausado := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 95
	var cfg := ConfigFile.new()
	if cfg.load(RUTA) == OK:
		for op in OPCIONES:
			var v = cfg.get_value("video", op[0], get(op[0]))
			if v in op[2]:
				set(op[0], v)
	# baño de color arcoíris sobre el 3D (el HUD queda encima, sin teñir)
	var capa := CanvasLayer.new()
	capa.layer = 0
	add_child(capa)
	_tinte = ColorRect.new()
	_tinte.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tinte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = "shader_type canvas_item;\nrender_mode blend_mul, unshaded;\nvoid fragment() {\n\tfloat onda = TIME * 0.7 + UV.x * 3.0 + UV.y * 2.0 + sin(UV.y * 6.0 + TIME) * 0.6;\n\tCOLOR = vec4(0.90 + 0.22 * cos(onda + vec3(0.0, 2.1, 4.2)), 1.0);\n}"
	_tinte.material = ShaderMaterial.new()
	_tinte.material.shader = sh
	capa.add_child(_tinte)
	_crear_interfaz()
	aplicar()

func _crear_interfaz() -> void:
	_label = Label.new()
	_label.position = Vector2(12, 140)
	_label.add_theme_font_size_override("font_size", 13)
	_label.add_theme_constant_override("outline_size", 5)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(_label)

	_panel = ColorRect.new()
	_panel.color = Color(0, 0, 0, 0.85)
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.visible = false
	add_child(_panel)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(centro)
	var caja := VBoxContainer.new()
	caja.custom_minimum_size.x = 420
	centro.add_child(caja)

	var titulo := Label.new()
	titulo.text = "— OPCIONES —"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caja.add_child(titulo)

	var fila_presets := HBoxContainer.new()
	fila_presets.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_child(fila_presets)
	for nombre in PRESETS:
		_boton(fila_presets, nombre, usar_preset.bind(nombre))

	for op in OPCIONES:
		var fila := HBoxContainer.new()
		caja.add_child(fila)
		var texto := Label.new()
		texto.text = op[1]
		texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fila.add_child(texto)
		_botones[op[0]] = _boton(fila, "", _siguiente.bind(op))
		_botones[op[0]].custom_minimum_size.x = 150

	_borrar = _boton(caja, "BORRAR NIVEL", _borrar_nivel)
	_boton(caja, "CERRAR [ESC]", alternar)

func _boton(padre: Node, texto: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE   # que Espacio no active botones en pleno juego
	b.pressed.connect(accion)
	padre.add_child(b)
	return b

func _borrar_nivel() -> void:
	if _borrar.text == "BORRAR NIVEL":   # pide confirmar con un segundo clic
		_borrar.text = "¿SEGURO? clic otra vez"
		return
	Progression.borrar()
	_borrar.text = "NIVEL BORRADO (vale en la próxima partida)"

func _siguiente(op: Array) -> void:
	set(op[0], op[2][(op[2].find(get(op[0])) + 1) % op[2].size()])
	_guardar()

func usar_preset(nombre: String) -> void:
	for clave in PRESETS[nombre]:
		set(clave, PRESETS[nombre][clave])
	_guardar()

func _guardar() -> void:
	var cfg := ConfigFile.new()
	for op in OPCIONES:
		cfg.set_value("video", op[0], get(op[0]))
	cfg.save(RUTA)
	aplicar()

func aplicar() -> void:
	Engine.max_fps = fps
	_tinte.visible = psicodelia
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	var modo := DisplayServer.window_get_mode()
	var es_completa := modo == DisplayServer.WINDOW_MODE_FULLSCREEN or modo == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if completa != es_completa:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if completa else DisplayServer.WINDOW_MODE_MAXIMIZED)
	get_viewport().scaling_3d_scale = escala
	for op in OPCIONES:
		_botones[op[0]].text = op[3][op[2].find(get(op[0]))]
	_aplicar_escena()

# Lo que vive dentro del nivel (se crea después, por eso se repasa cada medio segundo)
func _aplicar_escena() -> void:
	for mata in get_tree().get_nodes_in_group("pasto"):
		aplicar_pasto(mata.multimesh)
	var escena := get_tree().current_scene
	if escena == null:
		return
	var arena := escena.get_node_or_null("Arena")
	if arena != null:
		if arena.world_env != null:
			arena.world_env.environment.fog_enabled = niebla
		if arena._hero_light != null:
			arena._hero_light.visible = luz_real
			arena._hero_paint.visible = not luz_real

# -1 = todas las matas; las posiciones son al azar, así que "Poco" queda parejo
func aplicar_pasto(mm: MultiMesh) -> void:
	mm.visible_instance_count = [0, mm.instance_count / 3, -1][pasto]

func alternar() -> void:
	_panel.visible = not _panel.visible
	_borrar.text = "BORRAR NIVEL"
	if _panel.visible:
		_estaba_pausado = get_tree().paused
		get_tree().paused = true
	else:
		get_tree().paused = _estaba_pausado

# _input corre antes que el _unhandled_input del juego: así ESC no quita la pausa por detrás
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode == KEY_O or (event.keycode == KEY_ESCAPE and _panel.visible):
		alternar()
	elif event.keycode == KEY_F3:
		usar_preset("NORMAL" if escala <= 0.35 else "PAPA")
	elif event.keycode == KEY_F4:
		contador = not contador
		_guardar()
	elif not _panel.visible:
		return
	get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	_label.visible = contador
	_reloj += delta
	if _reloj < 0.5:
		return
	_reloj = 0.0
	_aplicar_escena()
	if contador:
		_label.text = "FPS %d | dibujos %d" % [Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)]
