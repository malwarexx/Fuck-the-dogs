extends Node3D

# ==============================================================================
# MENÚ PRINCIPAL 3D — v2 (Inicio / Personajes / Controles)
# Toda la interfaz se construye por código con controles dibujados a mano.
# ==============================================================================

const W: float = 1024.0
const H: float = 768.0

const CAM_POS_Y: float = 2.35
const CAM_POS_Z: float = 5.2
const CAM_LOOK_Y: float = 0.75
const CAM_HOME_X: float = -1.12
const CAM_CHARS_X: float = 0.0

const GOLD: Color = Color(0.96, 0.78, 0.38)
const GOLD_DIM: Color = Color(0.62, 0.50, 0.28)
const CREAM: Color = Color(0.95, 0.91, 0.84)
const DIM: Color = Color(0.64, 0.60, 0.64)
const CYAN: Color = Color(0.38, 0.84, 1.0)

const CHAR_ORDER: Array[String] = ["cat", "catknight", "pelu", "negro", "mago"]

# Panel derecho de personajes (coordenadas base 1024x768)
const PANEL_RECT: Rect2 = Rect2(716.0, 100.0, 292.0, 606.0)
# Modal de controles
const MODAL_RECT: Rect2 = Rect2(116.0, 126.0, 792.0, 512.0)

const CHAR_INFO: Dictionary = {
	"catknight": {
		"short": "ESTANDARTE",
		"name": "EL ESTANDARTE",
		"role": "Clase · Stand de esgrima",
		"accent": Color(0.45, 0.70, 1.0),
		"desc": "Un michi clarito aparentemente normal. Detrás de él pelea su stand, un maestro de esgrima.",
		"stats": [["VIDA", 4], ["DAÑO", 4], ["VELOCIDAD", 4], ["ALCANCE", 3]],
		"abilities": [
			{"key": "CLICK IZQ", "title": "Esgrima", "desc": "Dos estocadas largas y un barrido."},
			{"key": "CLICK DER / F", "title": "Ráfaga", "desc": "Lluvia de estocadas con barrido final."},
		],
	},
	"mago": {
		"short": "GRIMORIO",
		"name": "GRIMORIO",
		"role": "Clase · Magia rúnica",
		"accent": Color(0.72, 0.48, 1.0),
		"desc": "Michi mago color chocolate. Solo ataca con las runas de su grimorio y combina hasta dos.",
		"stats": [["VIDA", 3], ["DAÑO", 4], ["VELOCIDAD", 3], ["ALCANCE", 5]],
		"abilities": [
			{"key": "CLICK DER", "title": "Dibujar runa", "desc": "Rayo/Z, arco C, cuadrado, M, círculo O y triángulo (mueve la cámara al dibujar)."},
			{"key": "CLICK IZQ", "title": "Lanzar", "desc": "Orbes con varias cargas o un círculo que te sigue."},
		],
	},
	"cat": {
		"short": "ESTRADA",
		"name": "LA ESTRADA",
		"role": "Clase · Guitarra y cañón",
		"accent": Color(0.98, 0.32, 0.36),
		"desc": "Este imbecil de mierdihna dispara con su rasho laser DEAA y puede llevar 4 armas: guitarra, ballesta, báculo y campanas.",
		"stats": [["VIDA", 3], ["DAÑO", 4], ["VELOCIDAD", 3], ["ALCANCE", 5]],
		"abilities": [
			{"key": "CLICK IZQ", "title": "Acorde A min", "desc": "Te lanza un rashito laser y te manda a la re mierda."},
			{"key": "ESPACIO", "title": "Dash", "desc": "Esquiva las mentiras de ella."},
			{"key": "CLICK DER / F", "title": "Láser (carga 45)", "desc": "Al llenar la carga con 45 impactos, desata un PUTISIMO RASHO LASEEERRR devastador."},
		],
	},
	"pelu": {
		"short": "MADEJA",
		"name": "MADEJA",
		"role": "Clase · Bolas de pelo",
		"accent": Color(1.0, 0.54, 0.76),
		"desc": "Esta gata pelotuda se atraganta con sus propias bolas de pelo y te las lanza, cada tercer impacto te muerde tambien la HDP.",
		"stats": [["VIDA", 4], ["DAÑO", 4], ["VELOCIDAD", 2], ["ALCANCE", 4]],
		"abilities": [
			{"key": "CLICK IZQ", "title": "Bola de pelo", "desc": "Disparo lento. Cada 3er disparo es un Mordisco: x3 daño + onda expansiva anal."},
			{"key": "CLICK DER / F", "title": "Siestita (carga 45)", "desc": "Con 45 impactos se re duerme la hdp durante 3 s, cura poco a poco y despierta con un mordisco enorme."},
		],
	},
	"negro": {
		"short": "FILO NEGRO",
		"name": "FILO NEGRO",
		"role": "Clase · Garras y sombras",
		"accent": Color(0.36, 0.94, 0.62),
		"desc": "Gato negro de mrd, se la pasa maullando toda la noche como imbecil, por cierto este gato ataca con sus garras cuerpo a cuerpo.",
		"stats": [["VIDA", 3], ["DAÑO", 5], ["VELOCIDAD", 4], ["ALCANCE", 2]],
		"abilities": [
			{"key": "CLICK IZQ", "title": "Zarpazo", "desc": "Garra veloz de corto alcance que te hace mrd. Cada 3er golpe lanza una media luna el recontra hdp."},
			{"key": "SHIFT", "title": "Bloqueo / Parada", "desc": "Mantén para bloquearla y olvidarla... digo digo, para bloquear. Si paras justo a tiempo (0.18 s), haces un parry."},
			{"key": "CLICK DER / F", "title": "HAKAI (carga 50)", "desc": "Con 50 impactos, desata un ya saben que voy a decir verdad?? RASHO LASERRRR devastador durante 2 segundos."},
		],
	},
	"diamond": {
		"short": "DIAMOND",
		"name": "DIAMOND",
		"role": "Steve",
		"accent": Color(0.38, 0.84, 1.0),
		"desc": "Probablemente el mejor personaje que hice, claramente inspirado en cierto juego de cubitos...",
		"stats": [["VIDA", 5], ["DAÑO", 4], ["VELOCIDAD", 2], ["ALCANCE", 2]],
		"abilities": [
			{"key": "CLICK IZQ", "title": "Espadazo", "desc": "Barrido amplio (3.7), 3 de daño y empuje para los chupachotas."},
			{"key": "SHIFT", "title": "Escudo", "desc": "Bloquea proyectiles PS COJUDO que mas queres que haga un puto escudo de mrd."},
			{"key": "ESPACIO", "title": "Salto", "desc": "Salta."},
		],
	},
}

enum View { HOME, CHARS }

# --- 3D ---
var _cam: Camera3D = null
var _cam_x: float = CAM_HOME_X
var _turntable: Node3D = null
var _char_preview: Node3D = null
var _cat_rig: Dictionary = {}
static var _ember_mesh: BoxMesh = null
var _torch_light: OmniLight3D = null
var _torch_flame: Node3D = null
var _torch_flame_2: Node3D = null
var _rim_light: OmniLight3D = null
var _embers: Array[Dictionary] = []
var _time: float = 0.0
var _fps_timer: float = 0.0

# --- Estado ---
var _view: int = View.HOME
var _selected_char: String = "cat"
var _ui_ready: bool = false
var _playing: bool = false
var _cartel_container: SubViewportContainer = null   # pre-creado en ready
var _home_focus: int = 0
var _sec_show: Dictionary = {}
var _sec_tweens: Dictionary = {}
var _cam_tween: Tween = null
var _preview_tween: Tween = null
var _modal_tween: Tween = null

# --- UI ---
var _ui_root: Control = null
var fps_label: Label = null
var _home_section: Control = null
var _chars_section: Control = null
var _home_bg: _DrawNode = null
var _home_footer: _DrawNode = null
var _home_chip: _HomeChip = null
var _home_buttons: Array = []
var _chars_chrome: _DrawNode = null
var _cards: Array = []
var _back_btn: _PillButton = null
var _cta_btn: _PillButton = null
var _back2_btn: _PillButton = null
# --- Creador de personaje ---
var _creator_btn: _PillButton = null
var _creator_overlay: Control = null
var _creator_chrome: _DrawNode = null
var _creator_open: bool = false
var _creator_rows: Dictionary = {}
var _creator_play_btn: _PillButton = null
var _creator_back_btn: _PillButton = null
var _creator_rand_btn: _PillButton = null

# --- Controles ---
var _controls_modal: _DrawNode = null
var _controls_modal_open: bool = false
var _rebinding_action: String = ""
var _rebind_buttons: Dictionary = {}
var _reset_btn: _PillButton = null
var _close_btn: _PillButton = null

func _ready() -> void:
	preload("res://scripts/mouse_look.gd").apply_cursor()
	# Inicializar el singleton de controles
	if not Controls._instance:
		var c = Controls.new()
		add_child(c)
	_build_3d_backdrop()
	var gato = preload("res://scripts/gato_base.gd")
	if gato.cargar():
		CatCreator.set_class_id(gato.datos["clase"])
		Player.selected_character = gato.datos["clase"]
	_build_ui()
	_build_cartel_viewport()   # pre-crear invisible para evitar lag al aparecer
	_ui_ready = true
	var extras = preload("res://scripts/menu_extras.gd").new()
	extras.menu = self
	add_child(extras)
	# al volver de la partida la música está parada o es otra: poner la del menú
	if not SoundManager.is_music_playing():
		SoundManager.play_menu_music()
	var initial: String = CatCreator.get_class_id()
	if not CHAR_INFO.has(initial):
		initial = Player.selected_character if Player.CHARACTERS.has(Player.selected_character) else "cat"
	if not CHAR_INFO.has(initial):
		initial = "cat"
	_selected_char = initial
	Player.selected_character = initial
	CatCreator.set_class_id(initial)
	_refresh_char_ui()
	_rebuild_char_preview(false)
	_refresh_creator_ui()
	_set_view(View.HOME, false)
	var vig = get_node_or_null("PS2PostProcess/VignetteRect") as TextureRect
	if vig:
		vig.texture = PS2Materials.get_texture("ps2_vignette")
	# Fade de entrada — negro a transparente
	var fade_in = ColorRect.new()
	fade_in.color = Color(0, 0, 0, 1)
	fade_in.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_in.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_in.z_index = 100
	add_child(fade_in)
	var tw = create_tween()
	tw.tween_property(fade_in, "color:a", 0.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(fade_in.queue_free)
	# Cartel animado: aparece 2s después de que termina el fade (0.5s fade + 2s espera)
	tw.tween_interval(2.0)
	tw.tween_callback(_spawn_now_playing_cartel)

# ==============================================================================
# NAVEGACIÓN ENTRE SECCIONES
# ==============================================================================

func _set_view(v: int, animate: bool) -> void:
	if v != View.CHARS and _creator_open:
		_creator_open = false
		if is_instance_valid(_creator_overlay):
			_creator_overlay.visible = false
	_view = v
	var show_chars: bool = (v == View.CHARS)
	_sec_show[_home_section] = not show_chars
	_sec_show[_chars_section] = show_chars
	var target_x: float = CAM_CHARS_X if show_chars else CAM_HOME_X
	if not animate:
		_home_section.visible = not show_chars
		_home_section.modulate.a = 1.0
		_home_section.position.x = 0.0
		_chars_section.visible = show_chars
		_chars_section.modulate.a = 1.0
		_chars_section.position.x = 0.0
		_apply_cam_x(target_x)
		return
	_animate_section(_home_section, not show_chars, -36.0)
	_animate_section(_chars_section, show_chars, 36.0)
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	_cam_tween = create_tween()
	_cam_tween.tween_method(_apply_cam_x, _cam_x, target_x, 0.60).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _animate_section(sec: Control, show_it: bool, hidden_off: float) -> void:
	if not is_instance_valid(sec):
		return
	var old: Tween = _sec_tweens.get(sec)
	if old != null and old.is_valid():
		old.kill()
	if show_it:
		if not sec.visible:
			sec.visible = true
			sec.modulate.a = 0.0
			sec.position.x = hidden_off
		var tw := create_tween().set_parallel(true)
		tw.tween_property(sec, "modulate:a", 1.0, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(sec, "position:x", 0.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_sec_tweens[sec] = tw
	else:
		if not sec.visible:
			return
		var tw := create_tween().set_parallel(true)
		tw.tween_property(sec, "modulate:a", 0.0, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.tween_property(sec, "position:x", hidden_off, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.chain().tween_callback(func():
			if not _sec_show.get(sec, false):
				sec.visible = false
				sec.position.x = 0.0
		)
		_sec_tweens[sec] = tw

func _apply_cam_x(x: float) -> void:
	_cam_x = x
	if is_instance_valid(_cam):
		_cam.position = Vector3(x, CAM_POS_Y, CAM_POS_Z)
		_cam.look_at(Vector3(x, CAM_LOOK_Y, 0.0), Vector3.UP)

# --- Llamadas del harness / botones ---

func _open_characters() -> void:
	add_child(preload("res://scripts/creador_rpg.gd").new())
	return
	if _controls_modal_open or _view == View.CHARS or _playing or _creator_open:
		return
	SoundManager.play_hit()
	_refresh_creator_ui()
	_set_view(View.CHARS, true)

func _open_home() -> void:
	if _view == View.HOME:
		return
	SoundManager.play_hit()
	_home_focus = 1
	_refresh_home_focus()
	_set_view(View.HOME, true)

func _open_controls() -> void:
	if _controls_modal_open or _playing or not is_instance_valid(_controls_modal):
		return
	_controls_modal_open = true
	_rebinding_action = ""
	_refresh_bind_labels()
	SoundManager.play_hit()
	if _modal_tween != null and _modal_tween.is_valid():
		_modal_tween.kill()
	_controls_modal.visible = true
	_controls_modal.modulate.a = 0.0
	_modal_tween = create_tween()
	_modal_tween.tween_property(_controls_modal, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _close_controls() -> void:
	if not _controls_modal_open:
		return
	_controls_modal_open = false
	_rebinding_action = ""
	_refresh_bind_labels()
	SoundManager.play_hit()
	if _modal_tween != null and _modal_tween.is_valid():
		_modal_tween.kill()
	_modal_tween = create_tween()
	_modal_tween.tween_property(_controls_modal, "modulate:a", 0.0, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_modal_tween.tween_callback(func():
		if not _controls_modal_open:
			_controls_modal.visible = false
	)

func _on_card_pressed(char_id: String) -> void:
	_select_character(char_id)

func _on_card_hover(_char_id: String) -> void:
	_on_button_hover()

func _cycle_char(step: int) -> void:
	var idx: int = CHAR_ORDER.find(_selected_char)
	if idx < 0:
		idx = 0
	var nxt: String = CHAR_ORDER[posmod(idx + step, CHAR_ORDER.size())]
	_select_character(nxt)

func _select_character(char_id: String) -> void:
	if not Player.CHARACTERS.has(char_id):
		return
	var changed: bool = char_id != _selected_char
	if changed and _ui_ready:
		SoundManager.play_hit()
	_selected_char = char_id
	Player.selected_character = char_id
	CatCreator.set_class_id(char_id)
	if _ui_ready:
		_refresh_char_ui()
		_refresh_creator_ui()
	_rebuild_char_preview(changed)

func _refresh_char_ui() -> void:
	var info: Dictionary = CHAR_INFO[_selected_char]
	var accent: Color = info["accent"]
	for card in _cards:
		card.set_selected(card.char_id == _selected_char)
	if is_instance_valid(_cta_btn):
		_cta_btn.text = "JUGAR CON " + String(info["short"])
		_cta_btn.accent = accent
		_cta_btn.queue_redraw()
	if is_instance_valid(_home_chip):
		_home_chip.set_char(String(info["short"]), String(info["role"]), accent)
	if is_instance_valid(_rim_light):
		_rim_light.light_color = accent.lerp(Color(1.0, 0.28, 0.32), 0.2)
	if is_instance_valid(_chars_chrome):
		_chars_chrome.queue_redraw()

func _rebuild_char_preview(pop: bool) -> void:
	if not is_instance_valid(_turntable):
		return
	if is_instance_valid(_char_preview):
		_char_preview.queue_free()
	_char_preview = Node3D.new()
	_char_preview.name = "CharPreview"
	_turntable.add_child(_char_preview)
	var cc_cfg: Dictionary = CatCreator.get_cfg()
	var cc_race: String = str(cc_cfg.get("race", "cat"))
	if not CatCreator.RAZAS.has(cc_race):
		cc_race = "cat"
	var gato = preload("res://scripts/gato_base.gd")
	var hay_gato: bool = gato.cargar()
	_cat_rig = gato.construir(_selected_char)
	_cat_rig["root"].visible = hay_gato   # sin personaje creado no sale nadie
	for garra in _cat_rig["root"].find_children("Claws*", "MeshInstance3D", true, false):
		garra.visible = false
	if _cat_rig.has("book"):
		_cat_rig["book"].visible = false
	_char_preview.add_child(_cat_rig["root"])
	if _cat_rig.has("tail") and is_instance_valid(_cat_rig["tail"]):
		_cat_rig["tail"].rotation.x = 0.0
	_cat_rig["body"].position.y = 0.68
	if pop:
		if _preview_tween != null and _preview_tween.is_valid():
			_preview_tween.kill()
		_char_preview.scale = Vector3(0.55, 0.55, 0.55)
		_preview_tween = create_tween()
		_preview_tween.tween_property(_char_preview, "scale", Vector3.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ==============================================================================
# ENTRADA
# ==============================================================================

func _input(event: InputEvent) -> void:
	if _rebinding_action != "":
		var consumed := false
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_ESCAPE:
				_rebinding_action = ""
				_refresh_bind_labels()
			else:
				_finish_rebind(_rebinding_action, "key", event.keycode)
			consumed = true
		elif event is InputEventMouseButton and event.pressed:
			if event.button_index != MOUSE_BUTTON_WHEEL_UP and event.button_index != MOUSE_BUTTON_WHEEL_DOWN:
				_finish_rebind(_rebinding_action, "mouse_button", event.button_index)
				consumed = true
		if consumed:
			get_viewport().set_input_as_handled()
		return
	if _controls_modal_open and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_close_controls()
			get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if _playing or _controls_modal_open:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var kc: int = event.keycode
	if _creator_open and _view == View.CHARS:
		if kc == KEY_ESCAPE or kc == KEY_BACKSPACE:
			get_viewport().set_input_as_handled()
			_close_creator()
		elif kc == KEY_LEFT or kc == KEY_A:
			get_viewport().set_input_as_handled()
			_creator_step("race", -1)
		elif kc == KEY_RIGHT or kc == KEY_D:
			get_viewport().set_input_as_handled()
			_creator_step("race", 1)
		elif kc == KEY_UP or kc == KEY_W:
			get_viewport().set_input_as_handled()
			_creator_step("class", -1)
		elif kc == KEY_DOWN or kc == KEY_S:
			get_viewport().set_input_as_handled()
			_creator_step("class", 1)
		elif kc == KEY_ENTER or kc == KEY_KP_ENTER or kc == KEY_SPACE:
			get_viewport().set_input_as_handled()
			_on_play_pressed()
		return
	if _view == View.HOME:
		if kc == KEY_UP or kc == KEY_W:
			_home_focus = posmod(_home_focus - 1, _home_buttons.size())
			_refresh_home_focus()
			_on_button_hover()
			get_viewport().set_input_as_handled()
		elif kc == KEY_DOWN or kc == KEY_S:
			_home_focus = posmod(_home_focus + 1, _home_buttons.size())
			_refresh_home_focus()
			_on_button_hover()
			get_viewport().set_input_as_handled()
		elif kc == KEY_ENTER or kc == KEY_KP_ENTER or kc == KEY_SPACE:
			get_viewport().set_input_as_handled()
			_activate_home(_home_focus)
		elif kc == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_quit_pressed()
	elif _view == View.CHARS:
		if kc == KEY_LEFT or kc == KEY_A or kc == KEY_UP or kc == KEY_W:
			_cycle_char(-1)
			get_viewport().set_input_as_handled()
		elif kc == KEY_RIGHT or kc == KEY_D or kc == KEY_DOWN or kc == KEY_S:
			_cycle_char(1)
			get_viewport().set_input_as_handled()
		elif kc == KEY_ENTER or kc == KEY_KP_ENTER or kc == KEY_SPACE:
			get_viewport().set_input_as_handled()
			_on_play_pressed()
		elif kc == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_open_home()

# --- Botones del inicio ---

func _activate_home(i: int) -> void:
	if _playing or _controls_modal_open:
		return
	match i:
		0: _on_play_pressed()
		1: add_child(preload("res://scripts/creador_rpg.gd").new())
		2: _open_controls()
		3: Ajustes.alternar()
		4: _on_quit_pressed()

func _on_home_hover(i: int) -> void:
	_on_button_hover()
	if _home_focus != i:
		_home_focus = i
		_refresh_home_focus()

func _refresh_home_focus() -> void:
	for k in _home_buttons.size():
		var b = _home_buttons[k]
		if is_instance_valid(b):
			b.set_focus_state(k == _home_focus)

# --- Rebind de controles ---

func _start_rebind(action_id: String) -> void:
	_rebinding_action = action_id
	_refresh_bind_labels()

func _finish_rebind(action_id: String, type: String, value: int) -> void:
	Controls.bindings[action_id] = {"type": type, "value": value}
	Controls.save()
	_rebinding_action = ""
	_refresh_bind_labels()
	SoundManager.play_hit()

func _reset_bindings() -> void:
	Controls.reset_to_defaults()
	_rebinding_action = ""
	_refresh_bind_labels()
	SoundManager.play_hit()

func _refresh_bind_labels() -> void:
	for id in _rebind_buttons:
		var b = _rebind_buttons[id]
		if not is_instance_valid(b):
			continue
		if id == _rebinding_action:
			b.set_state("PRESIONA TU GUEBI GUABO...", true)
		else:
			b.set_state(Controls.binding_name(id), false)

# --- Jugar / salir ---

func _on_button_hover() -> void:
	SoundManager.play_hit()

func _on_play_pressed() -> void:
	if _playing or _controls_modal_open:
		return
	var gato = preload("res://scripts/gato_base.gd")
	if not gato.cargar():   # primero hay que crear un personaje
		add_child(preload("res://scripts/creador_rpg.gd").new())
		return
	Player.selected_character = gato.datos["clase"]
	CatCreator.set_class_id(gato.datos["clase"])
	_playing = true
	SoundManager.play_laser()
	var overlay = preload("res://scripts/loading_overlay.gd").new()
	get_tree().root.add_child(overlay)

func _on_quit_pressed() -> void:
	get_tree().quit()

func _build_cartel_viewport() -> void:
	var scene_path := "res://assets/animated cartels/Cartel-Catrock-animated.gltf"
	if not ResourceLoader.exists(scene_path): return
	var packed := load(scene_path) as PackedScene
	if packed == null: return

	var vp := SubViewport.new()
	vp.size = Vector2i(380, 190)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED   # se activa al mostrarse

	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 1.2
	var world := World3D.new()
	world.environment = env
	vp.world_3d = world

	var cam := Camera3D.new()
	cam.look_at_from_position(Vector3(0, 0.4, 2.5), Vector3(0, 0.4, 0), Vector3.UP)
	cam.fov = 40.0
	vp.add_child(cam)

	var cartel := packed.instantiate() as Node3D
	cartel.rotation_degrees.y = 180.0
	vp.add_child(cartel)

	var anim_player := cartel.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim_player and anim_player.get_animation_list().size() > 0:
		anim_player.play(anim_player.get_animation_list()[0])

	_cartel_container = SubViewportContainer.new()
	_cartel_container.position  = Vector2(684, 8)   # empieza fuera de pantalla
	_cartel_container.size      = Vector2(380, 190)
	_cartel_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cartel_container.z_index   = 50
	_cartel_container.modulate.a = 0.0              # invisible
	_cartel_container.add_child(vp)
	add_child(_cartel_container)

func _spawn_now_playing_cartel() -> void:
	if not is_instance_valid(_cartel_container): return
	# Solo fade-in y slide — todo ya está pre-cargado, sin lag
	_cartel_container.position.x = 644 + 40.0
	var cartel_vp := _cartel_container.get_child(0) as SubViewport
	cartel_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_cartel_container, "modulate:a", 1.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_cartel_container, "position:x", 644.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.set_parallel(false)
	tw.tween_interval(6.0)
	tw.tween_property(_cartel_container, "modulate:a", 0.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): cartel_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED)

class _IrisClose extends ColorRect:
	func _ready() -> void:
		color = Color.WHITE
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat = ShaderMaterial.new()
		mat.shader = load("res://shaders/iris_wipe.gdshader")
		material = mat
		mat.set_shader_parameter("radius", 0.80)
	func close_then(cb: Callable) -> void:
		var mat = material as ShaderMaterial
		var tw = create_tween()
		tw.tween_method(func(r: float): mat.set_shader_parameter("radius", r),
			0.80, 0.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_callback(cb)

# ==============================================================================
# ESCENA 3D (fondo + pedestal + vista previa)
# ==============================================================================

func _build_3d_backdrop() -> void:
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.03, 0.025, 0.055)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.38, 0.52)
	env.ambient_light_energy = 1.25
	env.fog_enabled = true
	env.fog_light_color = Color(0.08, 0.055, 0.11)
	env.fog_density = 0.038
	var we = WorldEnvironment.new(); we.environment = env; add_child(we)
	var moon = DirectionalLight3D.new()
	moon.light_color = Color(0.80, 0.85, 1.0); moon.light_energy = 1.45
	moon.rotation_degrees = Vector3(-40, -35, 0); moon.shadow_enabled = false; add_child(moon)
	_cam = Camera3D.new(); _cam.fov = 40.0; add_child(_cam)
	_apply_cam_x(CAM_HOME_X)
	var ground = MeshInstance3D.new()
	var gm = PlaneMesh.new(); gm.size = Vector2(40, 40); ground.mesh = gm
	ground.material_override = PS2Materials.get_mat("cobble"); add_child(ground)
	var pillar_mat = PS2Materials.get_mat("stone_pillar")
	var gold_mat   = PS2Materials.get_mat("limbo_gold")
	MeshFactory3D.add_cyl(self, 1.70, 1.85, 0.24, Vector3(0, 0.12, 0), pillar_mat, 10)
	MeshFactory3D.add_cyl(self, 1.32, 1.46, 0.44, Vector3(0, 0.42, 0), pillar_mat, 10)
	MeshFactory3D.add_cyl(self, 1.38, 1.38, 0.08, Vector3(0, 0.65, 0), gold_mat,   10)
	var rune = MeshInstance3D.new()
	var rm = PlaneMesh.new(); rm.size = Vector2(5.6, 5.6); rune.mesh = rm
	rune.material_override = PS2Materials.get_mat("courtyard_rune")
	rune.position = Vector3(0, 0.018, 0); add_child(rune)
	MeshFactory3D.add_box(self, Vector3(1.15, 7.2, 1.15), Vector3(-4.2, 3.6, -4.5), pillar_mat)
	MeshFactory3D.add_box(self, Vector3(1.15, 7.2, 1.15), Vector3( 4.2, 3.6, -4.5), pillar_mat)
	MeshFactory3D.add_box(self, Vector3(1.45, 0.35, 1.45), Vector3(-4.2, 6.2, -4.5), gold_mat)
	MeshFactory3D.add_box(self, Vector3(1.45, 0.35, 1.45), Vector3( 4.2, 6.2, -4.5), gold_mat)
	MeshFactory3D.add_box(self, Vector3(9.8, 0.95, 1.15), Vector3(0.0, 6.8, -4.5), pillar_mat)
	_turntable = Node3D.new(); _turntable.position = Vector3(0.0, 0.68, 0.0); add_child(_turntable)
	var iron_mat = PS2Materials.get_mat("iron")
	MeshFactory3D.add_cyl(self, 0.35, 0.24, 0.95, Vector3(-2.5, 0.48, -1.2), iron_mat, 6)
	_torch_flame = Node3D.new(); _torch_flame.position = Vector3(-2.5, 1.0, -1.2); add_child(_torch_flame)
	MeshFactory3D.add_cyl(_torch_flame, 0.04, 0.3, 0.75, Vector3(0,0.3,0), PS2Materials.get_mat("flame"), 5)
	MeshFactory3D.add_cyl(_torch_flame, 0.02, 0.16, 0.45, Vector3(0,0.2,0), PS2Materials.get_mat("flame_core"), 5)
	MeshFactory3D.add_cyl(self, 0.35, 0.24, 0.95, Vector3(2.5, 0.48, -1.2), iron_mat, 6)
	_torch_flame_2 = Node3D.new(); _torch_flame_2.position = Vector3(2.5, 1.0, -1.2); add_child(_torch_flame_2)
	MeshFactory3D.add_cyl(_torch_flame_2, 0.04, 0.3, 0.75, Vector3(0,0.3,0), PS2Materials.get_mat("flame"), 5)
	MeshFactory3D.add_cyl(_torch_flame_2, 0.02, 0.16, 0.45, Vector3(0,0.2,0), PS2Materials.get_mat("flame_core"), 5)
	_torch_light = OmniLight3D.new()
	_torch_light.position = Vector3(-2.2, 1.9, -0.8); _torch_light.light_color = Color(1.0, 0.52, 0.18)
	_torch_light.light_energy = 4.2; _torch_light.omni_range = 11.0; _torch_light.shadow_enabled = false
	add_child(_torch_light)
	_rim_light = OmniLight3D.new()
	_rim_light.position = Vector3(2.8, 2.2, -0.6); _rim_light.light_color = Color(0.95, 0.18, 0.28)
	_rim_light.light_energy = 2.6; _rim_light.omni_range = 10.0; _rim_light.shadow_enabled = false; add_child(_rim_light)
	var ember_mat = PS2Materials.make_unshaded(Color(1.0, 0.65, 0.22, 0.9))
	if _ember_mesh == null: _ember_mesh = BoxMesh.new(); _ember_mesh.size = Vector3(0.06, 0.06, 0.06)
	for _i in range(18):
		var e = MeshInstance3D.new(); e.mesh = _ember_mesh; e.material_override = ember_mat
		e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		e.position = Vector3(randf_range(-4.5, 4.5), randf_range(0.2, 4.5), randf_range(-3.5, 2.0))
		add_child(e)
		_embers.append({"node": e, "spd": randf_range(0.4, 1.1), "ph": randf() * TAU})

func _process(delta: float) -> void:
	_time += delta
	if is_instance_valid(_turntable):
		pass   # ya no gira solo: se gira con el mouse (menu_extras.gd)
	if is_instance_valid(_char_preview):
		_char_preview.position.y = sin(_time * 1.8) * 0.022
	if _cat_rig.has("cape") and is_instance_valid(_cat_rig["cape"]):
		_cat_rig["cape"].rotation.x = 0.28 + sin(_time * 3.4) * 0.08
	if _cat_rig.has("cape_s2") and is_instance_valid(_cat_rig["cape_s2"]):
		_cat_rig["cape_s2"].rotation.x = 0.22 + sin(_time * 4.2 - 0.8) * 0.10
	if _cat_rig.has("tail") and is_instance_valid(_cat_rig["tail"]):
		_cat_rig["tail"].rotation.y = sin(_time * 2.8) * 0.32
	if is_instance_valid(_torch_light):
		_torch_light.light_energy = 4.1 + sin(_time * 10.0) * 0.55 + sin(_time * 17.5) * 0.25
	if is_instance_valid(_rim_light):
		_rim_light.light_energy = 2.55 + sin(_time * 2.1) * 0.35
	if is_instance_valid(_torch_flame):
		var sy = 0.9 + sin(_time * 13.0) * 0.16
		_torch_flame.scale = Vector3(1.0 / sqrt(sy), sy, 1.0 / sqrt(sy))
	if is_instance_valid(_torch_flame_2):
		var sy2 = 0.9 + cos(_time * 12.2) * 0.16
		_torch_flame_2.scale = Vector3(1.0 / sqrt(sy2), sy2, 1.0 / sqrt(sy2))
	for em in _embers:
		var n: Node3D = em["node"]
		n.position.y += em["spd"] * delta
		n.position.x += sin(_time * 1.8 + em["ph"]) * delta * 0.25
		if n.position.y > 4.6: n.position.y = 0.2
	_fps_timer += delta
	if _fps_timer >= 0.2 and is_instance_valid(fps_label):
		_fps_timer = 0.0
		var fps = Engine.get_frames_per_second()
		fps_label.text = "FPS: %d" % fps
		fps_label.modulate = Color(0.25,1.0,0.4) if fps >= 55 else (Color(1.0,0.85,0.2) if fps >= 30 else Color(1.0,0.3,0.3))

# ==============================================================================
# INTERFAZ (construida por código)
# ==============================================================================

func _build_ui() -> void:
	var ui: CanvasLayer = get_node("UI")
	_ui_root = Control.new()
	_ui_root.name = "UIRoot"
	_ui_root.position = Vector2.ZERO
	_ui_root.size = Vector2(W, H)
	_ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_ui_root)

	fps_label = Label.new()
	fps_label.name = "FPSLabel"
	fps_label.position = Vector2(W - 150.0, 10.0)
	fps_label.size = Vector2(134.0, 24.0)
	fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fps_label.add_theme_font_size_override("font_size", 13)
	fps_label.add_theme_color_override("font_color", Color(0.86, 0.92, 0.90))
	fps_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	fps_label.add_theme_constant_override("outline_size", 4)
	fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(fps_label)

	_build_home_section()
	_build_chars_section()
	_build_controls_modal()

func _make_label(text: String, pos: Vector2, size: Vector2, fs: int, col: Color, outline: Color = Color(0.04, 0.03, 0.06, 0.92), outline_sz: int = 6) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = size
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	if outline_sz > 0:
		l.add_theme_color_override("font_outline_color", outline)
		l.add_theme_constant_override("outline_size", outline_sz)
	return l

func _build_home_section() -> void:
	var sec := Control.new()
	sec.name = "HomeSection"
	sec.size = Vector2(W, H)
	sec.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(sec)
	_home_section = sec

	_home_bg = _DrawNode.new()
	_home_bg.position = Vector2.ZERO
	_home_bg.size = Vector2(W, H)
	_home_bg.on_draw = _draw_home_bg
	sec.add_child(_home_bg)

	# Título (apilado, con decoración vectorial detrás)
	var deco := _DrawNode.new()
	deco.position = Vector2.ZERO
	deco.size = Vector2(W, 340.0)
	deco.on_draw = _draw_home_deco
	sec.add_child(deco)

	# Logo SVG — instanciado desde escena para editarlo en el editor
	var logo_scene := load("res://scenes/menu_logo.tscn") as PackedScene
	if logo_scene != null:
		sec.add_child(logo_scene.instantiate())
	else:
		var l1 := _make_label("FUCK THE", Vector2(52, 92), Vector2(460, 60), 46, Color(0.97, 0.86, 0.58), Color(0.05, 0.03, 0.06, 0.95), 8)
		sec.add_child(l1)
		var l2 := _make_label("DOGS", Vector2(42, 128), Vector2(520, 160), 126, Color(0.93, 0.20, 0.28), Color(0.06, 0.02, 0.05, 0.97), 12)
		sec.add_child(l2)







	var sub := _make_label("", Vector2(56, 300), Vector2(440, 24), 14, Color(0.82, 0.76, 0.70), Color(0.04, 0.03, 0.06, 0.9), 4)
	sec.add_child(sub)

	# Botones del menú
	var defs := [
		["JUGAR", "ENTER", "play", true],
		["CREAR PERSONAJE", "", "chars", false],
		["CONTROLES", "TECLAS", "controls", false],
		["OPCIONES", "O", "controls", false],
		["SALIR", "ESC", "quit", false],
	]
	var by: float = 340.0
	for i in defs.size():
		var d: Array = defs[i]
		var b := _HomeButton.new()
		b.text = d[0]
		b.hint = d[1]
		b.icon = d[2]
		b.primary = d[3]
		b.position = Vector2(56.0, by)
		b.size = Vector2(430.0, 52.0 if d[3] else 42.0)
		b.pressed.connect(_activate_home.bind(i))
		b.mouse_entered.connect(_on_home_hover.bind(i))
		sec.add_child(b)
		_home_buttons.append(b)
		by += b.size.y + 6.0

	# Chip de personaje activo
	_home_chip = _HomeChip.new()
	_home_chip.position = Vector2(56, 592)
	_home_chip.size = Vector2(430, 64)
	_home_chip.pressed.connect(_open_characters)
	_home_chip.mouse_entered.connect(_on_button_hover)
	sec.add_child(_home_chip)
	_home_chip.visible = false   # sin fichas ni descripciones

	_home_footer = _DrawNode.new()
	_home_footer.position = Vector2.ZERO
	_home_footer.size = Vector2(W, H)
	_home_footer.on_draw = _draw_home_footer
	sec.add_child(_home_footer)

	_refresh_home_focus()

func _build_chars_section() -> void:
	var sec := Control.new()
	sec.name = "CharsSection"
	sec.size = Vector2(W, H)
	sec.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sec.visible = false
	_ui_root.add_child(sec)
	_chars_section = sec

	_chars_chrome = _DrawNode.new()
	_chars_chrome.position = Vector2.ZERO
	_chars_chrome.size = Vector2(W, H)
	_chars_chrome.on_draw = _draw_chars_chrome
	sec.add_child(_chars_chrome)

	_back_btn = _PillButton.new()
	_back_btn.text = "VOLVER"
	_back_btn.accent = GOLD
	_back_btn.font_size = 13
	_back_btn.position = Vector2(24, 22)
	_back_btn.size = Vector2(130, 38)
	_back_btn.pressed.connect(_open_home)
	_back_btn.mouse_entered.connect(_on_button_hover)
	sec.add_child(_back_btn)

	# Cartas de personaje (columna izquierda)
	var cy: float = 104.0
	for i in CHAR_ORDER.size():
		var id: String = CHAR_ORDER[i]
		var info: Dictionary = CHAR_INFO[id]
		var card := _CharCard.new()
		card.idx = i
		card.char_id = id
		card.char_name = String(info["short"])
		card.role = String(info["role"])
		card.accent = info["accent"]
		card.stats = info["stats"]
		card.position = Vector2(24.0, cy)
		card.size = Vector2(286.0, 112.0)
		card.scale = Vector2(0.87, 0.87)   # caben seis
		card.pressed.connect(_on_card_pressed.bind(id))
		card.mouse_entered.connect(_on_card_hover.bind(id))
		sec.add_child(card)
		_cards.append(card)
		cy += 99.0

	# CTA principal + creador + volver (dentro del panel derecho)
	_creator_btn = _PillButton.new()
	_creator_btn.text = "CREAR PERSONAJE"
	_creator_btn.accent = CYAN
	_creator_btn.font_size = 13
	_creator_btn.position = PANEL_RECT.position + Vector2(16.0, 486.0)
	_creator_btn.size = Vector2(260.0, 38.0)
	_creator_btn.pressed.connect(_open_creator)
	_creator_btn.mouse_entered.connect(_on_button_hover)
	sec.add_child(_creator_btn)

	_cta_btn = _PillButton.new()
	_cta_btn.primary = true
	_cta_btn.font_size = 17
	_cta_btn.accent = CHAR_INFO["cat"]["accent"]
	_cta_btn.position = PANEL_RECT.position + Vector2(16.0, 528.0)
	_cta_btn.size = Vector2(260.0, 46.0)
	_cta_btn.pressed.connect(_on_play_pressed)
	_cta_btn.mouse_entered.connect(_on_button_hover)
	sec.add_child(_cta_btn)

	_back2_btn = _PillButton.new()
	_back2_btn.text = "VOLVER AL MENÚ"
	_back2_btn.accent = GOLD
	_back2_btn.font_size = 12
	_back2_btn.position = PANEL_RECT.position + Vector2(16.0, 578.0)
	_back2_btn.size = Vector2(260.0, 30.0)
	_back2_btn.pressed.connect(_open_home)
	_back2_btn.mouse_entered.connect(_on_button_hover)
	sec.add_child(_back2_btn)

	_build_creator_overlay()

# ==============================================================================
# CREADOR DE PERSONAJE (raza + ojos + pelo + orejas + ropa + clase)
# ==============================================================================

func _build_creator_overlay() -> void:
	_creator_overlay = Control.new()
	_creator_overlay.name = "CreatorOverlay"
	_creator_overlay.size = Vector2(W, H)
	_creator_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_creator_overlay.visible = false
	_chars_section.add_child(_creator_overlay)

	_creator_chrome = _DrawNode.new()
	_creator_chrome.position = Vector2.ZERO
	_creator_chrome.size = Vector2(W, H)
	_creator_chrome.on_draw = _draw_creator_chrome
	_creator_overlay.add_child(_creator_chrome)

	var row_defs: Array = [
		["race", "RAZA"], ["class", "CLASE"], ["eyes", "OJOS"],
		["fur", "PELO"], ["ears", "OREJAS"], ["outfit", "ROPA"],
	]
	var ry: float = 132.0
	for rd in row_defs:
		var key: String = rd[0]
		var prev := _PillButton.new()
		prev.text = "<"
		prev.accent = GOLD
		prev.font_size = 14
		prev.position = Vector2(34.0, ry)
		prev.size = Vector2(34.0, 38.0)
		prev.pressed.connect(_creator_step.bind(key, -1))
		prev.mouse_entered.connect(_on_button_hover)
		_creator_overlay.add_child(prev)

		var main := _PillButton.new()
		main.text = String(rd[1])
		main.accent = CREAM
		main.font_size = 12
		main.position = Vector2(72.0, ry)
		main.size = Vector2(236.0, 38.0)
		main.pressed.connect(_creator_step.bind(key, 1))
		main.mouse_entered.connect(_on_button_hover)
		_creator_overlay.add_child(main)

		var next := _PillButton.new()
		next.text = ">"
		next.accent = GOLD
		next.font_size = 14
		next.position = Vector2(312.0, ry)
		next.size = Vector2(30.0, 38.0)
		next.pressed.connect(_creator_step.bind(key, 1))
		next.mouse_entered.connect(_on_button_hover)
		_creator_overlay.add_child(next)

		_creator_rows[key] = {"main": main, "prev": prev, "next": next}
		ry += 52.0

	_creator_rand_btn = _PillButton.new()
	_creator_rand_btn.text = "ALEATORIO"
	_creator_rand_btn.accent = CYAN
	_creator_rand_btn.font_size = 12
	_creator_rand_btn.position = Vector2(38.0, 470.0)
	_creator_rand_btn.size = Vector2(126.0, 38.0)
	_creator_rand_btn.pressed.connect(_creator_randomize)
	_creator_rand_btn.mouse_entered.connect(_on_button_hover)
	_creator_overlay.add_child(_creator_rand_btn)

	_creator_play_btn = _PillButton.new()
	_creator_play_btn.text = "JUGAR"
	_creator_play_btn.primary = true
	_creator_play_btn.accent = GOLD
	_creator_play_btn.font_size = 15
	_creator_play_btn.position = Vector2(176.0, 470.0)
	_creator_play_btn.size = Vector2(150.0, 38.0)
	_creator_play_btn.pressed.connect(_on_play_pressed)
	_creator_play_btn.mouse_entered.connect(_on_button_hover)
	_creator_overlay.add_child(_creator_play_btn)

	_creator_back_btn = _PillButton.new()
	_creator_back_btn.text = "VOLVER A CLASES"
	_creator_back_btn.accent = GOLD
	_creator_back_btn.font_size = 12
	_creator_back_btn.position = Vector2(38.0, 520.0)
	_creator_back_btn.size = Vector2(288.0, 34.0)
	_creator_back_btn.pressed.connect(_close_creator)
	_creator_back_btn.mouse_entered.connect(_on_button_hover)
	_creator_overlay.add_child(_creator_back_btn)

func _open_creator() -> void:
	if _controls_modal_open or _playing or _view != View.CHARS or _creator_open:
		return
	_creator_open = true
	if is_instance_valid(_creator_overlay):
		_creator_overlay.visible = true
	SoundManager.play_hit()
	_refresh_creator_ui()
	_rebuild_char_preview(true)

func _close_creator() -> void:
	if not _creator_open:
		return
	_creator_open = false
	if is_instance_valid(_creator_overlay):
		_creator_overlay.visible = false
	SoundManager.play_hit()
	_refresh_char_ui()
	_refresh_creator_ui()
	_rebuild_char_preview(false)

func _creator_step(key: String, step: int) -> void:
	if _playing:
		return
	SoundManager.play_hit()
	if key == "class":
		var nxt: String = CatCreator.cycle("class", step)
		if CHAR_INFO.has(nxt):
			_select_character(nxt)
		return
	CatCreator.cycle(key, step)
	_refresh_creator_ui()
	_rebuild_char_preview(true)

func _creator_randomize() -> void:
	if _playing:
		return
	SoundManager.play_hit()
	CatCreator.set_race(CatCreator.RACE_ORDER[randi() % CatCreator.RACE_ORDER.size()])
	CatCreator.set_choice("eyes", CatCreator.EYE_ORDER[randi() % CatCreator.EYE_ORDER.size()])
	CatCreator.set_choice("fur", CatCreator.FUR_ORDER[randi() % CatCreator.FUR_ORDER.size()])
	CatCreator.set_choice("ears", CatCreator.EAR_ORDER[randi() % CatCreator.EAR_ORDER.size()])
	CatCreator.set_choice("outfit", CatCreator.OUTFIT_ORDER[randi() % CatCreator.OUTFIT_ORDER.size()])
	var nxt_class: String = CatCreator.CLASS_ORDER[randi() % CatCreator.CLASS_ORDER.size()]
	CatCreator.set_class_id(nxt_class)
	if CHAR_INFO.has(nxt_class):
		_select_character(nxt_class)
	else:
		_refresh_creator_ui()
		_rebuild_char_preview(true)

func _refresh_creator_ui() -> void:
	if _creator_rows.is_empty():
		return
	var cc: Dictionary = CatCreator.get_cfg()
	var race_id: String = str(cc.get("race", "cat"))
	var class_id: String = str(cc.get("class", "cat"))
	var eyes: String = str(cc.get("eyes", "original"))
	var fur: String = str(cc.get("fur", "original"))
	var ears: String = str(cc.get("ears", "normales"))
	var outfit: String = str(cc.get("outfit", "auto"))
	var texts: Dictionary = {
		"race": "RAZA: " + str(CatCreator.RAZAS.get(race_id, {}).get("name", race_id)).to_upper(),
		"class": "CLASE: " + CatCreator.class_name_of(class_id) + " · " + CatCreator.tier_label(class_id).to_upper(),
		"eyes": "OJOS: " + str(CatCreator.EYE_COLORS.get(eyes, {}).get("name", eyes)).to_upper(),
		"fur": "PELO: " + str(CatCreator.FUR_COLORS.get(fur, {}).get("name", fur)).to_upper(),
		"ears": "OREJAS: " + str(CatCreator.EAR_TYPES.get(ears, {}).get("name", ears)).to_upper(),
		"outfit": "ROPA: " + str(CatCreator.OUTFITS.get(outfit, {}).get("name", outfit)).to_upper(),
	}
	for key in _creator_rows.keys():
		var row: Dictionary = _creator_rows[key]
		var main: _PillButton = row.get("main")
		if is_instance_valid(main):
			main.text = str(texts.get(key, key))
			main.queue_redraw()
	if is_instance_valid(_creator_chrome):
		_creator_chrome.queue_redraw()

func _draw_creator_chrome(ci: _DrawNode) -> void:
	var ink := Color(0.02, 0.016, 0.034)
	# Panel izquierdo translúcido para dejar ver el gato en el centro
	ci.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(360, 0), Vector2(360, H), Vector2(0, H)]),
		PackedColorArray([Color(ink.r, ink.g, ink.b, 0.90), Color(ink.r, ink.g, ink.b, 0.72), Color(ink.r, ink.g, ink.b, 0.82), Color(ink.r, ink.g, ink.b, 0.92)]))
	ci.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, 96), Vector2(0, 96)]),
		PackedColorArray([Color(ink.r, ink.g, ink.b, 0.88), Color(ink.r, ink.g, ink.b, 0.88), Color(ink.r, ink.g, ink.b, 0.0), Color(ink.r, ink.g, ink.b, 0.0)]))
	ci.draw_rect(Rect2(24, 96, 3, 520), Color(CYAN.r, CYAN.g, CYAN.b, 0.75))
	ci.draw_rect(Rect2(24, 96, 3, 90), GOLD)
	var title: String = "CREADOR DE PERSONAJE"
	ci.tq_clear()
	ci.tq_spaced_center(W * 0.5, 50.0, title, 28, Color(0.98, 0.86, 0.58), 5.0)
	ci.tq_spaced_center(W * 0.5, 72.0, "RAZA + APARIENCIA + CLASE", 10, Color(0.72, 0.68, 0.72, 0.95), 2.4)
	ci.tq_spaced(Vector2(38, 118), "PERSONALIZÁ A TU GATO", 10, Color(GOLD.r, GOLD.g, GOLD.b, 0.90), 1.8)
	var cc: Dictionary = CatCreator.get_cfg()
	var class_id: String = str(cc.get("class", "cat"))
	var rname: String = str(CatCreator.RAZAS.get(str(cc.get("race", "cat")), {}).get("name", ""))
	var rdesc: String = str(CatCreator.RAZAS.get(str(cc.get("race", "cat")), {}).get("desc", ""))
	var cname: String = CatCreator.class_name_of(class_id)
	var tier: String = CatCreator.tier_label(class_id)
	ci.tq_str(Vector2(38, 584), "RAZA: " + rname.to_upper(), 11, Color(0.92, 0.88, 0.82))
	ci.tq_multi(Vector2(38, 600), rdesc, 274.0, 9, 2, Color(0.72, 0.68, 0.72))
	ci.tq_str(Vector2(38, 634), "CLASE: " + cname + " [" + tier + "]", 11, Color(CYAN.r, CYAN.g, CYAN.b, 0.95))
	var mum: int = Progression.level_of(class_id)
	var mult: float = CatCreator.class_power_mult(mum)
	ci.tq_multi(Vector2(38, 650), "Nivel %d · daño de clase x%.2f. Subí de nivel para mejorar la clase." % [mum, mult], 274.0, 9, 2, Color(0.72, 0.68, 0.72))
	ci.tq_spaced(Vector2(38, 694), "A / D CAMBIAR CLASE   ·   ESC VOLVER", 8, Color(0.60, 0.58, 0.64, 0.9), 1.2)
	ci.flush_text()

func _build_controls_modal() -> void:
	_controls_modal = _DrawNode.new()
	_controls_modal.name = "ControlsModal"
	_controls_modal.position = Vector2.ZERO
	_controls_modal.size = Vector2(W, H)
	_controls_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	_controls_modal.on_draw = _draw_controls_bg
	_controls_modal.visible = false
	_ui_root.add_child(_controls_modal)

	var defs: Array = Controls.get_action_defs()
	for i in defs.size():
		var def: Dictionary = defs[i]
		var id: String = def["id"]
		var col: int = 0 if i < 8 else 1
		var row: int = i if i < 8 else i - 8
		var bx: float = MODAL_RECT.position.x + 28.0 + col * 386.0 + 210.0
		var by: float = MODAL_RECT.position.y + 100.0 + row * 36.0 + 3.0
		var bb := _BindButton.new()
		bb.action_id = id
		bb.position = Vector2(bx, by)
		bb.size = Vector2(132.0, 28.0)
		bb.activate.connect(_start_rebind)
		bb.mouse_entered.connect(_on_button_hover)
		_controls_modal.add_child(bb)
		_rebind_buttons[id] = bb

	_reset_btn = _PillButton.new()
	_reset_btn.text = "RESTAURAR"
	_reset_btn.accent = GOLD
	_reset_btn.font_size = 12
	_reset_btn.position = MODAL_RECT.position + Vector2(28.0, MODAL_RECT.size.y - 58.0)
	_reset_btn.size = Vector2(170.0, 38.0)
	_reset_btn.pressed.connect(_reset_bindings)
	_reset_btn.mouse_entered.connect(_on_button_hover)
	_controls_modal.add_child(_reset_btn)

	_close_btn = _PillButton.new()
	_close_btn.text = "CERRAR"
	_close_btn.accent = CYAN
	_close_btn.primary = true
	_close_btn.font_size = 13
	_close_btn.position = MODAL_RECT.position + Vector2(MODAL_RECT.size.x - 28.0 - 160.0, MODAL_RECT.size.y - 58.0)
	_close_btn.size = Vector2(160.0, 38.0)
	_close_btn.pressed.connect(_close_controls)
	_close_btn.mouse_entered.connect(_on_button_hover)
	_controls_modal.add_child(_close_btn)
	_refresh_bind_labels()

# ==============================================================================
# DIBUJO VECTORIAL (fondo, decoración, panel de personajes, modal)
# ==============================================================================

func _gold_brackets(ci: _DrawNode, col: Color, m: float = 20.0, l: float = 26.0) -> void:
	# Escuadras ornamentales en las cuatro esquinas
	ci.draw_polyline(PackedVector2Array([Vector2(m, m + l), Vector2(m, m), Vector2(m + l, m)]), col, 2.0, true)
	ci.draw_polyline(PackedVector2Array([Vector2(W - m - l, m), Vector2(W - m, m), Vector2(W - m, m + l)]), col, 2.0, true)
	ci.draw_polyline(PackedVector2Array([Vector2(m, H - m - l), Vector2(m, H - m), Vector2(m + l, H - m)]), col, 2.0, true)
	ci.draw_polyline(PackedVector2Array([Vector2(W - m - l, H - m), Vector2(W - m, H - m), Vector2(W - m, H - m - l)]), col, 2.0, true)

func _draw_home_bg(ci: _DrawNode) -> void:
	var ink := Color(0.0, 0.0, 0.0)
	# Gradiente lateral izquierdo para que el menú sea legible sobre la escena 3D
	ci.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(600, 0), Vector2(500, H), Vector2(0, H)]),
		PackedColorArray([Color(ink.r, ink.g, ink.b, 0.94), Color(ink.r, ink.g, ink.b, 0.0), Color(ink.r, ink.g, ink.b, 0.0), Color(ink.r, ink.g, ink.b, 0.94)]))
	# Línea vertical de acento
	ci.draw_rect(Rect2(28, 84, 2, 628), Color(GOLD, 0.30))
	ci.draw_rect(Rect2(28, 84, 2, 64), GOLD)
	ci.draw_rect(Rect2(28, 648, 2, 64), GOLD)
	_gold_brackets(ci, Color(GOLD, 0.35), 14.0, 22.0)

func _draw_home_deco(ci: _DrawNode) -> void:
	# Trazos diagonales de fondo tras el título
	ci.draw_line(Vector2(452, 86), Vector2(318, 300), Color(0.93, 0.20, 0.28, 0.10), 26.0)
	ci.draw_line(Vector2(474, 112), Vector2(370, 262), Color(GOLD.r, GOLD.g, GOLD.b, 0.09), 6.0)
	# Cabecera superior
	var kx: float = 56.0
	var ky: float = 74.0
	ci.draw_colored_polygon(PackedVector2Array([Vector2(kx + 6, ky - 11), Vector2(kx + 12, ky - 5), Vector2(kx + 6, ky + 1), Vector2(kx, ky - 5)]), GOLD)
	var kicker: String = "QUE MIRAS BOBO"
	ci.draw_spaced(Vector2(kx + 22, ky), kicker, 11, Color(0.86, 0.70, 0.42, 0.95), 2.4)
	var kw: float = ci.spaced_width(kicker, 11, 2.4)
	ci.draw_line(Vector2(kx + 22 + kw + 14, ky - 4.5), Vector2(486, ky - 4.5), Color(GOLD, 0.25), 1.0)
	# Subrayado del título
	ci.draw_rect(Rect2(56, 283, 112, 3), GOLD)
	ci.draw_rect(Rect2(174, 284, 312, 1.5), Color(GOLD, 0.30))
	ci.draw_rect(Rect2(56, 290, 28, 1.5), Color(GOLD, 0.5))

func _draw_home_footer(ci: _DrawNode) -> void:
	var ink := Color(0.015, 0.012, 0.03)
	ci.draw_polygon(PackedVector2Array([Vector2(0, 692), Vector2(W, 692), Vector2(W, H), Vector2(0, H)]),
		PackedColorArray([Color(ink.r, ink.g, ink.b, 0.0), Color(ink.r, ink.g, ink.b, 0.0), Color(ink.r, ink.g, ink.b, 0.86), Color(ink.r, ink.g, ink.b, 0.86)]))
	ci.draw_rect(Rect2(56, 704, 430, 1), Color(GOLD, 0.16))
	ci.draw_spaced(Vector2(56, 728), "W / S  NAVEGAR      ENTER  ELEGIR      ESC  SALIR", 10, Color(0.68, 0.64, 0.68, 0.95), 1.4)

func _draw_chars_chrome(ci: _DrawNode) -> void:
	# Renderizado optimizado: primero las formas vectoriales del fondo/panel,
	# luego la cola de textos diferida para agrupar llamadas de dibujado.
	var info: Dictionary = CHAR_INFO[_selected_char]
	var accent: Color = info["accent"]
	var ink := Color(0.02, 0.016, 0.034)

	# --- Gradientes de apoyo para legibilidad sobre la escena 3D ---
	ci.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, 92), Vector2(0, 92)]),
		PackedColorArray([Color(ink.r, ink.g, ink.b, 0.90), Color(ink.r, ink.g, ink.b, 0.90), Color(ink.r, ink.g, ink.b, 0.0), Color(ink.r, ink.g, ink.b, 0.0)]))
	ci.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(318, 0), Vector2(288, H), Vector2(0, H)]),
		PackedColorArray([Color(ink.r, ink.g, ink.b, 0.78), Color(ink.r, ink.g, ink.b, 0.0), Color(ink.r, ink.g, ink.b, 0.0), Color(ink.r, ink.g, ink.b, 0.80)]))
	ci.draw_polygon(PackedVector2Array([Vector2(716, 0), Vector2(W, 0), Vector2(W, H), Vector2(716, H)]),
		PackedColorArray([Color(ink.r, ink.g, ink.b, 0.0), Color(ink.r, ink.g, ink.b, 0.84), Color(ink.r, ink.g, ink.b, 0.88), Color(ink.r, ink.g, ink.b, 0.0)]))

	# --- Escuadras ornamentales de esquina ---
	var brackets_col := Color(GOLD.r, GOLD.g, GOLD.b, 0.28)
	ci.draw_polyline(PackedVector2Array([Vector2(12, 32), Vector2(12, 12), Vector2(32, 12)]), brackets_col, 2.0, true)
	ci.draw_polyline(PackedVector2Array([Vector2(W - 32, 12), Vector2(W - 12, 12), Vector2(W - 12, 32)]), brackets_col, 2.0, true)
	ci.draw_polyline(PackedVector2Array([Vector2(12, H - 32), Vector2(12, H - 12), Vector2(32, H - 12)]), brackets_col, 2.0, true)
	ci.draw_polyline(PackedVector2Array([Vector2(W - 32, H - 12), Vector2(W - 12, H - 12), Vector2(W - 12, H - 32)]), brackets_col, 2.0, true)

	ci.tq_clear()
	# --- Cabecera superior ---
	var sx: float = W * 0.5
	var title: String = "PERSONAJES"
	var tw: float = ci.spaced_width(title, 28, 5.0)
	var ly: float = 41.0
	ci.draw_rect(Rect2(sx - tw * 0.5 - 104, ly - 0.75, 78, 1.5), Color(GOLD, 0.55))
	ci.draw_rect(Rect2(sx + tw * 0.5 + 26, ly - 0.75, 78, 1.5), Color(GOLD, 0.55))
	for s in [-1.0, 1.0]:
		var dx: float = sx + s * (tw * 0.5 + 114.0)
		ci.draw_polygon(PackedVector2Array([Vector2(dx, ly - 6), Vector2(dx + 6, ly), Vector2(dx, ly + 6), Vector2(dx - 6, ly)]),
			PackedColorArray([Color(accent.r, accent.g, accent.b, 0.95), Color(accent.r, accent.g, accent.b, 0.95), Color(accent.r, accent.g, accent.b, 0.95), Color(accent.r, accent.g, accent.b, 0.95)]))
	ci.draw_rect(Rect2(28, 644, 110, 1.5), Color(accent.r, accent.g, accent.b, 0.55))

	ci.tq_spaced_center(sx, 50.0, title, 28, Color(0.98, 0.86, 0.58), 5.0)
	ci.tq_spaced_center(sx, 71.0, "ELIGE A TU GATILLO", 10, Color(0.72, 0.68, 0.72, 0.95), 2.4)
	ci.tq_spaced(Vector2(28, 634), "CLICK EN UNA CARTA   O   A / D PARA CAMBIAR", 10, Color(0.66, 0.62, 0.66, 0.92), 1.5)

	# --- Panel de información ---
	var pr: Rect2 = PANEL_RECT
	var px: float = pr.position.x
	var py: float = pr.position.y
	var pw: float = pr.size.x
	var ppts: PackedVector2Array = _DrawBase.chamfer_poly(pr, 18, 4, 18, 4)
	ci.draw_colored_polygon(ppts, Color(0.042, 0.035, 0.064, 0.93))
	ci.draw_rect(Rect2(px + 18, py, pw - 22, 3), accent)
	ci.draw_rect(Rect2(px + 18, py + 67, pw - 36, 1.0), Color(accent.r, accent.g, accent.b, 0.38))

	var asc9: float = ci.font.get_ascent(9)
	var asc10: float = ci.font.get_ascent(10)
	var asc11: float = ci.font.get_ascent(11)
	var asc12: float = ci.font.get_ascent(12)
	var inner_w: float = pw - 40.0
	var y: float = py + 72.0

	# Nombre + rol
	ci.tq_str(Vector2(px + 20, py + 42), String(info["name"]), 28, accent.lerp(Color(1, 1, 1), 0.35))
	ci.tq_spaced(Vector2(px + 21, py + 60), String(info["role"]), 9, Color(0.76, 0.72, 0.74, 0.95), 2.0)

	# Descripción
	var desc: String = String(info["desc"])
	ci.tq_multi(Vector2(px + 20, y + asc12), desc, inner_w, 12, 3, Color(0.88, 0.84, 0.80, 0.98))
	y += ci.font.get_multiline_string_size(desc, HORIZONTAL_ALIGNMENT_LEFT, inner_w, 12, 3).y + 4.0

	# Estadísticas
	var hdr_col := Color(GOLD.r, GOLD.g, GOLD.b, 0.88)
	ci.tq_str(Vector2(px + 20, y + asc9), "ESTADÍSTICAS", 9, hdr_col)
	ci.draw_rect(Rect2(px + 168, y + asc9 * 0.6, pw - 188, 1.0), Color(1, 1, 1, 0.08))
	y += 17.0
	var stats: Array = info["stats"]
	var bx0: float = px + 144.0
	var val_rows: Array = []
	for i in stats.size():
		var row: Array = stats[i]
		var val: int = int(row[1])
		val_rows.append([y, row])
		for k in 5:
			var cr := Rect2(bx0 + k * 26.0, y + 2.0, 21.0, 7.0)
			if k < val:
				ci.draw_rect(cr, accent)
			else:
				ci.draw_rect(cr, Color(1, 1, 1, 0.07))
		y += 19.0
	for vr in val_rows:
		ci.tq_spaced(Vector2(px + 20, vr[0] + asc10), String(vr[1][0]), 10, Color(0.82, 0.78, 0.76, 0.96), 1.6)
	y += 3.0
	ci.draw_rect(Rect2(px + 18, y, pw - 36, 1.0), Color(1, 1, 1, 0.08))
	y += 8.0

	# Habilidades
	ci.tq_str(Vector2(px + 20, y + asc9), "HABILIDADES", 9, hdr_col)
	ci.draw_rect(Rect2(px + 112, y + asc9 * 0.6, pw - 132, 1.0), Color(1, 1, 1, 0.08))
	y += 17.0
	var abils: Array = info["abilities"]
	for ab in abils:
		var key: String = String(ab["key"])
		var kw: float = ci.spaced_width(key, 9, 1.2) + 16.0
		var pill := Rect2(px + 20, y, kw, 18.0)
		var pill_pts: PackedVector2Array = _DrawBase.chamfer_poly(pill, 5, 1, 5, 1)
		ci.draw_colored_polygon(pill_pts, Color(accent.r, accent.g, accent.b, 0.17))
		ci.draw_polyline(_DrawBase.closed(pill_pts), Color(accent.r, accent.g, accent.b, 0.68), 1.4, true)
		ci.tq_spaced(Vector2(px + 28, y + 12.5), key, 9, accent.lerp(Color(1, 1, 1), 0.35), 1.2)
		ci.tq_str(Vector2(px + 20 + kw + 8, y + 13.5), String(ab["title"]), 13, Color(0.96, 0.93, 0.87))
		y += 20.0
		var adesc: String = String(ab["desc"])
		ci.tq_multi(Vector2(px + 20, y + asc11), adesc, inner_w, 11, 2, Color(0.70, 0.66, 0.68, 0.98))
		y += ci.font.get_multiline_string_size(adesc, HORIZONTAL_ALIGNMENT_LEFT, inner_w, 11, 2).y + 5.0

	# Borde del panel
	ci.draw_polyline(_DrawBase.closed(ppts), Color(accent.r, accent.g, accent.b, 0.55), 2.0, true)

	# Pie centrado
	ci.tq_spaced_center(sx, 730.0, "A / D  CAMBIAR      ENTER  JUGAR      ESC  VOLVER", 10, Color(0.68, 0.64, 0.68, 0.95), 1.5)
	ci.flush_text()

func _draw_controls_bg(ci: _DrawNode) -> void:
	# Fondo oscuro + panel del modal
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.012, 0.01, 0.026, 0.86))
	var pr: Rect2 = MODAL_RECT
	var px: float = pr.position.x
	var py: float = pr.position.y
	var pw: float = pr.size.x
	var ph: float = pr.size.y
	var pts: PackedVector2Array = _DrawBase.chamfer_poly(pr, 10, 10, 10, 10)
	ci.draw_colored_polygon(pts, Color(0.045, 0.038, 0.07, 0.985))
	ci.draw_rect(Rect2(px + 10, py, pw - 20, 3), CYAN)
	ci.tq_clear()
	ci.tq_spaced_center(px + pw * 0.5, py + 42, "CONTROLES", 26, Color(0.98, 0.86, 0.58), 5.0)
	ci.tq_spaced_center(px + pw * 0.5, py + 62, "HAZ CLIC EN UNA TECLA PARA REASIGNARLA   ·   ESC CANCELA LA CAPTURA", 10, Color(0.72, 0.68, 0.72, 0.95), 2.0)
	ci.draw_rect(Rect2(px + 28, py + 80, pw - 56, 1.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.28))

	# Filas de acciones
	var defs: Array = Controls.get_action_defs()
	for i in defs.size():
		var def: Dictionary = defs[i]
		var col: int = 0 if i < 8 else 1
		var row: int = i if i < 8 else i - 8
		var rx: float = px + 28.0 + col * 386.0
		var ry: float = py + 100.0 + row * 36.0
		ci.draw_rect(Rect2(rx - 10, ry + 13, 3, 7), Color(CYAN.r, CYAN.g, CYAN.b, 0.55))
		ci.tq_str(Vector2(rx, ry + 22.0), String(def["label"]), 12, Color(0.85, 0.81, 0.75))
	ci.draw_rect(Rect2(px + 28 + 376, py + 102, 1.0, 284), Color(1, 1, 1, 0.07))
	ci.draw_rect(Rect2(px + 28, py + ph - 68, pw - 56, 1.0), Color(1, 1, 1, 0.08))
	ci.draw_polyline(_DrawBase.closed(pts), Color(CYAN.r, CYAN.g, CYAN.b, 0.50), 2.0, true)
	ci.flush_text()

# ==============================================================================
# WIDGETS DIBUJADOS A MANO (sin texturas ni fuentes externas)
# ==============================================================================

class _DrawBase extends Control:
	signal pressed
	var font: Font = null
	var hover_t: float = 0.0
	var _ht_target: float = 0.0
	# Cola de textos: se dibujan todos juntos al final para agrupar draw calls
	var _tq: Array = []

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _enter_tree() -> void:
		font = get_theme_default_font()

	func _process(delta: float) -> void:
		if hover_t != _ht_target:
			hover_t = move_toward(hover_t, _ht_target, delta * 9.0)
			queue_redraw()

	static func chamfer_poly(rect: Rect2, tl: float, tr: float, br: float, bl: float) -> PackedVector2Array:
		var x0: float = rect.position.x
		var y0: float = rect.position.y
		var x1: float = rect.end.x
		var y1: float = rect.end.y
		var pts := PackedVector2Array()
		# Orden horario: izquierda-arriba -> arriba-derecha -> derecha-abajo -> abajo-izquierda
		if tl > 0.0:
			pts.append(Vector2(x0, y0 + tl)); pts.append(Vector2(x0 + tl, y0))
		else:
			pts.append(Vector2(x0, y0))
		if tr > 0.0:
			pts.append(Vector2(x1 - tr, y0)); pts.append(Vector2(x1, y0 + tr))
		else:
			pts.append(Vector2(x1, y0))
		if br > 0.0:
			pts.append(Vector2(x1, y1 - br)); pts.append(Vector2(x1 - br, y1))
		else:
			pts.append(Vector2(x1, y1))
		if bl > 0.0:
			pts.append(Vector2(x0 + bl, y1)); pts.append(Vector2(x0, y1 - bl))
		else:
			pts.append(Vector2(x0, y1))
		return pts

	static func closed(pts: PackedVector2Array) -> PackedVector2Array:
		var out := PackedVector2Array(pts)
		if pts.size() > 0:
			out.append(pts[0])
		return out

	func spaced_width(text: String, size: int, spacing: float) -> float:
		var w: float = 0.0
		for i in text.length():
			w += font.get_string_size(text[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + spacing
		return maxf(0.0, w - spacing)

	func draw_spaced(pos: Vector2, text: String, size: int, col: Color, spacing: float) -> void:
		var x: float = pos.x
		for i in text.length():
			var ch: String = text[i]
			draw_string(font, Vector2(x, pos.y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
			x += font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + spacing

	func draw_spaced_right(right_x: float, y: float, text: String, size: int, col: Color, spacing: float) -> void:
		draw_spaced(Vector2(right_x - spaced_width(text, size, spacing), y), text, size, col, spacing)

	func draw_centered(cx: float, y: float, text: String, size: int, col: Color) -> void:
		var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_string(font, Vector2(cx - w * 0.5, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

	# --- Cola de texto (diferida al final del _draw) ---
	func tq_clear() -> void:
		_tq.clear()

	func tq_str(pos: Vector2, text: String, size: int, col: Color) -> void:
		_tq.append([0, pos, text, size, col])

	func tq_spaced(pos: Vector2, text: String, size: int, col: Color, spacing: float) -> void:
		var x: float = pos.x
		for i in text.length():
			var ch: String = text[i]
			_tq.append([0, Vector2(x, pos.y), ch, size, col])
			x += font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + spacing

	func tq_spaced_center(cx: float, y: float, text: String, size: int, col: Color, spacing: float) -> void:
		tq_spaced(Vector2(cx - spaced_width(text, size, spacing) * 0.5, y), text, size, col, spacing)

	func tq_spaced_right(right_x: float, y: float, text: String, size: int, col: Color, spacing: float) -> void:
		tq_spaced(Vector2(right_x - spaced_width(text, size, spacing), y), text, size, col, spacing)

	func tq_multi(pos: Vector2, text: String, width: float, size: int, max_lines: int, col: Color) -> void:
		_tq.append([1, pos, text, width, size, max_lines, col])

	func flush_text() -> void:
		for e in _tq:
			if e[0] == 0:
				draw_string(font, e[1], e[2], HORIZONTAL_ALIGNMENT_LEFT, -1, e[3], e[4])
			else:
				draw_multiline_string(font, e[1], e[2], HORIZONTAL_ALIGNMENT_LEFT, e[3], e[4], e[5], e[6])
		_tq.clear()

	func chevron(c: Vector2, col: Color, dir: float = 1.0, sz: float = 6.0, w: float = 2.4) -> void:
		draw_polyline(PackedVector2Array([c + Vector2(-sz * 0.6 * dir, -sz), c + Vector2(sz * 0.5 * dir, 0.0), c + Vector2(-sz * 0.6 * dir, sz)]), col, w, true)

	func cat_icon(p: Vector2, col: Color, eyes: Color) -> void:
		draw_colored_polygon(PackedVector2Array([p + Vector2(-15, -3), p + Vector2(-13, -19), p + Vector2(-3, -11)]), col)
		draw_colored_polygon(PackedVector2Array([p + Vector2(15, -3), p + Vector2(13, -19), p + Vector2(3, -11)]), col)
		draw_circle(p, 15.0, col)
		draw_circle(p + Vector2(-5.5, -1.0), 2.6, eyes)
		draw_circle(p + Vector2(5.5, -1.0), 2.6, eyes)
		draw_colored_polygon(PackedVector2Array([p + Vector2(-2.2, 4.5), p + Vector2(2.2, 4.5), p + Vector2(0.0, 7.4)]), eyes)

class _DrawNode extends _DrawBase:
	var on_draw: Callable

	func _init() -> void:
		super._init()
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		set_process(false)

	func _draw() -> void:
		if on_draw.is_valid():
			on_draw.call(self)

class _HomeButton extends _DrawBase:
	var text: String = ""
	var hint: String = ""
	var icon: String = "play"
	var primary: bool = false
	var focused: bool = false
	var hovered: bool = false

	func _ready() -> void:
		mouse_entered.connect(_on_enter)
		mouse_exited.connect(_on_exit)

	func _on_enter() -> void:
		hovered = true
		_ht_target = 1.0

	func _on_exit() -> void:
		hovered = false
		_ht_target = 1.0 if focused else 0.0

	func set_focus_state(v: bool) -> void:
		if focused == v:
			return
		focused = v
		_ht_target = 1.0 if (focused or hovered) else 0.0

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			accept_event()
			pressed.emit()

	func _draw() -> void:
		var t: float = hover_t
		var w: float = size.x
		var h: float = size.y
		var off: float = 6.0 * t
		var rect := Rect2(off, 1.0, w - 10.0, h - 2.0)
		var gold := Color(0.96, 0.78, 0.38)
		var cream := Color(0.95, 0.91, 0.84)
		var bg: Color
		var border: Color
		if primary:
			bg = Color(0.50, 0.07, 0.14, 0.94).lerp(Color(0.76, 0.13, 0.22, 0.98), t)
			border = Color(0.96, 0.78, 0.38, 0.85).lerp(Color(1.0, 0.90, 0.60, 1.0), t)
		else:
			bg = Color(0.055, 0.045, 0.085, 0.86).lerp(Color(0.115, 0.088, 0.145, 0.95), t)
			border = Color(0.96, 0.78, 0.38, 0.30).lerp(Color(0.96, 0.78, 0.38, 0.88), t)
		var pts: PackedVector2Array = chamfer_poly(rect, 12, 3, 12, 3)
		# --- Formas ---
		draw_colored_polygon(chamfer_poly(Rect2(rect.position + Vector2(0, 4), rect.size), 12, 3, 12, 3), Color(0, 0, 0, 0.28 + 0.22 * t))
		draw_colored_polygon(pts, bg)
		draw_colored_polygon(chamfer_poly(Rect2(rect.position + Vector2(1, 1), Vector2(rect.size.x - 2, rect.size.y * 0.46)), 11, 2, 0, 0), Color(1, 1, 1, 0.055 + 0.05 * t))
		var bar_col: Color = gold if primary else Color(gold.r, gold.g, gold.b, 0.40 + 0.60 * t)
		draw_rect(Rect2(rect.position.x, rect.position.y + 6.0, 5.0 + 2.0 * t, rect.size.y - 12.0), bar_col)
		draw_polyline(closed(pts), border, 2.0, true)
		var ic := Vector2(rect.position.x + 42.0, rect.position.y + h * 0.5)
		_draw_icon(ic, icon, gold if not primary else Color(1.0, 0.92, 0.68), t)
		var cy: float = rect.position.y + h * 0.5
		var ch_col := Color(gold.r, gold.g, gold.b, (0.30 if primary else 0.32) + 0.68 * t)
		chevron(Vector2(rect.end.x - 25.0 + 5.0 * t, cy), ch_col, 1.0, 7.0, 2.5)
		# --- Textos (agrupados) ---
		var fs: int = 26 if primary else 21
		var ty: float = cy + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5
		var tcol: Color = Color(1.0, 0.95, 0.84) if primary else cream.lerp(Color(1, 1, 1, 1), t)
		tq_clear()
		tq_str(Vector2(rect.position.x + 70.0, ty), text, fs, tcol)
		if hint != "":
			var hs: int = 10
			var hy: float = cy + (font.get_ascent(hs) - font.get_descent(hs)) * 0.5
			var hcol := Color(0.97, 0.88, 0.74, (0.62 if primary else 0.30) + 0.42 * t)
			tq_spaced_right(rect.end.x - 46.0, hy, hint, hs, hcol, 1.6)
		flush_text()

	func _draw_icon(c: Vector2, kind: String, col: Color, t: float) -> void:
		match kind:
			"play":
				var tri := PackedVector2Array([c + Vector2(-8, -11), c + Vector2(12, 0), c + Vector2(-8, 11)])
				draw_colored_polygon(tri, col)
				draw_polyline(closed(tri), col, 1.5, true)
			"chars":
				for k in 3:
					var p: Vector2 = c + Vector2((k - 1) * 13.0, (4.0 if k == 1 else 0.0) - 2.0)
					var dia := PackedVector2Array([p + Vector2(0, -8), p + Vector2(7, 0), p + Vector2(0, 8), p + Vector2(-7, 0)])
					var cc: Color = col if (k == 1 or t > 0.35) else Color(col.r, col.g, col.b, 0.65)
					draw_colored_polygon(dia, cc)
			"controls":
				for k in 3:
					var yy: float = -9.0 + k * 9.0
					draw_line(c + Vector2(-13, yy), c + Vector2(13, yy), col, 2.5, true)
					var kx: float = (-6.0 if k == 0 else (5.0 if k == 1 else -1.0)) + 3.0 * t * (1.0 if k == 1 else -1.0)
					draw_circle(c + Vector2(kx, yy), 4.2, Color(0.10, 0.08, 0.13, 1.0))
					draw_arc(c + Vector2(kx, yy), 4.2, 0.0, TAU, 14, col, 2.2, true)
			"quit":
				draw_polyline(PackedVector2Array([c + Vector2(-2, -11), c + Vector2(-12, -11), c + Vector2(-12, 11), c + Vector2(-2, 11)]), col, 2.5, true)
				draw_line(c + Vector2(-5, 0), c + Vector2(12, 0), col, 2.5, true)
				draw_polyline(PackedVector2Array([c + Vector2(5, -7), c + Vector2(12, 0), c + Vector2(5, 7)]), col, 2.5, true)

class _PillButton extends _DrawBase:
	var text: String = ""
	var accent: Color = Color(0.96, 0.78, 0.38)
	var primary: bool = false
	var font_size: int = 14
	var hovered: bool = false

	func _ready() -> void:
		mouse_entered.connect(_on_enter)
		mouse_exited.connect(_on_exit)

	func _on_enter() -> void:
		hovered = true
		_ht_target = 1.0

	func _on_exit() -> void:
		hovered = false
		_ht_target = 0.0

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			accept_event()
			pressed.emit()

	func _draw() -> void:
		var t: float = hover_t
		var r := Rect2(1.0, 1.0, size.x - 2.0, size.y - 2.0)
		var bg: Color
		var border: Color
		var tcol: Color
		if primary:
			bg = Color(accent.r * 0.20, accent.g * 0.20, accent.b * 0.20, 0.95).lerp(Color(accent.r * 0.44, accent.g * 0.44, accent.b * 0.44, 0.98), t)
			border = Color(accent.r, accent.g, accent.b, 0.72).lerp(accent.lerp(Color(1, 1, 1), 0.45), t)
			tcol = Color(0.97, 0.95, 0.92)
		else:
			bg = Color(0.06, 0.05, 0.085, 0.88).lerp(Color(0.12, 0.10, 0.155, 0.95), t)
			border = Color(accent.r, accent.g, accent.b, 0.32 + 0.55 * t)
			tcol = Color(0.85, 0.80, 0.74).lerp(Color(1, 1, 1, 1), t)
		var cut: float = minf(12.0, size.y * 0.32)
		var sh: float = 4.0 * t
		var pts: PackedVector2Array = chamfer_poly(r, cut, cut * 0.3, cut, cut * 0.3)
		# --- Formas ---
		draw_colored_polygon(chamfer_poly(Rect2(r.position + Vector2(0, 4), r.size), cut, cut * 0.3, cut, cut * 0.3), Color(0, 0, 0, 0.32))
		if primary:
			draw_colored_polygon(chamfer_poly(Rect2(r.position + Vector2(0, 3 + sh), r.size), cut, cut * 0.3, cut, cut * 0.3), Color(accent.r, accent.g, accent.b, 0.16 * t))
		draw_colored_polygon(pts, bg)
		draw_colored_polygon(chamfer_poly(Rect2(r.position + Vector2(1, 1), Vector2(r.size.x - 2, r.size.y * 0.46)), cut - 3, 1, 0, 0), Color(1, 1, 1, 0.05 + 0.05 * t))
		draw_polyline(closed(pts), border, 2.0, true)
		# --- Texto ---
		var fs: int = font_size
		var tw: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var ty: float = r.position.y + r.size.y * 0.5 + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5
		var tx: float = r.position.x + (r.size.x - tw) * 0.5
		tq_clear()
		if primary:
			tx -= 6.0
			tq_str(Vector2(tx, ty), text, fs, tcol)
			chevron(Vector2(r.end.x - 24.0 + 4.0 * t, r.position.y + r.size.y * 0.5), accent.lerp(Color(1, 1, 1), 0.3), 1.0, 6.0, 2.4)
		else:
			tq_spaced(Vector2(tx, ty), text, fs, tcol, 1.2)
		flush_text()

class _HomeChip extends _DrawBase:
	var char_name: String = "GATO"
	var role: String = ""
	var accent: Color = Color(0.98, 0.32, 0.36)
	var hovered: bool = false

	func _ready() -> void:
		mouse_entered.connect(_on_enter)
		mouse_exited.connect(_on_exit)

	func _on_enter() -> void:
		hovered = true
		_ht_target = 1.0

	func _on_exit() -> void:
		hovered = false
		_ht_target = 0.0

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			accept_event()
			pressed.emit()

	func set_char(nm: String, rl: String, ac: Color) -> void:
		char_name = nm
		role = rl
		accent = ac
		queue_redraw()

	func _draw() -> void:
		var t: float = hover_t
		var off: float = 4.0 * t
		var r := Rect2(off, 1.0, size.x - 10.0, size.y - 2.0)
		var gold := Color(0.96, 0.78, 0.38)
		var pts: PackedVector2Array = chamfer_poly(r, 12, 3, 12, 3)
		# --- Formas ---
		draw_colored_polygon(chamfer_poly(Rect2(r.position + Vector2(0, 4), r.size), 12, 3, 12, 3), Color(0, 0, 0, 0.26))
		draw_colored_polygon(pts, Color(0.05, 0.042, 0.078, 0.88).lerp(Color(0.085, 0.07, 0.115, 0.95), t))
		draw_colored_polygon(chamfer_poly(Rect2(r.position + Vector2(1, 1), Vector2(r.size.x * 0.55, r.size.y - 2)), 11, 0, 0, 11), Color(accent.r, accent.g, accent.b, 0.10 + 0.06 * t))
		draw_rect(Rect2(r.position.x, r.position.y + 8.0, 5.0, r.size.y - 16.0), Color(accent.r, accent.g, accent.b, 0.95))
		draw_polyline(closed(pts), Color(gold.r, gold.g, gold.b, 0.24 + 0.5 * t), 1.6, true)
		var rx: float = r.end.x - 24.0 + 4.0 * t
		chevron(Vector2(rx - 4.0, r.position.y + 29.0), Color(gold.r, gold.g, gold.b, 0.58 + 0.42 * t), 1.0, 5.0, 2.2)
		# --- Textos ---
		tq_clear()
		tq_spaced(Vector2(r.position.x + 20.0, r.position.y + 24.0), "PERSONAJE ACTIVO", 9, Color(gold.r, gold.g, gold.b, 0.80), 1.8)
		tq_str(Vector2(r.position.x + 20.0, r.position.y + 50.0), char_name, 22, accent.lerp(Color(1, 1, 1), 0.25))
		tq_spaced_right(rx - 14.0, r.position.y + 33.0, "CAMBIAR", 10, Color(gold.r, gold.g, gold.b, 0.58 + 0.42 * t), 1.5)
		tq_spaced_right(rx, r.position.y + 49.0, role, 8, Color(0.70, 0.66, 0.70, 0.92), 1.2)
		flush_text()

class _CharCard extends _DrawBase:
	var idx: int = 0
	var char_id: String = "cat"
	var char_name: String = ""
	var role: String = ""
	var accent: Color = Color(1, 1, 1)
	var stats: Array = []
	var selected: bool = false
	var hovered: bool = false

	func _ready() -> void:
		mouse_entered.connect(_on_enter)
		mouse_exited.connect(_on_exit)

	func _on_enter() -> void:
		hovered = true
		_ht_target = 1.0

	func _on_exit() -> void:
		hovered = false
		_ht_target = 0.0

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			accept_event()
			pressed.emit()

	func set_selected(v: bool) -> void:
		if selected == v:
			return
		selected = v
		queue_redraw()

	func _draw() -> void:
		var t: float = hover_t
		var gold := Color(0.96, 0.78, 0.38)
		var cream := Color(0.95, 0.91, 0.84)
		var off: float = (10.0 if selected else 5.0 * t)
		var r := Rect2(off, 1.0, size.x - 12.0, size.y - 2.0)
		var cut: float = 14.0
		var pts: PackedVector2Array = chamfer_poly(r, cut, 3, cut, 3)
		var bg := Color(0.050, 0.041, 0.074, 0.86)
		if selected:
			var sel_bg := Color(0.055 + accent.r * 0.14, 0.045 + accent.g * 0.12, 0.080 + accent.b * 0.12, 0.94)
			bg = bg.lerp(sel_bg, 0.92)
		else:
			bg = bg.lerp(Color(0.10, 0.085, 0.135, 0.94), t)
		var border: Color
		if selected:
			border = Color(accent.r, accent.g, accent.b, 0.95)
		else:
			border = Color(gold.r, gold.g, gold.b, 0.20 + 0.50 * t)
		# --- Formas ---
		draw_colored_polygon(chamfer_poly(Rect2(r.position + Vector2(0, 4), r.size), cut, 3, cut, 3), Color(0, 0, 0, 0.28))
		draw_colored_polygon(pts, bg)
		draw_colored_polygon(chamfer_poly(Rect2(r.position + Vector2(1, 1), Vector2(r.size.x - 2, r.size.y * 0.48)), cut - 3, 2, 0, 0), Color(1, 1, 1, 0.045 + 0.045 * t))
		var bar_a: float = 1.0 if selected else 0.35 + 0.55 * t
		draw_rect(Rect2(r.position.x, r.position.y + 9.0, 5.0, r.size.y - 18.0), Color(accent.r, accent.g, accent.b, bar_a))
		if selected:
			draw_rect(Rect2(r.position.x + cut, r.position.y, r.size.x - cut - 4.0, 2.5), Color(accent.r, accent.g, accent.b, 0.85))
			var mcy: float = r.position.y + r.size.y * 0.5
			draw_colored_polygon(PackedVector2Array([Vector2(0.0, mcy - 7.0), Vector2(7.0, mcy), Vector2(0.0, mcy + 7.0)]), accent)
		draw_polyline(closed(pts), border, 2.5 if selected else 1.6, true)
		var tx: float = r.position.x + 19.0
		if selected:
			draw_circle(Vector2(tx + 3.0, r.position.y + 99.0), 3.0, accent)
		var ic_col := Color(accent.r, accent.g, accent.b, 1.0 if selected else 0.62 + 0.33 * t)
		cat_icon(Vector2(r.end.x - 38.0, r.position.y + 73.0), ic_col, Color(0.05, 0.04, 0.075, 1.0))
		# --- Textos ---
		var num_col := Color(accent.r, accent.g, accent.b, 0.92 if selected else 0.70)
		var ncol: Color = accent.lerp(Color(1, 1, 1), 0.28) if selected else cream.lerp(Color(1, 1, 1), t)
		var st_txt: String = ""
		for st in stats:
			var lab: String = String(st[0])
			if lab == "VELOCIDAD": lab = "VEL"
			elif lab == "ALCANCE": lab = "ALC"
			if st_txt != "":
				st_txt += "   "
			st_txt += lab + " " + str(int(st[1]))
		tq_clear()
		tq_spaced(Vector2(tx, r.position.y + 27.0), "0%d" % (idx + 1), 10, num_col, 2.0)
		tq_spaced_right(r.end.x - 18.0, r.position.y + 27.0, role, 9, Color(0.72, 0.68, 0.70, 0.92), 1.3)
		tq_str(Vector2(tx, r.position.y + 58.0), char_name, 24, ncol)
		tq_spaced(Vector2(tx, r.position.y + 82.0), st_txt, 10, Color(0.74, 0.70, 0.72, 0.92), 1.0)
		if selected:
			tq_spaced(Vector2(tx + 13.0, r.position.y + 103.0), "EN JUEGO", 9, Color(accent.r, accent.g, accent.b, 0.95), 1.8)
		elif t > 0.05:
			tq_spaced(Vector2(tx, r.position.y + 103.0), "ELEGIR", 9, Color(gold.r, gold.g, gold.b, 0.75 * t), 1.8)
		flush_text()

class _BindButton extends _DrawBase:
	signal activate(action_id: String)
	var action_id: String = ""
	var text: String = ""
	var listening: bool = false
	var hovered: bool = false

	func _ready() -> void:
		mouse_entered.connect(_on_enter)
		mouse_exited.connect(_on_exit)

	func _on_enter() -> void:
		hovered = true
		_ht_target = 1.0

	func _on_exit() -> void:
		hovered = false
		_ht_target = 0.0

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			accept_event()
			activate.emit(action_id)

	func set_state(txt: String, is_listening: bool) -> void:
		if text == txt and listening == is_listening:
			return
		text = txt
		listening = is_listening
		queue_redraw()

	func _draw() -> void:
		var t: float = hover_t
		var r := Rect2(1.0, 1.0, size.x - 2.0, size.y - 2.0)
		var bg := Color(0.035, 0.035, 0.065, 0.94)
		var border := Color(CYAN.r, CYAN.g, CYAN.b, 0.42 + 0.55 * t)
		var tcol := Color(0.62, 0.95, 1.0, 0.95)
		if listening:
			bg = Color(0.17, 0.115, 0.035, 0.97)
			border = Color(1.0, 0.82, 0.35, 0.95)
			tcol = Color(1.0, 0.90, 0.55, 1.0)
		else:
			bg = bg.lerp(Color(0.07, 0.22, 0.28, 0.97), 0.6 * t)
		var pts: PackedVector2Array = chamfer_poly(r, 6.0, 1.5, 6.0, 1.5)
		draw_colored_polygon(pts, bg)
		if listening:
			draw_rect(Rect2(r.position.x, r.position.y + 3.0, 3.0, r.size.y - 6.0), Color(1.0, 0.82, 0.35, 0.95))
		draw_polyline(closed(pts), border, 2.0 if listening else 1.5, true)
		tq_clear()
		var tw: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		tq_str(Vector2(size.x * 0.5 - tw * 0.5, r.position.y + r.size.y * 0.5 + (font.get_ascent(11) - font.get_descent(11)) * 0.5), text, 11, tcol)
		flush_text()
