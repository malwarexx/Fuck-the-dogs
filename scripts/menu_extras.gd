extends CanvasLayer
# Extras del menú: fondo pintado, girar con el mouse, poses y modo ligero.

const BACKGROUND := "res://assets/menu/fondo_castillo.png"

# Poses: brazos, piernas y torso como [giro_x, giro_z]. Negativo en x = hacia adelante.
const POSES := {
	"Relajado": {"arm_l": [0.0, -0.12], "arm_r": [0.0, 0.12], "leg_l": [0.0, 0.0], "leg_r": [0.0, 0.0], "body": [0.0, 0.0], "drop": 0.0},
	"Saludo": {"arm_l": [0.0, -0.2], "arm_r": [-0.2, 2.5], "leg_l": [0.0, -0.06], "leg_r": [0.0, 0.06], "body": [0.0, -0.08], "drop": 0.0},
	"Pelea": {"arm_l": [-1.6, -0.35], "arm_r": [-0.9, 0.45], "leg_l": [-0.45, -0.12], "leg_r": [0.45, 0.12], "body": [0.22, 0.0], "drop": 0.07},
	"Victoria": {"arm_l": [0.0, -2.6], "arm_r": [0.0, 2.6], "leg_l": [0.0, -0.22], "leg_r": [0.0, 0.22], "body": [-0.12, 0.0], "drop": 0.0},
	"Ninja": {"arm_l": [1.1, -0.5], "arm_r": [1.1, 0.5], "leg_l": [-0.8, -0.1], "leg_r": [0.7, 0.1], "body": [0.45, 0.0], "drop": 0.14},
	"Hechizo": {"arm_l": [-1.3, -0.5], "arm_r": [-2.4, 0.35], "leg_l": [0.15, -0.08], "leg_r": [-0.2, 0.08], "body": [-0.15, 0.1], "drop": 0.0},
}
const FIRST := {"catknight": "Pelea", "cat": "Saludo", "pelu": "Relajado", "negro": "Ninja", "diamond": "Pelea", "mago": "Hechizo"}

var menu: Node = null
static var light_mode: bool = false
var _picture: MeshInstance3D
var _rig_id: int = 0
var _rest: Dictionary = {}
var _pose_of: Dictionary = {}
var _pose: String = "Relajado"
var _jump: float = 0.0
var _dragging: bool = false
var _dragged: float = 0.0
var _spin: float = 0.0
var _time: float = 0.0
var _auto: float = 0.0
var _bg_id: String = ""
var _hint: Label

func _ready() -> void:
	layer = 4
	_build_background()
	_tidy()
	_apply_light_mode()
	_hint = Label.new()
	_hint.position = Vector2(312, 690)
	_hint.size = Vector2(400, 24)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 13)
	_hint.add_theme_constant_override("outline_size", 6)
	_hint.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(_hint)

# Cuadro pegado a la cámara, detrás de todo (lo más barato de dibujar)
func _build_background() -> void:
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.disable_fog = true
	mat.albedo_texture = load(BACKGROUND)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var quad = QuadMesh.new()
	quad.size = Vector2(29.2, 21.9)
	_picture = MeshInstance3D.new()
	_picture.mesh = quad
	_picture.material_override = mat
	_picture.position = Vector3(0, 0, -30)
	menu._cam.add_child(_picture)

# Quita el arco viejo (ahora está el castillo) y achica el piso
func _tidy() -> void:
	for child in menu.get_children():
		if not child is MeshInstance3D or child.mesh == menu._ember_mesh:
			continue
		if child.position.z < -4.0:
			child.visible = false
		elif child.mesh is PlaneMesh and child.mesh.size.x > 20.0:
			var floor_mesh = PlaneMesh.new()
			floor_mesh.size = Vector2(12, 9)
			child.mesh = floor_mesh

# Modo ligero (tecla L): sin niebla, sin luces puntuales, sin pintura ni chispas
func _apply_light_mode() -> void:
	for child in menu.get_children():
		if child is WorldEnvironment:
			child.environment.fog_enabled = not light_mode
			child.environment.ambient_light_energy = 1.7 if light_mode else 1.25
	menu._rim_light.visible = not light_mode
	menu._torch_light.visible = not light_mode
	_picture.visible = not light_mode
	for ember in menu._embers:
		ember["node"].visible = not light_mode

# Zona donde está el gato, según la pantalla
func _model_area() -> Rect2:
	if menu._view == menu.View.CHARS:
		return Rect2(322, 90, 360, 590)
	return Rect2(520, 110, 500, 560)

func _input(event: InputEvent) -> void:
	if menu._playing or menu._controls_modal_open:
		_dragging = false
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _model_area().has_point(event.position):
			_dragging = true
			_dragged = 0.0
			_spin = 0.0
		elif not event.pressed and _dragging:
			_dragging = false
			if _dragged < 6.0:
				_next_pose()
	elif event is InputEventMouseMotion and _dragging:
		_dragged += absf(event.relative.x)
		_spin = event.relative.x * 0.012
		menu._turntable.rotation.y += _spin
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_next_pose()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_L:
		light_mode = not light_mode
		_apply_light_mode()

func _next_pose(silent: bool = false) -> void:
	_auto = 0.0
	var names = POSES.keys()
	_pose = names[(names.find(_pose) + 1) % names.size()]
	_pose_of[menu._selected_char] = _pose
	_jump = 1.0
	if not silent:
		SoundManager.play_hit()

func _process(delta: float) -> void:
	_time += delta
	var rig: Dictionary = menu._cat_rig
	if not rig.has("root") or not is_instance_valid(rig["root"]):
		return
	if rig["root"].get_instance_id() != _rig_id:   # cambió el personaje
		_rig_id = rig["root"].get_instance_id()
		_pose = _pose_of.get(menu._selected_char, FIRST.get(menu._selected_char, "Relajado"))
		_rest.clear()
		for key in ["body", "arm_l", "arm_r", "leg_l", "leg_r"]:
			if rig.has(key) and is_instance_valid(rig[key]):
				_rest[key] = [rig[key].rotation, rig[key].position]
		menu._turntable.rotation.y = 0.0
		_spin = 0.0

	if not _dragging:   # un poco de inercia al soltar
		menu._turntable.rotation.y += _spin
		_spin = lerpf(_spin, 0.0, minf(1.0, delta * 6.0))
	_jump = maxf(0.0, _jump - delta * 2.5)

	# cambian de pose solitos
	_auto += delta
	if _auto >= 3.5 and not _dragging:
		_next_pose(true)
	if _bg_id != menu._selected_char:   # cada gato tiene su fondo
		_bg_id = menu._selected_char
		var path := "res://assets/menu/fondo_%s.png" % _bg_id
		if ResourceLoader.exists(path):
			_picture.material_override.albedo_texture = load(path)
	if rig.has("book"):
		var book: Node3D = rig["book"]
		book.position.y = 0.45 + sin(_time * 2.4) * 0.09
		book.rotation.y = sin(_time * 1.3) * 0.35
	var pose: Dictionary = POSES[_pose]
	var breath = sin(_time * 2.6)
	var blend = minf(1.0, delta * 9.0)
	for key in _rest:
		var node: Node3D = rig[key]
		var target: Vector3 = _rest[key][0]
		target.x += pose[key][0]
		target.z += pose[key][1]
		if key == "arm_r" and _pose == "Saludo":
			target.z += sin(_time * 9.0) * 0.3
		elif key == "arm_l" or key == "arm_r":
			target.x += breath * 0.07
		node.rotation = node.rotation.lerp(target, blend)
	if _rest.has("body"):
		var y: float = _rest["body"][1].y - pose["drop"] + breath * 0.018 + sin(_jump * PI) * 0.16
		if _pose == "Victoria":
			y += absf(sin(_time * 5.0)) * 0.07
		rig["body"].position.y = y
	_hint.text = "ARRASTRA: GIRAR  •  CLICK/E: POSE (%s)  •  L: LIGERO %s" % [_pose, "SÍ" if light_mode else "NO"]
	_hint.visible = not menu._controls_modal_open
