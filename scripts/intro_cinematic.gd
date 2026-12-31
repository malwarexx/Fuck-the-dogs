extends CanvasLayer
# Inicio: negro, el gato desmayado bajo la luna entre flores, se levanta y la mira.
# Click, Espacio o Esc para saltarla.

signal finished

const SPOT := Vector3(0.0, 0.0, -1.5)   # donde cae el rayo de luna (start_sky)

var player: Node = null
var hud: CanvasLayer = null
var _black: ColorRect
var _hint: Label
var _cam: Camera3D
var _actor: Node3D
var _body: Node3D
var _arms: Array = []
var _legs: Array = []
var _props: Node3D
var _t: float = 0.0
var _done: bool = false
var _body_rest := Vector3.ZERO

const END := 11.0

func _ready() -> void:
	layer = 60
	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_black)
	_hint = Label.new()
	_hint.text = "ESPACIO / CLICK para saltar"
	_hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_hint.position = Vector2(-270, -40)
	_hint.add_theme_font_size_override("font_size", 13)
	_hint.modulate.a = 0.0
	add_child(_hint)

# Mismo nodo dentro de la copia (se busca por posición de cada hijo)
func _twin(original_root: Node, copy_root: Node, node: Node) -> Node:
	var path: Array[int] = []
	while node != original_root:
		path.push_front(node.get_index())
		node = node.get_parent()
	for i in path:
		copy_root = copy_root.get_child(i)
	return copy_root

func start() -> void:
	player.is_cinematic_frozen = true
	if hud:
		hud.visible = false
	var world: Node = player.get_parent()
	_actor = player.visuals.duplicate(0)
	world.add_child(_actor)
	var rig: Dictionary = player._cat_rig
	_body = _twin(player.visuals, _actor, rig["body"])
	_body_rest = _body.rotation
	for key in ["arm_l", "arm_r"]:
		_arms.append(_twin(player.visuals, _actor, rig[key]))
	for key in ["leg_l", "leg_r"]:
		_legs.append(_twin(player.visuals, _actor, rig[key]))
	player.visuals.visible = false
	if player.get("_mage_book") != null:
		player._mage_book.visible = false
	if player.get("_knight") != null:
		player._knight.visible = false
	_build_props(world)
	_cam = Camera3D.new()
	_cam.fov = 58.0
	world.add_child(_cam)
	_cam.current = true
	_apply(0.0)

func _build_props(world: Node) -> void:
	_props = Node3D.new()
	world.add_child(_props)
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var colors := [Color(0.95, 0.95, 1.0), Color(0.55, 0.70, 1.0), Color(0.80, 0.55, 1.0), Color(1.0, 0.65, 0.80)]
	var tools: Array = []
	for i in colors.size() + 1:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		tools.append(st)
	var box := BoxMesh.new()
	var put := func(st: SurfaceTool, size: Vector3, pos: Vector3):
		st.append_from(box, 0, Transform3D(Basis.from_scale(size), pos))
	for i in 130:
		var a := rng.randf() * TAU
		var r := rng.randf_range(0.75, 3.6)
		var p := SPOT + Vector3(cos(a) * r, 0.0, sin(a) * r)
		var h := rng.randf_range(0.10, 0.28)
		put.call(tools[colors.size()], Vector3(0.035, h, 0.035), p + Vector3(0, h * 0.5, 0))
		var head: SurfaceTool = tools[rng.randi() % colors.size()]
		put.call(head, Vector3(0.17, 0.04, 0.06), p + Vector3(0, h, 0))
		put.call(head, Vector3(0.06, 0.04, 0.17), p + Vector3(0, h, 0))
	for i in tools.size():
		var c: Color = colors[i] if i < colors.size() else Color(0.20, 0.50, 0.28)
		var mi := MeshInstance3D.new()
		mi.mesh = tools[i].commit()
		mi.material_override = PS2Materials.make_flat_mat(c, 0.9, 0.0, c, 0.45)
		_props.add_child(mi)
	var moonlight := OmniLight3D.new()
	moonlight.light_color = Color(0.65, 0.78, 1.0)
	moonlight.light_energy = 2.2
	moonlight.omni_range = 6.0
	moonlight.position = SPOT + Vector3(0, 3.0, 0)
	_props.add_child(moonlight)

func _ease(a: float, b: float) -> float:
	return smoothstep(0.0, 1.0, clampf((_t - a) / (b - a), 0.0, 1.0))

func _apply(delta: float) -> void:
	_t += delta
	var twitch := sin(_t * 18.0) * 0.06 * _ease(3.0, 3.3) * (1.0 - _ease(3.6, 3.9))
	var sit := _ease(4.0, 5.8)     # se incorpora y queda sentado
	var stand := _ease(6.2, 7.4)   # se pone de pie
	var turn := _ease(7.5, 8.6)    # se gira hacia la luna
	var gaze := _ease(8.4, 9.8)    # levanta la mirada despacio

	var tilt := lerpf(-PI / 2.0, -0.35, sit) * (1.0 - stand)
	_actor.rotation = Vector3(tilt, PI * turn, twitch)
	# acostado: los pies quedan adelante para que el cuerpo caiga en la luz
	var lying := Vector3(0, 0.22, 0.85)
	var sitting := Vector3(0, -0.45, 0.2)
	_actor.position = SPOT + lying.lerp(sitting, sit).lerp(Vector3.ZERO, stand)
	var leg := lerpf(0.0, -1.2, sit) * (1.0 - stand)
	for l in _legs:
		l.rotation.x = leg
	for i in _arms.size():
		_arms[i].rotation.x = -0.9 * sit * (1.0 - stand) - 0.15 * gaze
		_arms[i].rotation.z = (-0.35 if i == 0 else 0.35) * (1.0 - sit)
	_body.rotation = _body_rest + Vector3(0.25 * sit * (1.0 - stand) - 0.32 * gaze, 0, 0)

	# cámara: de un lado mirando desde arriba, hasta detrás del gato mirando la luna
	var orbit := _ease(0.0, 7.0)
	var from := SPOT + Vector3(4.6, 3.9, 3.4).lerp(Vector3(2.4, 2.0, 3.6), orbit)
	var look := SPOT + Vector3(0, 0.45, 0).lerp(Vector3(0, 1.0, 0), stand)
	var behind := SPOT + Vector3(1.1, 1.15, 3.9)
	var moon: Vector3 = SPOT + Vector3(-0.10, 0.30, -0.892).normalized() * 14.0
	var up := _ease(7.6, 10.0)
	_cam.global_position = from.lerp(behind, up)
	_cam.look_at(look.lerp(moon, up), Vector3.UP)

	_black.color.a = 1.0 - _ease(1.2, 3.2)
	_hint.modulate.a = 0.7 * _ease(2.0, 3.0)

func _process(delta: float) -> void:
	if _done or not is_instance_valid(_cam):
		return
	player.is_cinematic_frozen = true
	_apply(minf(delta, 0.05))
	if _t >= END:
		_finish()

func _input(event: InputEvent) -> void:
	if _done or _t < 0.6:
		return
	var skip: bool = (event is InputEventKey and event.pressed and event.keycode in [KEY_SPACE, KEY_ESCAPE, KEY_ENTER]) \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if skip:
		get_viewport().set_input_as_handled()
		_finish()

# Pasa suave de la cámara del cine a la cámara de juego
func _finish() -> void:
	_done = true
	_hint.visible = false
	player.cam_yaw = 0.0
	player.cam_pitch = 0.0
	player.snap_camera()
	var goal: Transform3D = player.camera.global_transform
	var begin := _cam.global_transform
	player.camera.global_transform = begin
	player.camera.current = true
	_cam.queue_free()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_black, "color:a", 0.0, 0.4)
	tw.tween_method(func(k: float): player.camera.global_transform = begin.interpolate_with(goal, k), 0.0, 1.0, 1.1) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	player.visuals.visible = true
	if player.get("_mage_book") != null:
		player._mage_book.visible = true
	if player.get("_knight") != null:
		player._knight.visible = true
	_actor.queue_free()
	player.is_cinematic_frozen = false
	if hud:
		hud.visible = true
	# las flores se quedan en la sala
	finished.emit()
	queue_free()
