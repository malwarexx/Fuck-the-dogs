extends Node3D
# Catknight: gatito clarito y su stand de esgrima (estocadas, barrido y ráfaga).

const FLURRY_COOLDOWN := 10.0
const FLURRY_STABS := 16
const CINE_TIME := 1.9

var player: Node = null
var cooldown: float = 0.0
var _body: Node3D
var _arm: Node3D
var _shards: Node3D
var _pool: Dictionary = {}
var _combo: int = 0
var _busy: float = 0.0
var _flurry_left: int = 0
var _flurry_timer: float = 0.0
var _aim := Vector3.FORWARD
var _time: float = 0.0
var _cine: float = -1.0   # tiempo de la animación; -1 = sin animación
var _origin := Vector3.ZERO   # desde dónde golpea el stand
var _ghosts: Array = []
var _ghost_next := 0
var _root_node: Node3D
var _blocking := false
var _parry_window := 0.0
var _parry_anim := 0.0
var _cam_from: Transform3D
var _cam_to: Transform3D
var _bars: CanvasLayer
var _old_yaw: float = 0.0
var _hidden: Array = []
var _letter_timer: float = 0.0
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

# Cubo low poly: cada cara con su propio tono (luz falsa)
static func _solid(parent: Node3D, size: Vector3, pos: Vector3, c: Color, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var key := "s%s%s" % [size, c]
	if not _mats.has(key):
		var bm := BoxMesh.new()
		bm.size = size
		var a := bm.get_mesh_arrays()
		var colors := PackedColorArray()
		for n in a[Mesh.ARRAY_NORMAL]:
			var light := clampf(0.82 + n.y * 0.22 + n.x * 0.10 + n.z * 0.12, 0.55, 1.08)
			colors.append(Color(c.r * light, c.g * light, c.b * light))
		a[Mesh.ARRAY_COLOR] = colors
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		_mats[key] = mesh
	if not _mats.has("fur"):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.vertex_color_use_as_albedo = true
		# textura pixel art: trama de tela/pelaje con motas y costuras
		var img := Image.create(16, 16, false, Image.FORMAT_RGB8)
		for x in 16:
			for y in 16:
				var v := 0.90 + 0.10 * float((x * 7 + y * 13 + x * y) % 5) / 4.0
				if (x + y * 2) % 8 == 0: v = 0.74
				if y % 8 == 7 and x % 4 < 2: v = 0.62
				if (x * 5 + y * 3) % 23 == 0: v = 1.0
				img.set_pixel(x, y, Color(v, v, v))
		m.albedo_texture = ImageTexture.create_from_image(img)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * 3.0
		_mats["fur"] = m
	var mi := MeshInstance3D.new()
	mi.mesh = _mats[key]
	mi.material_override = _mats["fur"]
	mi.position = pos
	mi.rotation_degrees = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

# Une los cubos hijos de un nodo en una sola malla (menos dibujados)
static func _merge(node: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var found := false
	for child in node.get_children():
		if child is MeshInstance3D:
			st.append_from(child.mesh, 0, child.transform)
			node.remove_child(child)
			child.free()
			found = true
	if found:
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = _mats["fur"]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(mi)

static func _ear(parent: Node3D, side: float, c: Color, size: Vector3, pos: Vector3) -> void:
	var mesh := PrismMesh.new()
	mesh.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(c)
	mi.position = pos
	mi.rotation_degrees = Vector3(0, 0, -side * 56.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

# Gatito crema cabezón: orejas enormes, ojos grandes y hocico blanco
static func build_rig() -> Dictionary:
	var fur := Color(0.88, 0.72, 0.50)
	var light := Color(0.97, 0.90, 0.78)
	var stripe := Color(0.72, 0.52, 0.32)
	var root = Node3D.new()
	var pivot = func(parent: Node3D, pos: Vector3) -> Node3D:
		var n = Node3D.new()
		n.position = pos
		parent.add_child(n)
		return n
	var body: Node3D = pivot.call(root, Vector3(0, 0.68, 0))
	_solid(body, Vector3(0.40, 0.58, 0.30), Vector3(0, 0.15, 0), fur)
	_solid(body, Vector3(0.24, 0.40, 0.03), Vector3(0, 0.12, 0.16), light)
	var neck: Node3D = pivot.call(body, Vector3(0, 0.46, 0))
	var head_n: Node3D = pivot.call(neck, Vector3(0, -0.46, 0))
	_solid(head_n, Vector3(0.68, 0.52, 0.46), Vector3(0, 0.71, 0.01), fur)
	_solid(head_n, Vector3(0.68, 0.14, 0.02), Vector3(0, 0.52, 0.245), light)
	for x in [-0.22, 0.0, 0.22]:
		_solid(head_n, Vector3(0.07, 0.13, 0.02), Vector3(x, 0.90, 0.245), stripe)
	for side in [-1.0, 1.0]:
		_solid(head_n, Vector3(0.14, 0.11, 0.08), Vector3(side * 0.07, 0.585, 0.265), Color(1.0, 0.97, 0.90))
	_box(head_n, Vector3(0.065, 0.04, 0.03), Vector3(0, 0.625, 0.305), Color(0.83, 0.50, 0.47))
	_box(head_n, Vector3(0.012, 0.05, 0.02), Vector3(0, 0.585, 0.30), Color(0.45, 0.30, 0.22))
	var eyes: MeshInstance3D
	var eyes_n: Node3D = pivot.call(head_n, Vector3(0, 0.715, 0))
	eyes_n.name = "EyesN"
	var ears: Array[Node3D] = []
	for side in [-1.0, 1.0]:
		var x: float = side * 0.155
		_solid(eyes_n, Vector3(0.17, 0.17, 0.04), Vector3(x, 0.0, 0.245), Color(0.30, 0.36, 0.30))
		eyes = _solid(eyes_n, Vector3(0.13, 0.14, 0.04), Vector3(x, 0.0, 0.26), Color(0.05, 0.06, 0.08))
		_box(eyes_n, Vector3(0.036, 0.036, 0.01), Vector3(x - 0.026, 0.033, 0.285), Color.WHITE)
		_box(eyes_n, Vector3(0.017, 0.017, 0.01), Vector3(x + 0.028, -0.025, 0.285), Color(0.75, 0.85, 0.9))
		var ear: Node3D = pivot.call(head_n, Vector3(side * 0.27, 0.86, 0))
		ears.append(ear)
		_ear(ear, side, fur, Vector3(0.42, 0.46, 0.09), Vector3(side * 0.13, 0.06, -0.01))
		_ear(ear, side, Color(0.56, 0.48, 0.46), Vector3(0.28, 0.33, 0.02), Vector3(side * 0.125, 0.055, 0.042))
	# gorrita blanca con visera
	var white := Color(0.97, 0.97, 1.0)
	_solid(head_n, Vector3(0.48, 0.15, 0.40), Vector3(0, 1.04, 0.0), white)
	_solid(head_n, Vector3(0.36, 0.07, 0.30), Vector3(0, 1.14, -0.01), white)
	_solid(head_n, Vector3(0.44, 0.035, 0.20), Vector3(0, 0.985, 0.28), white)
	_solid(head_n, Vector3(0.49, 0.035, 0.41), Vector3(0, 0.985, 0.0), Color(0.72, 0.74, 0.82))
	var gold := Color(1.0, 0.76, 0.22)
	var gem := Color(0.45, 0.95, 1.0)
	_solid(body, Vector3(0.44, 0.07, 0.34), Vector3(0, 0.43, 0), gold)
	_solid(body, Vector3(0.10, 0.10, 0.04), Vector3(0, 0.39, 0.19), gem, Vector3(0, 0, 45))
	_solid(head_n, Vector3(0.11, 0.09, 0.02), Vector3(0, 1.04, 0.205), gold)
	_solid(head_n, Vector3(0.04, 0.04, 0.02), Vector3(0, 1.04, 0.22), gem)
	for side in [-1.0, 1.0]:
		_solid(head_n, Vector3(0.09, 0.05, 0.015), Vector3(side * 0.27, 0.60, 0.25), Color(0.94, 0.58, 0.55))
		for row in [-1.0, 1.0]:
			_solid(head_n, Vector3(0.24, 0.012, 0.012), Vector3(side * 0.34, 0.575 + row * 0.028, 0.28), Color.WHITE, Vector3(0, 0, side * row * 9.0))
	# detalles: manchas, cinturón con hebilla, bufanda y ribete de la gorra
	for side in [-1.0, 1.0]:
		for k in 3:
			_solid(head_n, Vector3(0.02, 0.05, 0.16 - k * 0.03), Vector3(side * 0.345, 0.80 - k * 0.09, 0.02), stripe)
			_solid(body, Vector3(0.015, 0.045, 0.18), Vector3(side * 0.205, 0.28 - k * 0.12, -0.02), stripe)
	_solid(body, Vector3(0.43, 0.09, 0.33), Vector3(0, -0.07, 0), Color(0.36, 0.20, 0.12))
	_solid(body, Vector3(0.11, 0.11, 0.03), Vector3(0, -0.07, 0.175), gold)
	_solid(body, Vector3(0.50, 0.09, 0.38), Vector3(0, 0.49, 0), Color(0.55, 0.16, 0.75))
	_solid(body, Vector3(0.09, 0.24, 0.03), Vector3(0.12, 0.34, 0.20), Color(0.55, 0.16, 0.75), Vector3(0, 0, 10))
	_solid(head_n, Vector3(0.49, 0.03, 0.42), Vector3(0, 1.02, 0.0), Color(0.15, 0.85, 0.90))
	var arm_l: Node3D = pivot.call(body, Vector3(-0.24, 0.34, 0))
	var arm_r: Node3D = pivot.call(body, Vector3(0.24, 0.34, 0))
	for arm in [arm_l, arm_r]:
		_solid(arm, Vector3(0.13, 0.36, 0.14), Vector3(0, -0.16, 0), fur)
		_solid(arm, Vector3(0.15, 0.11, 0.17), Vector3(0, -0.37, 0.01), light)
		_solid(arm, Vector3(0.16, 0.09, 0.17), Vector3(0, -0.28, 0), Color(0.20, 0.45, 0.95))
	var leg_l: Node3D = pivot.call(root, Vector3(-0.11, 0.62, 0))
	var leg_r: Node3D = pivot.call(root, Vector3(0.11, 0.62, 0))
	for leg in [leg_l, leg_r]:
		_solid(leg, Vector3(0.18, 0.54, 0.20), Vector3(0, -0.27, 0), fur)
		_solid(leg, Vector3(0.20, 0.11, 0.27), Vector3(0, -0.57, 0.04), light)
		_solid(leg, Vector3(0.205, 0.14, 0.23), Vector3(0, -0.46, 0.01), Color(0.36, 0.20, 0.12))
	var tail: Node3D = pivot.call(body, Vector3(0, -0.02, -0.14))
	_box(tail, Vector3(0.09, 0.09, 0.30), Vector3(0, 0.05, -0.14), fur, Vector3(25, 0, 0))
	_box(tail, Vector3(0.09, 0.28, 0.09), Vector3(0, 0.25, -0.29), stripe)
	var cape: Node3D = pivot.call(body, Vector3(0, 0.36, -0.13))
	var cape2: Node3D = pivot.call(cape, Vector3.ZERO)
	var cape3: Node3D = pivot.call(cape2, Vector3.ZERO)
	var red := Color(0.72, 0.10, 0.20)
	_solid(cape, Vector3(0.48, 0.30, 0.04), Vector3(0, -0.08, -0.06), red, Vector3(10, 0, 0))
	_solid(cape2, Vector3(0.54, 0.28, 0.04), Vector3(0, -0.33, -0.12), red, Vector3(14, 0, 0))
	_solid(cape3, Vector3(0.60, 0.10, 0.045), Vector3(0, -0.50, -0.17), Color(1.0, 0.76, 0.22), Vector3(14, 0, 0))
	return {"root": root, "body": body, "head": head_n, "arm_l": arm_l, "arm_r": arm_r, "cape": cape, "cape_s2": cape2,
		"cape_s3": cape3, "leg_l": leg_l, "leg_r": leg_r, "tail": tail, "eyes": eyes, "neck": neck, "eyes_n": eyes_n, "ears": ears}

# El stand: coloso de obsidiana con cuernos, capa rasgada y mandoble de cristal
static func build_stand() -> Dictionary:
	var armor := Color(0.22, 0.24, 0.42)
	var plate := Color(0.72, 0.78, 0.95)
	var gold := Color(1.0, 0.76, 0.22)
	var cyan := Color(0.20, 1.0, 0.95)
	var cloth := Color(0.70, 0.10, 0.55)
	var root = Node3D.new()
	var body = Node3D.new()
	body.scale = Vector3.ONE * 1.1
	root.add_child(body)
	# torso en V: pecho y hombros marcados, cintura delgada
	for side in [-1.0, 1.0]:
		_solid(body, Vector3(0.24, 0.22, 0.28), Vector3(side * 0.13, 1.68, 0.01), plate, Vector3(0, 0, side * 8))
		for k in 3:
			_solid(body, Vector3(0.09, 0.07, 0.05), Vector3(side * 0.055, 1.46 - k * 0.09, 0.10), plate)
		_solid(body, Vector3(0.24, 0.17, 0.27), Vector3(side * 0.37, 1.76, 0), plate, Vector3(0, 0, -side * 18))
		_solid(body, Vector3(0.26, 0.04, 0.29), Vector3(side * 0.38, 1.66, 0), gold, Vector3(0, 0, -side * 18))
		_solid(body, Vector3(0.17, 0.42, 0.19), Vector3(side * 0.13, 0.87, 0), armor, Vector3(0, 0, side * 5))
		_solid(body, Vector3(0.11, 0.10, 0.06), Vector3(side * 0.15, 0.65, 0.10), gold)
		_solid(body, Vector3(0.14, 0.44, 0.16), Vector3(side * 0.17, 0.43, 0), plate, Vector3(0, 0, side * 4))
		_solid(body, Vector3(0.16, 0.12, 0.28), Vector3(side * 0.19, 0.17, 0.05), armor)
	_solid(body, Vector3(0.28, 0.36, 0.20), Vector3(0, 1.38, 0), armor)
	_solid(body, Vector3(0.33, 0.09, 0.24), Vector3(0, 1.14, 0), gold)
	_solid(body, Vector3(0.10, 0.10, 0.04), Vector3(0, 1.70, 0.17), cyan, Vector3(0, 0, 45))
	# yelmo con visera y penacho
	_solid(body, Vector3(0.26, 0.30, 0.27), Vector3(0, 2.05, 0), plate)
	_solid(body, Vector3(0.22, 0.045, 0.02), Vector3(0, 2.08, 0.14), cyan)
	_solid(body, Vector3(0.03, 0.13, 0.02), Vector3(0, 1.98, 0.14), armor)
	_solid(body, Vector3(0.05, 0.07, 0.29), Vector3(0, 2.23, 0), gold)
	for k in 5:
		_solid(body, Vector3(0.07, 0.17 - k * 0.015, 0.13), Vector3(0, 2.34 - k * k * 0.018, -0.03 - k * 0.11), cloth, Vector3(-k * 14, 0, 0))
	for k in 3:   # capa corta
		_solid(body, Vector3(0.48 + k * 0.08, 0.28, 0.035), Vector3(0, 1.60 - k * 0.27, -0.20 - k * 0.07), cloth, Vector3(14, 0, 0))
	# brazo libre atrás, en guardia de esgrima
	_solid(body, Vector3(0.15, 0.34, 0.16), Vector3(-0.48, 1.60, -0.03), armor, Vector3(0, 0, -45))
	_solid(body, Vector3(0.12, 0.34, 0.13), Vector3(-0.62, 1.68, -0.03), plate, Vector3(0, 0, 40))
	_merge(body)
	var shards = Node3D.new()   # llamitas del aura, giran
	shards.position = Vector3(0, 1.25, 0)
	body.add_child(shards)
	for i in 10:
		var ang := i * TAU / 10.0
		_solid(shards, Vector3(0.035, 0.22 + (i % 3) * 0.09, 0.035), Vector3(cos(ang) * 0.70, (i % 4) * 0.30 - 0.55, sin(ang) * 0.55), cyan if i % 2 == 0 else Color(0.85, 0.35, 1.0))
	_merge(shards)
	for a in [[0.62, Color(0.45, 0.20, 1.0, 0.16)], [0.80, Color(0.10, 0.90, 1.0, 0.08)]]:
		var cyl := CylinderMesh.new()
		cyl.bottom_radius = a[0]
		cyl.top_radius = a[0] * 0.35
		cyl.height = 2.6
		cyl.radial_segments = 10
		cyl.rings = 1
		cyl.cap_top = false
		cyl.cap_bottom = false
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = a[1]
		var aura := MeshInstance3D.new()
		aura.mesh = cyl
		aura.material_override = m
		aura.position.y = 1.35
		body.add_child(aura)
	var arm = Node3D.new()   # florete fino con cazoleta
	arm.position = Vector3(0.44, 1.64, 0)
	body.add_child(arm)
	_solid(arm, Vector3(0.16, 0.16, 0.30), Vector3(0, 0, 0.14), armor)
	_solid(arm, Vector3(0.12, 0.12, 0.30), Vector3(0, 0, 0.42), plate)
	for k in 3:
		_solid(arm, Vector3(0.26 - k * 0.06, 0.26 - k * 0.06, 0.04), Vector3(0, 0, 0.62 + k * 0.04), gold, Vector3(0, 0, 45))
	_solid(arm, Vector3(0.035, 0.22, 0.035), Vector3(0, -0.07, 0.58), gold)
	_solid(arm, Vector3(0.035, 0.045, 1.90), Vector3(0, 0, 1.67), Color(0.90, 0.95, 1.0))
	_solid(arm, Vector3(0.012, 0.055, 1.70), Vector3(0, 0, 1.57), cyan)
	_solid(arm, Vector3(0.022, 0.025, 0.16), Vector3(0, 0, 2.68), Color.WHITE)
	_merge(arm)
	return {"root": root, "body": body, "arm": arm, "shards": shards}

func _ready() -> void:
	top_level = true
	var parts := build_stand()
	_body = parts["body"]
	_arm = parts["arm"]
	_shards = parts["shards"]
	_root_node = parts["root"]
	add_child(parts["root"])
	_prewarm()
	_preparar_cuello()
	global_position = player.global_position

# El gato del creador no trae cuello: se lo ponemos entre el cuerpo y la cabeza
func _preparar_cuello() -> void:
	var rig: Dictionary = player._cat_rig
	if rig.has("neck"):
		return
	var body: Node3D = rig["body"]
	var head: Node3D = rig["head"]
	var neck := Node3D.new()
	neck.position = Vector3(0, 0.46, 0)
	body.add_child(neck)
	body.remove_child(head)
	neck.add_child(head)
	head.position -= neck.position
	rig["neck"] = neck

func _aim_now() -> Vector3:
	var a: Vector3 = player._aim_world - player.global_position
	a.y = 0.0
	return a.normalized() if a.length() > 0.1 else Vector3.FORWARD

# Click izquierdo: estocada, estocada, barrido
func attack() -> void:
	if _flurry_left > 0 or _cine >= 0.0 or _blocking:
		return
	_aim = _aim_now()
	_origin = player.global_position
	_combo = (_combo + 1) % 3
	if _combo == 0:
		_sweep(3)
	else:
		_stab(2, 0.0)

# Especial: lluvia de estocadas y barrido final
func flurry() -> void:
	if cooldown > 0.0 or _flurry_left > 0 or _cine >= 0.0:
		return
	cooldown = 7.0 if player.perks.has("knight_reflex") else FLURRY_COOLDOWN
	_start_cinematic()

func _hit(radius: float, min_dot: float, side: float, damage: int) -> void:
	var bonus := maxi(player.bullet_damage - 1, 0)
	for e in get_tree().get_nodes_in_group("enemies"):
		var to: Vector3 = e.global_position - _origin
		to.y = 0.0
		var d := to.length()
		if d > radius or not e.has_method("take_damage"):
			continue
		if d > 1.0 and (_aim.dot(to / d) < min_dot or (to - _aim * _aim.dot(to)).length() > side):
			continue
		_spark(e.global_position)
		var out_dmg := damage + bonus
		if player.has_method("class_dmg"):
			out_dmg = player.class_dmg(out_dmg)
		if "crit_chance" in player and player.crit_chance > 0.0 and randf() < player.crit_chance:
			out_dmg *= 2
		e.take_damage(out_dmg)
	get_tree().call_group("box_manager", "hit_boxes", _origin, _aim, radius, min_dot, side)

func _stab(damage: int, offset: float) -> void:
	_busy = 0.22
	var side := Vector3(_aim.z, 0, -_aim.x)
	var before := global_position
	var seeking := _origin.distance_to(player.global_position) > 0.1
	global_position = (_origin if seeking else player.global_position + _aim * 1.7) + side * (offset - 0.48)
	rotation.y = atan2(_aim.x, _aim.z)
	_arm.rotation = Vector3.ZERO
	_arm.position.z = -0.45
	create_tween().tween_property(_arm, "position:z", 0.75, 0.07).set_ease(Tween.EASE_OUT)
	_thrust_fx(_origin + side * offset + _aim * 0.6)
	_blur_fx(_origin + side * offset + _aim * 0.3)
	_ghost(before.lerp(global_position, 0.55), 0.45)
	_ghost(global_position - _aim * 0.55, 0.3)
	var reach := 6.0
	if player.perks.has("knight_lance"): reach += 1.5
	if player.perks.has("melee_cleave"): reach *= 1.22
	_hit(reach, 0.6, 1.2, damage + (1 if player.perks.has("melee_cleave") else 0))
	SoundManager.play_hit()

func _sweep(damage: int) -> void:
	_busy = 0.34
	var seeking := _origin.distance_to(player.global_position) > 0.1
	global_position = _origin if seeking else player.global_position + _aim * 1.6
	rotation.y = atan2(_aim.x, _aim.z)
	_arm.position.z = 0.1
	_arm.rotation.y = 1.7
	create_tween().tween_property(_arm, "rotation:y", -1.7, 0.16).set_trans(Tween.TRANS_QUAD)
	_sweep_arc(Color(0.80, 0.93, 1.0))
	for i in 2:   # el stand deja su rastro al barrer
		_arm.rotation.y = 0.9 - i * 1.1
		_ghost(global_position, 0.35)
	_arm.rotation.y = 1.7
	var reach := 5.4
	if player.perks.has("knight_lance"): reach += 1.2
	if player.perks.has("melee_cleave"): reach *= 1.22
	var sw_bonus := (1 if player.perks.has("melee_cleave") else 0) + (2 if player.perks.has("knight_royal_guard") else 0)
	_hit(reach, -0.15, 10.0, damage + sw_bonus)
	SoundManager.play_laser()

# En la ráfaga el stand salta hacia el enemigo más cercano (hasta 14 de distancia)
func _seek() -> void:
	var best: Node3D = null
	var reach := 14.0
	for e in get_tree().get_nodes_in_group("enemies"):
		if not e.has_method("take_damage") or ("hp" in e and e.hp <= 0):
			continue
		var d: float = e.global_position.distance_to(player.global_position)
		if d < reach:
			reach = d
			best = e
	_origin = player.global_position
	_aim = _aim_now()
	if best != null:
		var to: Vector3 = best.global_position - player.global_position
		to.y = 0.0
		if to.length() > 0.5:
			_aim = to.normalized()
			_origin = player.global_position + _aim * maxf(0.0, to.length() - 1.9)

# ---- Bloqueo y parry con la espada de esgrima ----
func _update_block(delta: float) -> void:
	var held: bool = Controls.is_focus() and not player.is_cinematic_frozen
	if held and not _blocking:
		_parry_window = 0.30
	_blocking = held
	_parry_window = maxf(0.0, _parry_window - delta)
	_parry_anim = maxf(0.0, _parry_anim - delta)
	if _blocking and _parry_anim <= 0.0:   # guardia: el stand se pone delante
		var a := _aim_now()
		global_position = global_position.lerp(player.global_position + a * 1.2, minf(1.0, delta * 18.0))
		rotation.y = atan2(a.x, a.z)
		_arm.position = Vector3(_arm.position.x, _arm.position.y, -0.2)
		_arm.rotation = Vector3(-1.15, -0.75, 0)

func _deflect(from_dir: Vector3) -> void:
	_parry_anim = 0.24
	_parry_window = maxf(_parry_window, 0.08)   # varias balas seguidas
	_origin = player.global_position
	_aim = from_dir
	global_position = player.global_position + from_dir * 1.0
	rotation.y = atan2(from_dir.x, from_dir.z)
	_arm.position.z = 0.15
	_arm.rotation = Vector3(-0.3, 1.5, 0)
	var tw := create_tween()
	tw.tween_property(_arm, "rotation", Vector3(-0.1, -1.4, 0), 0.12).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_spark(player.global_position + from_dir * 1.3)
	_thrust_fx(player.global_position + from_dir * 0.8)

# Devuelve el daño que sí entra
func try_block(damage: int, bullet_dir: Vector3) -> int:
	if not _blocking or _cine >= 0.0:
		return damage
	var from := -bullet_dir
	from.y = 0.0
	from = from.normalized() if from.length_squared() > 0.01 else _aim_now()
	if _aim_now().dot(from) < -0.2:   # por la espalda no se puede
		return damage
	if _parry_window > 0.0:
		_deflect(from)
		player.reflect_to_nearest(player.global_position + from, from, 4 + maxi(player.bullet_damage - 1, 0))
		SoundManager.play_upgrade()
	else:
		_spark(player.global_position + from * 1.2)
		SoundManager.play_hit()
	return 0

# Parry a golpes cuerpo a cuerpo: solo en el instante justo
func try_melee(attacker: Node) -> bool:
	if not _blocking or _parry_window <= 0.0 or not attacker is Node3D:
		return false
	var from: Vector3 = attacker.global_position - player.global_position
	from.y = 0.0
	_deflect(from.normalized())
	return true

# ---- Efectos pixel art estilo Minecraft ----
static var _sweep_tex: Texture2D = null
static var _pix: Dictionary = {}

static func _pixel_tex(rows: Array) -> ImageTexture:
	var img := Image.create_empty(String(rows[0]).length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if row[x] == "#":
				img.set_pixel(x, y, Color.WHITE)
			elif row[x] == "g":
				img.set_pixel(x, y, Color(0.45, 0.72, 1.0))
	return ImageTexture.create_from_image(img)

func _quad(tex: Texture2D, size: Vector2, frames: int = 1) -> MeshInstance3D:
	var mesh := QuadMesh.new()
	mesh.size = size
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.albedo_texture = tex
	m.uv1_scale = Vector3(1.0 / frames, 1, 1)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

static func _make_pix() -> void:
	if _pix.has("go"):
		return
	_pix["thrust"] = _pixel_tex([
		"..........gggg..........",
		"....ggggggg####gg.......",
		"gggg###############gg...",
		"########################",
		"gggg###############gg...",
		"....ggggggg####gg.......",
		"..........gggg..........",
	])
	_pix["spark"] = _pixel_tex([
		"....#....", ".g..#..g.", "..g.#.g..", "...g#g...", "####.####",
		"...g#g...", "..g.#.g..", ".g..#..g.", "....#....",
	])
	var art := [
		"..........#..#", "...........#..#", ".##########", ".##########",
		"........###", "........###", "........###", "........###", "........###",
		"###########", "###########",
	]
	var img := Image.create_empty(17, art.size() + 2, false, Image.FORMAT_RGBA8)
	for pass_n in 2:
		for y in art.size():
			var row: String = String(art[y]).rpad(15, ".")
			for x in 15:
				if row[x] != "#":
					continue
				if pass_n == 0:
					img.fill_rect(Rect2i(x, y, 3, 3), Color.BLACK)
				else:
					img.set_pixel(x + 1, y + 1, Color.WHITE)
	_pix["go"] = ImageTexture.create_from_image(img)

# Cada efecto se crea una sola vez y luego se reutiliza
func _fx(kind: String) -> Node3D:
	var entry: Dictionary = _pool[kind]
	entry.next = (entry.next + 1) % entry.nodes.size()
	var holder: Node3D = entry.nodes[entry.next]
	if holder.has_meta("tween"):
		var old: Tween = holder.get_meta("tween")
		old.kill()
	holder.visible = true
	holder.scale = Vector3.ONE
	var q: MeshInstance3D = holder.get_child(0)
	q.material_override.albedo_color = Color.WHITE
	return holder

func _make_pool(kind: String, amount: int, tex: Texture2D, size: Vector2, frames: int = 1) -> void:
	var nodes: Array[Node3D] = []
	for i in amount:
		var holder := Node3D.new()
		holder.top_level = true
		holder.visible = false
		holder.add_child(_quad(tex, size, frames))
		add_child(holder)
		nodes.append(holder)
	_pool[kind] = {"nodes": nodes, "next": 0}

func _end(holder: Node3D, tw: Tween) -> void:
	holder.set_meta("tween", tw)
	tw.tween_callback(holder.hide)

# Siluetas translúcidas que quedan atrás al moverse (se crean una sola vez)
func _make_ghosts() -> void:
	for i in 4:
		var parts := build_stand()
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.albedo_color = Color(0.30, 0.60, 1.0, 0.0)
		for mi in parts["root"].find_children("*", "MeshInstance3D", true, false):
			mi.material_override = mat
		var holder := Node3D.new()
		holder.top_level = true
		holder.visible = false
		holder.add_child(parts["root"])
		add_child(holder)
		_ghosts.append({"node": holder, "arm": parts["arm"], "mat": mat, "tween": null})

func _ghost(at: Vector3, alpha: float) -> void:
	if preload("res://scripts/sweep_tier.gd").Tier.tier(player.weapon_level()) == 0:
		return
	var g: Dictionary = _ghosts[_ghost_next]
	_ghost_next = (_ghost_next + 1) % _ghosts.size()
	if g.tween != null:
		g.tween.kill()
	g.node.global_position = at
	g.node.rotation.y = rotation.y
	g.arm.position = _arm.position
	g.arm.rotation = _arm.rotation
	g.node.visible = true
	g.mat.albedo_color.a = alpha
	var tw := create_tween()
	tw.tween_property(g.mat, "albedo_color:a", 0.0, 0.2)
	tw.tween_callback(g.node.hide)
	g.tween = tw

# Estela difuminada a lo largo de la estocada
func _blur_fx(from: Vector3) -> void:
	if preload("res://scripts/sweep_tier.gd").Tier.tier(player.weapon_level()) == 0:
		return
	for i in 2:
		var holder := _fx("blur")
		var side := Vector3(_aim.z, 0, -_aim.x) * randf_range(-0.25, 0.25)
		holder.global_position = from + side + Vector3(0, 0.9 + i * 0.18, 0)
		holder.rotation.y = atan2(_aim.x, _aim.z) - PI / 2.0
		holder.scale = Vector3(0.4, 1.0, 1.0 - i * 0.45)
		var mat: StandardMaterial3D = holder.get_child(0).material_override
		mat.albedo_color = Color(0.45, 0.75, 1.0, 0.8) if i == 0 else Color(1, 1, 1, 0.9)
		var tw := holder.create_tween()
		tw.tween_property(holder, "scale:x", 1.35, 0.14).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.2)
		_end(holder, tw)

static func _soft_tex() -> ImageTexture:
	var img := Image.create_empty(64, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		for x in 64:
			var across := 1.0 - absf(y - 7.5) / 8.0
			var along := smoothstep(0.0, 0.75, x / 63.0) * (1.0 - smoothstep(0.88, 1.0, x / 63.0))
			img.set_pixel(x, y, Color(1, 1, 1, across * across * along))
	return ImageTexture.create_from_image(img)

func _prewarm() -> void:
	_make_ghosts()
	_make_pool("blur", 8, _soft_tex(), Vector2(5.6, 1.1))
	for holder in _pool["blur"].nodes:
		var q: MeshInstance3D = holder.get_child(0)
		q.rotation_degrees.x = -90.0
		q.position.x = 2.8
		q.material_override.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		q.material_override.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	if _sweep_tex == null:
		_sweep_tex = player._dia_make_sweep_texture()
	_make_pix()
	_make_pool("sweep", 2, _sweep_tex, Vector2(10, 10), 8)
	_make_pool("thrust", 6, _pix["thrust"], Vector2(5.4, 1.0))
	_make_pool("spark", 12, _pix["spark"], Vector2(1.1, 1.1))
	_make_pool("go", 16, _pix["go"], Vector2(1.0, 0.77))
	for holder in _pool["thrust"].nodes:
		var q: MeshInstance3D = holder.get_child(0)
		q.rotation_degrees.x = -90.0
		q.position.x = 2.7
	for holder in _pool["sweep"].nodes:
		var q: MeshInstance3D = holder.get_child(0)
		q.rotation_degrees.x = 90.0
		q.position.z = 3.6
	for kind in ["spark", "go"]:
		for holder in _pool[kind].nodes:
			var mat: StandardMaterial3D = holder.get_child(0).material_override
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			mat.billboard_keep_scale = true
			mat.no_depth_test = kind == "go"
	# dibujar cada tipo casi invisible al empezar para compilar sus shaders
	var warm: Array[Node3D] = []
	for kind in _pool:
		var holder: Node3D = _pool[kind].nodes[0]
		holder.global_position = player.global_position + Vector3(0, 0.5, 0)
		holder.get_child(0).material_override.albedo_color = Color(1, 1, 1, 0.01)
		holder.visible = true
		warm.append(holder)
	for i in 4:
		await get_tree().process_frame
	for holder in warm:
		holder.visible = false

# Barrido de 8 cuadros acostado frente al gatito (mismo arte que el de Diamond)
func _sweep_arc(tint: Color) -> void:
	var holder := _fx("sweep")
	holder.global_position = _origin + Vector3(0, 1.0, 0)
	holder.rotation.y = atan2(_aim.x, _aim.z)
	var mat: StandardMaterial3D = holder.get_child(0).material_override
	mat.albedo_color = tint
	var st := preload("res://scripts/sweep_tier.gd")
	var nv: int = st.Tier.tier(player.weapon_level())
	var q: MeshInstance3D = holder.get_child(0)
	mat.albedo_texture = _sweep_tex if nv == 1 else st.textura("knight", nv)
	q.position.z = 3.6 if nv == 1 else 0.0
	q.scale = Vector3.ONE if nv == 1 else Vector3.ONE * (5.4 / 0.49 / 10.0)
	if nv != 1:
		mat.albedo_color = Color.WHITE
	if nv == 2:
		st.imponente(get_parent(), holder.global_position, holder.rotation.y, "knight", 5.4)
	var tw := holder.create_tween()
	tw.tween_method(func(t: float): mat.uv1_offset.x = mini(int(t), 7) / 8.0, 0.0, 8.0, 0.32)
	_end(holder, tw)

# Estocada: punta pixelada que sale disparada
func _thrust_fx(from: Vector3) -> void:
	var holder := _fx("thrust")
	holder.global_position = from + Vector3(0, 0.95, 0)
	holder.rotation.y = atan2(_aim.x, _aim.z) - PI / 2.0   # el +X del dibujo apunta al frente
	holder.scale = Vector3(0.3, 1, 1)
	var mat: StandardMaterial3D = holder.get_child(0).material_override
	var st := preload("res://scripts/sweep_tier.gd")
	var nv: int = st.Tier.tier(player.weapon_level())
	mat.albedo_texture = _pix["thrust"] if nv == 1 else st.textura("estocada", nv)
	holder.get_child(0).scale.y = 2.4 if nv == 2 else 1.0
	var tw := holder.create_tween()
	tw.tween_property(holder, "scale", Vector3.ONE, 0.06)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.12)
	_end(holder, tw)

# Estrellita de golpe sobre cada enemigo alcanzado
func _spark(at: Vector3) -> void:
	var holder := _fx("spark")
	holder.global_position = at + Vector3(randf_range(-0.3, 0.3), 1.2, randf_range(-0.3, 0.3))
	holder.scale = Vector3.ONE * 0.4
	var mat: StandardMaterial3D = holder.get_child(0).material_override
	var tw := holder.create_tween()
	tw.tween_property(holder, "scale", Vector3.ONE * 1.3, 0.08)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.12)
	_end(holder, tw)

# ---- Animación del especial: el juego se congela y la cámara baja al frente ----
func _start_cinematic() -> void:
	var cam: Camera3D = player.camera
	if not is_instance_valid(cam):
		_flurry_left = FLURRY_STABS + (8 if player.perks.has("knight_stabs") else 0)
		return
	_cine = 0.0
	_letter_timer = 0.3
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	var cat: Vector3 = player.global_position
	_cam_from = cam.global_transform
	_cam_to = Transform3D(Basis(), cat + Vector3(0.5, 0.85, 4.0).rotated(Vector3.UP, player.cam_yaw)).looking_at(cat + Vector3(0.15, 1.35, 0).rotated(Vector3.UP, player.cam_yaw), Vector3.UP)
	_old_yaw = player.visuals.rotation.y
	_set_bars(true)
	# ocultar el HUD mientras dura la animación
	_hidden = get_tree().current_scene.find_children("*", "CanvasLayer", true, false).filter(
		func(l): return l != _bars and l.visible and not String(l.name).begins_with("PS2"))
	for layer in _hidden:
		layer.visible = false
	SoundManager.play_upgrade()

func _process_cinematic(delta: float) -> void:
	_cine += delta
	_time += delta
	var t := _cine
	# 0.35 s de bajada, pose, 0.3 s de regreso
	var k := smoothstep(0.0, 0.35, t) * (1.0 - smoothstep(CINE_TIME - 0.3, CINE_TIME, t))
	player.camera.global_transform = _cam_from.interpolate_with(_cam_to, k)
	_pose_kitten(smoothstep(0.1, 0.4, t))
	# el stand se alza detrás del gatito
	var rise := smoothstep(0.45, 0.9, t)
	global_position = player.global_position + Vector3(0.95, -1.6 + rise * 1.9, -1.3).rotated(Vector3.UP, player.cam_yaw)
	rotation.y = player.cam_yaw - 0.25
	visible = t > 0.45
	_shards.rotation.y += delta * 4.0
	_arm.rotation = Vector3(-0.9, 0, 0).lerp(Vector3(-0.15, -0.4, 0), rise)
	_letter_timer -= delta
	if _letter_timer <= 0.0 and t < CINE_TIME - 0.4:
		_letter_timer = 0.12
		_menacing()
	if t >= CINE_TIME:
		_end_cinematic()
		_flurry_left = FLURRY_STABS + (8 if player.perks.has("knight_stabs") else 0)
		_flurry_timer = 0.0

# Pose: de lado, mentón abajo, mano en la cadera y la patita señalando a la cámara
func _pose_kitten(w: float) -> void:
	var rig: Dictionary = player._cat_rig
	player.visuals.rotation.y = lerp_angle(_old_yaw, player.cam_yaw - 0.45, w)
	rig["body"].rotation = Vector3(-0.06, 0, 0.10) * w
	rig["neck"].rotation = Vector3(0.16, 0.40, -0.14) * w
	rig["arm_r"].rotation = Vector3(-1.38, 0.95, 0.0) * w
	rig["arm_r"].scale = Vector3.ONE.lerp(Vector3(1.4, 1.25, 1.4), w)
	rig["arm_l"].rotation = Vector3(0.25, 0, -0.75) * w
	rig["leg_l"].rotation = Vector3(0, 0, -0.16) * w
	rig["leg_r"].rotation = Vector3(0, 0, 0.16) * w
	rig["eyes_n"].scale.y = lerpf(1.0, 0.45, w)

func _end_cinematic() -> void:
	_cine = -1.0
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	get_tree().paused = false
	_set_bars(false)
	for layer in _hidden:
		if is_instance_valid(layer):
			layer.visible = true
	_hidden.clear()
	player.camera.global_transform = _cam_from
	var rig: Dictionary = player._cat_rig
	rig["arm_r"].scale = Vector3.ONE
	rig["body"].rotation = Vector3.ZERO
	for kind in _pool:   # quitar las letras que queden
		if kind == "go":
			for holder in _pool[kind].nodes:
				holder.hide()

func _set_bars(on: bool) -> void:
	if _bars == null:
		_bars = CanvasLayer.new()
		_bars.layer = 20
		add_child(_bars)
		for top in [true, false]:
			var bar := ColorRect.new()
			bar.color = Color.BLACK
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bar.set_anchors_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
			if top:
				bar.offset_bottom = 70.0
			else:
				bar.offset_top = -70.0
			_bars.add_child(bar)
	_bars.visible = on

func _exit_tree() -> void:
	if _cine >= 0.0:   # no dejar el juego congelado si se sale a mitad
		get_tree().paused = false

# Animaciones propias del gatito (corren después de las del jugador)
func _animate_kitten() -> void:
	var rig: Dictionary = player._cat_rig
	if not rig.has("neck"):
		return
	var moving: bool = player.velocity.length() > 0.4
	var neck: Node3D = rig["neck"]
	neck.rotation.z = sin(_time * (9.0 if moving else 1.7)) * (0.07 if moving else 0.09)
	neck.rotation.x = 0.08 if moving else sin(_time * 2.3) * 0.04
	var blink := fmod(_time, 3.2)
	rig["eyes_n"].scale.y = 0.12 if blink < 0.11 else 1.0
	var twitch := sin(_time * 30.0) * 0.22 if fmod(_time, 4.1) < 0.25 else 0.0
	if rig.has("ears"):   # el gato del creador trae las orejas pegadas a la cabeza
		rig["ears"][0].rotation.z = twitch
		rig["ears"][1].rotation.z = -sin(_time * 2.0) * 0.04
	rig["tail"].rotation.y = sin(_time * (11.0 if moving else 3.0)) * 0.45
	if _flurry_left > 0:   # mientras controlas el ataque sigue señalando
		neck.rotation = Vector3(0.10, 0.0, -0.10)
		rig["arm_r"].rotation = Vector3(-1.55, 0, 0.05)
		rig["arm_l"].rotation = Vector3(0.25, 0, -0.75)
		rig["eyes_n"].scale.y = 0.55
	elif _busy > 0.0:   # señala al enemigo cuando ataca el stand
		rig["arm_r"].rotation = Vector3(-1.55, 0, 0.05)
		rig["body"].rotation.z = -0.08
	else:
		rig["body"].rotation.z = 0.0

# Letras "go" de JoJo dibujadas en pixel art (sin depender de la fuente)
func _menacing() -> void:
	var holder := _fx("go")
	var at: Vector3 = player.global_position + Vector3([-1.0, 1.0].pick_random() * randf_range(0.8, 1.8), randf_range(0.9, 2.2), randf_range(-0.6, 0.4)).rotated(Vector3.UP, player.cam_yaw)
	holder.global_position = at
	holder.scale = Vector3.ONE * randf_range(0.6, 0.95) * (0.55 if _cine >= 0.0 else 1.0)
	var mat: StandardMaterial3D = holder.get_child(0).material_override
	mat.albedo_color = Color(0.75, 0.35, 1.0)
	var tw := holder.create_tween()
	tw.tween_property(holder, "global_position", at + Vector3(0, 0.7, 0), 0.8)
	tw.parallel().tween_property(mat, "albedo_color:a", 0.0, 0.3).set_delay(0.5)
	_end(holder, tw)

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	if _cine >= 0.0:
		_process_cinematic(delta)
		return
	_time += delta
	_shards.rotation.y += delta * 1.8
	cooldown = maxf(0.0, cooldown - delta)
	_busy = maxf(0.0, _busy - delta)
	_animate_kitten()
	_letter_timer -= delta
	if _flurry_left > 0 and _letter_timer <= 0.0:
		_letter_timer = 0.24
		_menacing()
	if _flurry_left > 0:
		_flurry_timer -= delta
		if _flurry_timer <= 0.0:
			_flurry_timer = 0.16
			_flurry_left -= 1
			_seek()
			if _flurry_left == 0:
				_sweep(4)
			else:
				_stab(1, randf_range(-0.7, 0.7))
		return
	_update_block(delta)
	if _blocking or _parry_anim > 0.0:
		return
	if _busy > 0.0:
		return
	# flota detrás del gatito, mirando a donde apuntas
	var a := _aim_now()
	var home: Vector3 = player.global_position - a * 0.1 + Vector3(a.z, 0, -a.x) * 1.7   # a la izquierda, sin tapar la cámara
	home.y += 0.12 + sin(_time * 2.5) * 0.09
	global_position = global_position.lerp(home, minf(1.0, delta * 10.0))
	rotation.y = lerp_angle(rotation.y, atan2(a.x, a.z), minf(1.0, delta * 8.0))
	_arm.position.z = lerpf(_arm.position.z, 0.0, minf(1.0, delta * 8.0))
	_arm.rotation = _arm.rotation.lerp(Vector3(-0.9, 0, 0), minf(1.0, delta * 8.0))
