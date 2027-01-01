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
var _eyes: Array = []
var _body: Node3D
var _arms: Array = []
var _legs: Array = []
var _props: Node3D
var _t: float = 0.0
var _done: bool = false
var _body_rest := Vector3.ZERO

const END := 29.0
# momentos en que cambia la toma (con un parpadeo)
const CUTS := [5.0, 9.0, 13.5, 18.5, 22.0]
var _bars: Array = []
var _doubt: Label3D

func _ready() -> void:
	layer = 60
	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_black)
	for bottom in [false, true]:   # franjas de cine
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE if bottom else Control.PRESET_TOP_WIDE)
		bar.offset_top = -64.0 if bottom else 0.0
		bar.offset_bottom = 0.0 if bottom else 64.0
		add_child(bar)
		_bars.append(bar)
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
	_eyes = preload("res://scripts/cat_eyes.gd").find(_actor)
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
	_doubt = Label3D.new()
	_doubt.text = "?"
	_doubt.font_size = 96
	_doubt.outline_size = 20
	_doubt.pixel_size = 0.005
	_doubt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_doubt.modulate = Color(1.0, 0.85, 0.35, 0.0)
	_doubt.outline_modulate = Color(0, 0, 0, 0)
	_props.add_child(_doubt)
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

# 0 → 1 → 0 entre a y d
func _pulse(a: float, b: float, c: float, d: float) -> float:
	return _ease(a, b) * (1.0 - _ease(c, d))

func _apply(delta: float) -> void:
	_t += delta
	# despertar lento: sacudidas, intento fallido y por fin sentado
	var twitch := sin(_t * 16.0) * 0.05 * (_pulse(3.2, 3.5, 3.8, 4.2) + _pulse(6.6, 6.9, 7.3, 7.7))
	var attempt := _pulse(8.0, 9.4, 9.9, 10.6) * 0.45   # se levanta un poco y cae
	var sit := maxf(attempt, _ease(10.8, 13.4))
	var stand := _ease(18.8, 21.6)
	var turn := _ease(22.3, 24.6)
	var gaze := _ease(24.4, 27.2)
	# confusión: mira a un lado, al otro y a sus patas
	var side := _pulse(14.0, 14.7, 15.3, 15.9) - _pulse(15.9, 16.6, 17.0, 17.5)
	var paws := _pulse(17.4, 18.0, 18.6, 19.0)
	var wobble := sin(_t * 7.0) * 0.09 * _pulse(19.6, 20.4, 21.2, 22.0)

	var tilt := lerpf(-PI / 2.0, -0.35, sit) * (1.0 - stand)
	_actor.rotation = Vector3(tilt, PI * turn, twitch + wobble)
	# desmayado: ojos cerrados; al sentarse los abre con un par de parpadeos
	var abre := _t > 11.6 and not (_t > 12.0 and _t < 12.25) and not (_t > 12.7 and _t < 12.9)
	preload("res://scripts/cat_eyes.gd").set_open(_eyes, 1.0 if abre else 0.0)
	var lying := Vector3(0, 0.22, 0.85)
	var sitting := Vector3(0, -0.45, 0.2)
	_actor.position = SPOT + lying.lerp(sitting, sit).lerp(Vector3.ZERO, stand)
	var leg := lerpf(0.0, -1.2, sit) * (1.0 - stand)
	for l in _legs:
		l.rotation.x = leg
	for i in _arms.size():
		_arms[i].rotation.x = -0.9 * sit * (1.0 - stand) - 0.9 * paws - 0.15 * gaze
		_arms[i].rotation.z = (-0.35 if i == 0 else 0.35) * (1.0 - sit)
	_body.rotation = _body_rest + Vector3(0.25 * sit * (1.0 - stand) + 0.3 * paws - 0.32 * gaze, side * 0.75, side * 0.12)

	_doubt.position = SPOT + Vector3(0.45, 1.55 + sin(_t * 3.0) * 0.06, 0.2)
	var doubt := _pulse(14.3, 14.8, 17.6, 18.2)
	_doubt.modulate.a = doubt
	_doubt.outline_modulate.a = doubt

	_shot()

	var black := 1.0 - _ease(0.6, 3.6)
	for cut in CUTS:
		black = maxf(black, _pulse(cut - 0.22, cut, cut, cut + 0.3))
	_black.color.a = black
	_hint.modulate.a = 0.6 * _ease(2.0, 3.0)

# cada toma tiene su ángulo y un movimiento lento
func _shot() -> void:
	var moon: Vector3 = SPOT + Vector3(-0.10, 0.30, -0.892).normalized() * 14.0
	var from: Vector3
	var look: Vector3
	var fov := 58.0
	if _t < 5.0:        # primer plano de la cara, dormido
		var k := _ease(0.0, 5.0)
		from = Vector3(2.7, 1.7, -1.2).lerp(Vector3(2.0, 1.3, -0.7), k)
		look = Vector3(0, 0.3, -0.25)
		fov = 44.0
	elif _t < 9.0:      # desde arriba, girando entre las flores
		var a := lerpf(0.2, 1.3, _ease(5.0, 9.0))
		from = Vector3(sin(a) * 1.6, 4.4, cos(a) * 1.6)
		look = Vector3(0, 0.1, 0.1)
	elif _t < 13.5:     # a ras de suelo mientras se esfuerza
		from = Vector3(-3.0, 0.45, 1.6).lerp(Vector3(-2.4, 0.9, 2.2), _ease(9.0, 13.5))
		look = Vector3(0, 0.55, 0.0)
		fov = 50.0
	elif _t < 18.5:     # de frente: confundido
		from = Vector3(0.25, 1.1, 2.7).lerp(Vector3(-0.2, 1.0, 2.2), _ease(13.5, 18.5))
		look = Vector3(0, 0.85, -0.1)
		fov = 48.0
	elif _t < 22.0:     # plano abierto y alto mientras se pone de pie
		from = Vector3(3.8, 3.0, 4.4).lerp(Vector3(2.8, 1.9, 3.8), _ease(18.5, 22.0))
		look = Vector3(0, 0.8, 0)
	else:               # tensión: detrás del gato y, muy despacio, la luna
		var push := _ease(22.0, 25.0)
		var up := _ease(24.6, 28.6)
		from = Vector3(1.5, 1.7, 4.8).lerp(Vector3(0.9, 1.15, 3.0), push)
		look = Vector3(0, 1.0, 0).lerp(moon - SPOT, up)
		fov = lerpf(58.0, 47.0, push) + 11.0 * up
	_cam.fov = fov
	_cam.global_position = SPOT + from
	_cam.look_at(SPOT + look, Vector3.UP)
	# temblor leve en el momento de tensión
	var shake := _pulse(22.6, 23.8, 24.4, 25.2) * 0.012
	_cam.h_offset = sin(_t * 41.0) * shake
	_cam.v_offset = cos(_t * 33.0) * shake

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
	for bar in _bars:
		create_tween().tween_property(bar, "modulate:a", 0.0, 0.8)
	player.cam_yaw = 0.0
	player.cam_pitch = 0.0
	player.snap_camera()
	var goal: Transform3D = player.camera.global_transform
	var begin := _cam.global_transform
	player.camera.global_transform = begin
	player.camera.current = true
	_cam.queue_free()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_black, "color:a", 0.0, 0.9)
	tw.tween_method(func(k: float): player.camera.global_transform = begin.interpolate_with(goal, k), 0.0, 1.0, 2.2) \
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
		_reveal_hud()
	# las flores se quedan en la sala
	finished.emit()
	queue_free()

# cada parte del HUD entra suave y una tras otra (respetando las que están ocultas)
func _reveal_hud() -> void:
	var items: Array = []
	for child in hud.get_children():
		if child.name == "HUD":
			items.append_array(child.get_children().filter(func(n): return n is CanvasItem))
		elif child is CanvasItem:
			items.append(child)
	for i in items.size():
		var item: CanvasItem = items[i]
		var alpha := item.modulate.a
		item.modulate.a = 0.0
		var tw := item.create_tween()
		tw.tween_interval(0.12 * i)
		tw.tween_property(item, "modulate:a", alpha, 1.6).set_trans(Tween.TRANS_SINE)
	hud.visible = true
