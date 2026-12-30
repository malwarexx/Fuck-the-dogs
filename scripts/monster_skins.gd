extends RefCounted
# Reemplaza el perro base por un monstruo según el tipo de enemigo.
# Mantiene las mismas llaves del rig, así las animaciones siguen funcionando.

static var _mat_cache: Dictionary = {}

static func _mat(c: Color, glow: float = 0.22) -> StandardMaterial3D:
	var key = [c, glow]
	if not _mat_cache.has(key):
		_mat_cache[key] = PS2Materials.make_flat_mat(c, 0.8, 0.0, c, glow)
	return _mat_cache[key]

static func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh = BoxMesh.new()
	mesh.size = size
	return _part(parent, mesh, pos, mat, rot)

static func _cone(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh = CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 4
	mesh.rings = 1
	return _part(parent, mesh, pos, mat, rot)

static func _part(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, rot: Vector3) -> MeshInstance3D:
	var mi = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static var _cache: Dictionary = {}

# Fusiona las piezas en una sola malla (una superficie por material): misma forma, muchas menos llamadas de dibujo
static func _merge(parts: Array) -> ArrayMesh:
	var tools: Dictionary = {}
	for p in parts:
		var mat: Material = p.material_override
		if not tools.has(mat):
			tools[mat] = SurfaceTool.new()
		tools[mat].append_from(p.mesh, 0, p.transform)
	var mesh = ArrayMesh.new()
	for mat in tools:
		tools[mat].commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, mat)
	return mesh

static func _instance(parent: Node3D, mesh: Mesh) -> MeshInstance3D:
	var mi = MeshInstance3D.new()
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func apply(kind: String, rig: Dictionary) -> void:
	if not kind in ["enemy_archer", "enemy_sword", "enemy_charger", "enemy_mage", "enemy_bomber"]:
		return
	var body: Node3D = rig["body"]
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()

	if _cache.has(kind):
		_attach(kind, rig)
		return

	var black = _mat(Color(0.05, 0.03, 0.06), 0.0)
	var bone = _mat(Color(0.90, 0.86, 0.72))
	var main: StandardMaterial3D
	var torso: MeshInstance3D
	var leg_size = Vector3(0.18, 0.42, 0.19)
	var leg_mat: Material

	match kind:
		"enemy_archer":   # cactus escupe-espinas
			main = _mat(Color(0.16, 0.55, 0.22))
			torso = _box(body, Vector3(0.52, 0.95, 0.50), Vector3(0, 0.30, 0), main)
			for side in [-1.0, 1.0]:
				_box(body, Vector3(0.26, 0.18, 0.20), Vector3(side * 0.36, 0.25, 0), main)
				_box(body, Vector3(0.18, 0.42, 0.20), Vector3(side * 0.46, 0.46, 0), main)
				for i in range(4):
					_cone(body, 0.04, 0.17, Vector3(side * 0.31, -0.02 + i * 0.22, 0.05), bone, Vector3(0, 0, -90.0 * side))
				_box(body, Vector3(0.13, 0.11, 0.04), Vector3(side * 0.13, 0.52, -0.27), _mat(Color(1.0, 0.85, 0.1), 0.9))
			_box(body, Vector3(0.24, 0.16, 0.06), Vector3(0, 0.27, -0.27), black)
			for i in range(5):
				var a = i * TAU / 5.0
				_box(body, Vector3(0.18, 0.08, 0.18), Vector3(cos(a) * 0.16, 0.82, sin(a) * 0.16), _mat(Color(1.0, 0.25, 0.55), 0.5))
			_box(body, Vector3(0.14, 0.12, 0.14), Vector3(0, 0.86, 0), _mat(Color(1.0, 0.9, 0.2), 0.7))
			leg_mat = main
		"enemy_sword":   # perro esqueleto
			main = bone
			torso = _box(body, Vector3(0.14, 0.14, 0.90), Vector3(0, 0.14, 0.05), main)
			for i in range(4):
				var z = -0.20 + i * 0.19
				for side in [-1.0, 1.0]:
					_box(body, Vector3(0.07, 0.36, 0.07), Vector3(side * 0.25, -0.03, z), bone, Vector3(0, 0, side * 16.0))
					_box(body, Vector3(0.24, 0.06, 0.07), Vector3(side * 0.12, 0.14, z), bone)
			_box(body, Vector3(0.54, 0.42, 0.44), Vector3(0, 0.45, -0.52), bone)
			_box(body, Vector3(0.34, 0.14, 0.34), Vector3(0, 0.14, -0.66), bone)
			for side in [-1.0, 1.0]:
				_box(body, Vector3(0.16, 0.15, 0.04), Vector3(side * 0.14, 0.49, -0.74), black)
				_box(body, Vector3(0.06, 0.06, 0.04), Vector3(side * 0.14, 0.49, -0.76), _mat(Color(1.0, 0.1, 0.1), 1.5))
				_cone(body, 0.09, 0.28, Vector3(side * 0.20, 0.76, -0.46), bone, Vector3(0, 0, -20.0 * side))
				_cone(body, 0.035, 0.13, Vector3(side * 0.08, 0.23, -0.82), bone)
			leg_size = Vector3(0.11, 0.42, 0.11)
			leg_mat = bone
		"enemy_charger":   # toro demoniaco
			main = _mat(Color(0.45, 0.07, 0.08))
			torso = _box(body, Vector3(0.84, 0.66, 0.90), Vector3(0, 0.08, 0.06), main)
			_box(body, Vector3(0.66, 0.28, 0.46), Vector3(0, 0.50, -0.10), main)
			_box(body, Vector3(0.62, 0.50, 0.40), Vector3(0, 0.20, -0.58), main)
			_box(body, Vector3(0.44, 0.22, 0.16), Vector3(0, 0.04, -0.82), _mat(Color(0.75, 0.40, 0.38)))
			for side in [-1.0, 1.0]:
				_box(body, Vector3(0.30, 0.13, 0.13), Vector3(side * 0.44, 0.44, -0.58), bone)
				_cone(body, 0.09, 0.38, Vector3(side * 0.58, 0.66, -0.58), bone, Vector3(0, 0, -8.0 * side))
				_box(body, Vector3(0.14, 0.08, 0.04), Vector3(side * 0.17, 0.33, -0.79), _mat(Color(1.0, 0.65, 0.0), 1.5))
				_box(body, Vector3(0.07, 0.07, 0.03), Vector3(side * 0.11, 0.05, -0.91), black)
			for i in range(3):
				_cone(body, 0.09, 0.26, Vector3(0, 0.72, -0.25 + i * 0.22), black)
			leg_size = Vector3(0.24, 0.42, 0.24)
			leg_mat = black
		"enemy_mage":   # ojo flotante
			main = _mat(Color(0.42, 0.16, 0.62))
			torso = _box(body, Vector3(0.70, 0.66, 0.66), Vector3(0, 0.34, 0), main)
			_box(body, Vector3(0.52, 0.48, 0.08), Vector3(0, 0.34, -0.36), _mat(Color(0.96, 0.94, 0.90), 0.4))
			_box(body, Vector3(0.28, 0.28, 0.06), Vector3(0, 0.34, -0.42), _mat(Color(0.2, 1.0, 0.8), 1.0))
			_box(body, Vector3(0.08, 0.24, 0.04), Vector3(0, 0.34, -0.46), black)
			for side in [-1.0, 1.0]:
				_box(body, Vector3(0.16, 0.38, 0.14), Vector3(side * 0.43, 0.52, 0), main, Vector3(0, 0, -25.0 * side))
			for i in range(5):
				var x = -0.26 + i * 0.13
				_box(body, Vector3(0.08, 0.30 + 0.08 * (i % 2), 0.08), Vector3(x, -0.14, 0.08), main, Vector3(14, 0, x * 40.0))
			leg_mat = main
		"enemy_bomber":   # globo hinchado
			main = _mat(Color(0.34, 0.55, 0.10))
			torso = _part(body, _sphere(0.48), Vector3(0, 0.22, 0), main, Vector3.ZERO)
			var pus = _mat(Color(0.85, 1.0, 0.2), 1.2)
			for p in [Vector3(0.38, 0.40, -0.12), Vector3(-0.36, 0.10, -0.28), Vector3(0.20, 0.62, 0.22), Vector3(-0.30, 0.46, 0.26), Vector3(0.30, 0.0, 0.34)]:
				_part(body, _sphere(0.11), p, pus, Vector3.ZERO)
			for side in [-1.0, 1.0]:
				_box(body, Vector3(0.14, 0.14, 0.05), Vector3(side * 0.16, 0.36, -0.46), _mat(Color(1.0, 0.95, 0.7), 0.8))
				_box(body, Vector3(0.05, 0.05, 0.03), Vector3(side * 0.16, 0.36, -0.50), black)
			_box(body, Vector3(0.34, 0.09, 0.05), Vector3(0, 0.14, -0.47), black)
			for i in range(3):
				_cone(body, 0.04, 0.09, Vector3(-0.10 + i * 0.10, 0.15, -0.51), bone, Vector3(180, 0, 0))
			leg_size = Vector3(0.14, 0.34, 0.14)
			leg_mat = black

	var leg_mesh = BoxMesh.new()
	leg_mesh.size = leg_size
	var extras: Array = []
	for child in body.get_children():
		if child != torso:
			extras.append(child)
	_cache[kind] = {
		"torso": torso.mesh, "torso_xf": torso.transform, "extras": _merge(extras),
		"main": main, "leg_mesh": leg_mesh, "leg_mat": leg_mat,
	}
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	_attach(kind, rig)

static func _attach(kind: String, rig: Dictionary) -> void:
	var data: Dictionary = _cache[kind]
	var body: Node3D = rig["body"]
	var torso = _instance(body, data["torso"])
	torso.transform = data["torso_xf"]
	torso.material_override = data["main"]
	_instance(body, data["extras"])
	for key in ["leg_fl", "leg_fr", "leg_bl", "leg_br"]:
		rig[key].mesh = data["leg_mesh"]
		rig[key].material_override = data["leg_mat"]
		rig[key].visible = kind != "enemy_mage"
	var tail = Node3D.new()
	body.add_child(tail)
	rig["tail"] = tail
	rig["torso"] = torso
	rig["body_mat"] = data["main"]

static func _sphere(radius: float) -> SphereMesh:
	var mesh = SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 8
	mesh.rings = 4
	return mesh

# Adornos para los proyectiles enemigos (la colisión no cambia)
static func decorate_bullet(bullet: Node3D, type: String) -> Node3D:
	var deco = Node3D.new()
	bullet.add_child(deco)
	if _cache.has(type):
		_instance(deco, _cache[type])
		return deco
	if type == "arrow":   # espina
		var green = _mat(Color(0.35, 0.95, 0.25), 1.2)
		_cone(deco, 0.13, 0.65, Vector3(0, 0, -0.12), green, Vector3(-90, 0, 0))
		for i in range(3):
			var a = i * TAU / 3.0
			_cone(deco, 0.06, 0.24, Vector3(cos(a) * 0.12, sin(a) * 0.12, 0.14), _mat(Color(0.95, 0.9, 0.6), 0.8), Vector3(-90, 0, 0))
	else:
		var col = Color(0.85, 0.30, 1.0) if type == "mage_orb" else Color(0.70, 1.0, 0.10)
		var glow = _mat(col, 1.6)
		_part(deco, _sphere(0.17), Vector3.ZERO, _mat(Color(1, 1, 1), 1.0), Vector3.ZERO)
		for i in range(4):
			var a = i * TAU / 4.0
			_box(deco, Vector3(0.13, 0.13, 0.13), Vector3(cos(a) * 0.34, sin(a) * 0.34, 0), glow, Vector3(45, 45, 0))
	# estela
	for i in range(3):
		var s = 0.11 - i * 0.03
		_box(deco, Vector3(s, s, s), Vector3(0, 0, 0.42 + i * 0.22), _mat(Color(1.0, 0.5, 0.9) if type == "mage_orb" else Color(0.6, 1.0, 0.3), 1.0))
	var parts: Array = deco.get_children()
	_cache[type] = _merge(parts)
	for p in parts:
		deco.remove_child(p)
		p.queue_free()
	_instance(deco, _cache[type])
	return deco
