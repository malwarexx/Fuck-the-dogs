extends Node3D
# Catknight: gatito clarito y su stand de esgrima (estocadas, barrido y ráfaga).

const FLURRY_COOLDOWN := 10.0

var player: Node = null
var cooldown: float = 0.0
var _body: Node3D
var _arm: Node3D
var _combo: int = 0
var _busy: float = 0.0
var _flurry_left: int = 0
var _flurry_timer: float = 0.0
var _aim := Vector3.FORWARD
var _time: float = 0.0
static var _mats: Dictionary = {}

static func _mat(c: Color) -> StandardMaterial3D:
	if not _mats.has(c):
		var m = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = c
		if c.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mats[c] = m
	return _mats[c]

static func _box(parent: Node3D, size: Vector3, pos: Vector3, c: Color, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh = BoxMesh.new()
	mesh.size = size
	var mi = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(c)
	mi.position = pos
	mi.rotation_degrees = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

# Gatito aparentemente normal, color crema con pañuelo azul
static func build_rig() -> Dictionary:
	var fur := Color(0.96, 0.84, 0.62)
	var light := Color(1.0, 0.95, 0.83)
	var shade := Color(0.83, 0.66, 0.42)
	var root = Node3D.new()
	var pivot = func(parent: Node3D, pos: Vector3) -> Node3D:
		var n = Node3D.new()
		n.position = pos
		parent.add_child(n)
		return n
	var body: Node3D = pivot.call(root, Vector3(0, 0.68, 0))
	_box(body, Vector3(0.40, 0.50, 0.28), Vector3(0, 0.20, 0), fur)
	_box(body, Vector3(0.24, 0.32, 0.03), Vector3(0, 0.14, 0.145), light)
	_box(body, Vector3(0.44, 0.09, 0.32), Vector3(0, 0.44, 0), Color(0.20, 0.38, 0.85))
	_box(body, Vector3(0.56, 0.44, 0.42), Vector3(0, 0.70, 0.02), fur)
	_box(body, Vector3(0.28, 0.15, 0.06), Vector3(0, 0.57, 0.24), light)
	_box(body, Vector3(0.08, 0.05, 0.03), Vector3(0, 0.63, 0.28), Color(0.95, 0.55, 0.55))
	var eyes: MeshInstance3D
	for side in [-1.0, 1.0]:
		eyes = _box(body, Vector3(0.10, 0.11, 0.03), Vector3(side * 0.14, 0.73, 0.235), Color(0.12, 0.10, 0.16))
		_box(body, Vector3(0.035, 0.035, 0.02), Vector3(side * 0.14 - 0.02, 0.76, 0.255), Color.WHITE)
		_box(body, Vector3(0.16, 0.18, 0.09), Vector3(side * 0.19, 0.99, 0), fur)
		_box(body, Vector3(0.08, 0.10, 0.02), Vector3(side * 0.19, 0.98, 0.05), Color(0.95, 0.65, 0.62))
		_box(body, Vector3(0.05, 0.12, 0.03), Vector3(side * 0.06, 0.88, 0.235), shade)
	var arm_l: Node3D = pivot.call(body, Vector3(-0.26, 0.40, 0))
	var arm_r: Node3D = pivot.call(body, Vector3(0.26, 0.40, 0))
	for arm in [arm_l, arm_r]:
		_box(arm, Vector3(0.12, 0.34, 0.13), Vector3(0, -0.15, 0), fur)
		_box(arm, Vector3(0.14, 0.09, 0.15), Vector3(0, -0.34, 0.01), light)
	var leg_l: Node3D = pivot.call(root, Vector3(-0.11, 0.62, 0))
	var leg_r: Node3D = pivot.call(root, Vector3(0.11, 0.62, 0))
	for leg in [leg_l, leg_r]:
		_box(leg, Vector3(0.15, 0.56, 0.17), Vector3(0, -0.28, 0), fur)
		_box(leg, Vector3(0.17, 0.09, 0.23), Vector3(0, -0.57, 0.03), light)
	var tail: Node3D = pivot.call(body, Vector3(0, -0.02, -0.14))
	_box(tail, Vector3(0.10, 0.10, 0.30), Vector3(0, 0.05, -0.14), fur, Vector3(25, 0, 0))
	_box(tail, Vector3(0.10, 0.30, 0.10), Vector3(0, 0.26, -0.30), shade)
	var cape: Node3D = pivot.call(body, Vector3(0, 0.36, -0.13))
	var cape2: Node3D = pivot.call(cape, Vector3.ZERO)
	var cape3: Node3D = pivot.call(cape2, Vector3.ZERO)
	return {"root": root, "body": body, "arm_l": arm_l, "arm_r": arm_r, "cape": cape, "cape_s2": cape2,
		"cape_s3": cape3, "leg_l": leg_l, "leg_r": leg_r, "tail": tail, "eyes": eyes}

# El stand: caballero fantasma con florete
static func build_stand() -> Dictionary:
	var silver := Color(0.75, 0.82, 0.95, 0.78)
	var blue := Color(0.25, 0.45, 1.0, 0.70)
	var gold := Color(1.0, 0.82, 0.30, 0.9)
	var root = Node3D.new()
	var body = Node3D.new()
	root.add_child(body)
	_box(body, Vector3(0.62, 0.55, 0.36), Vector3(0, 1.35, 0), silver)
	_box(body, Vector3(0.12, 0.44, 0.02), Vector3(0, 1.35, 0.19), gold)
	_box(body, Vector3(0.36, 0.25, 0.26), Vector3(0, 0.96, 0), blue)
	_box(body, Vector3(0.24, 0.24, 0.18), Vector3(0, 0.72, -0.05), Color(0.35, 0.60, 1.0, 0.45))
	_box(body, Vector3(0.12, 0.22, 0.10), Vector3(0, 0.50, -0.14), Color(0.45, 0.75, 1.0, 0.25))
	_box(body, Vector3(0.48, 0.44, 0.44), Vector3(0, 1.92, 0), silver)
	_box(body, Vector3(0.36, 0.07, 0.02), Vector3(0, 1.94, 0.23), Color(0.3, 1.0, 1.0))
	_box(body, Vector3(0.08, 0.30, 0.34), Vector3(0, 2.24, -0.06), blue)
	for side in [-1.0, 1.0]:
		_box(body, Vector3(0.13, 0.20, 0.08), Vector3(side * 0.18, 2.19, 0.06), silver)
		_box(body, Vector3(0.28, 0.18, 0.40), Vector3(side * 0.44, 1.60, 0), gold)
	_box(body, Vector3(0.15, 0.55, 0.15), Vector3(-0.46, 1.28, -0.08), silver, Vector3(35, 0, -18))
	var arm = Node3D.new()
	arm.position = Vector3(0.44, 1.48, 0)
	body.add_child(arm)
	_box(arm, Vector3(0.15, 0.15, 0.50), Vector3(0, 0, 0.24), silver)
	_box(arm, Vector3(0.26, 0.26, 0.06), Vector3(0, 0, 0.55), gold)
	_box(arm, Vector3(0.045, 0.045, 1.35), Vector3(0, 0, 1.25), Color(0.90, 1.0, 1.0))
	return {"root": root, "body": body, "arm": arm}

func _ready() -> void:
	top_level = true
	var parts := build_stand()
	_body = parts["body"]
	_arm = parts["arm"]
	add_child(parts["root"])
	global_position = player.global_position

func _aim_now() -> Vector3:
	var a: Vector3 = player._aim_world - player.global_position
	a.y = 0.0
	return a.normalized() if a.length() > 0.1 else Vector3.FORWARD

# Click izquierdo: estocada, estocada, barrido
func attack() -> void:
	if _flurry_left > 0:
		return
	_aim = _aim_now()
	_combo = (_combo + 1) % 3
	if _combo == 0:
		_sweep(3)
	else:
		_stab(2, 0.0)

# Especial: lluvia de estocadas y barrido final
func flurry() -> void:
	if cooldown > 0.0 or _flurry_left > 0:
		return
	cooldown = FLURRY_COOLDOWN
	_flurry_left = 10
	_flurry_timer = 0.0

func _hit(radius: float, min_dot: float, side: float, damage: int) -> void:
	var bonus := 2 if player.mage_force_time > 0.0 else 0
	bonus += maxi(player.bullet_damage - 1, 0)
	for e in get_tree().get_nodes_in_group("enemies"):
		var to: Vector3 = e.global_position - player.global_position
		to.y = 0.0
		var d := to.length()
		if d > radius or not e.has_method("take_damage"):
			continue
		if d > 1.0 and (_aim.dot(to / d) < min_dot or (to - _aim * _aim.dot(to)).length() > side):
			continue
		e.take_damage(damage + bonus)
	get_tree().call_group("box_manager", "hit_boxes", player.global_position, _aim, radius, min_dot, side)

func _stab(damage: int, offset: float) -> void:
	_busy = 0.22
	var side := Vector3(_aim.z, 0, -_aim.x)
	global_position = player.global_position + _aim * 0.9 + side * (offset - 0.44)
	rotation.y = atan2(_aim.x, _aim.z)
	_arm.rotation = Vector3.ZERO
	_arm.position.z = -0.45
	create_tween().tween_property(_arm, "position:z", 0.75, 0.07).set_ease(Tween.EASE_OUT)
	_streak(player.global_position + side * offset, _aim, 4.5)
	_hit(4.5, 0.6, 0.9, damage)
	SoundManager.play_hit()

func _sweep(damage: int) -> void:
	_busy = 0.34
	global_position = player.global_position + _aim * 0.8
	rotation.y = atan2(_aim.x, _aim.z)
	_arm.position.z = 0.1
	_arm.rotation.y = 1.7
	create_tween().tween_property(_arm, "rotation:y", -1.7, 0.16).set_trans(Tween.TRANS_QUAD)
	for i in 9:
		var dir := _aim.rotated(Vector3.UP, lerpf(1.7, -1.7, i / 8.0))
		_streak(player.global_position + dir * 2.2, dir.rotated(Vector3.UP, -PI / 2.0), 0.9, i * 0.015)
	_hit(3.8, -0.15, 10.0, damage)
	SoundManager.play_laser()

# Destello de la hoja
func _streak(from: Vector3, dir: Vector3, length: float, delay: float = 0.0) -> void:
	var line := _box(get_tree().current_scene, Vector3(0.09, 0.09, length), Vector3.ZERO, Color(0.75, 0.95, 1.0))
	line.global_position = from + dir * length * 0.5 + Vector3(0, 0.9, 0)
	line.rotation.y = atan2(dir.x, dir.z)
	line.visible = delay == 0.0
	var tw := line.create_tween()
	tw.tween_interval(delay)
	tw.tween_callback(line.show)
	tw.tween_property(line, "scale", Vector3(0.05, 0.05, 1.15), 0.14)
	tw.tween_callback(line.queue_free)

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	_time += delta
	cooldown = maxf(0.0, cooldown - delta)
	_busy = maxf(0.0, _busy - delta)
	if _flurry_left > 0:
		_flurry_timer -= delta
		if _flurry_timer <= 0.0:
			_flurry_timer = 0.11
			_flurry_left -= 1
			_aim = _aim_now()
			if _flurry_left == 0:
				_sweep(4)
			else:
				_stab(1, randf_range(-0.7, 0.7))
		return
	if _busy > 0.0:
		return
	# flota detrás del gatito, mirando a donde apuntas
	var a := _aim_now()
	var home: Vector3 = player.global_position - a * 0.8 + Vector3(a.z, 0, -a.x) * -0.5
	home.y += 0.12 + sin(_time * 2.5) * 0.09
	global_position = global_position.lerp(home, minf(1.0, delta * 10.0))
	rotation.y = lerp_angle(rotation.y, atan2(a.x, a.z), minf(1.0, delta * 8.0))
	_arm.position.z = lerpf(_arm.position.z, 0.0, minf(1.0, delta * 8.0))
	_arm.rotation = _arm.rotation.lerp(Vector3(-0.9, 0, 0), minf(1.0, delta * 8.0))
