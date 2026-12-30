extends RefCounted
# Modelo de Chocolate: café con manchas, orejotas, ojazos, sombrero y libro.

static func _mat(c: Color, glow: float = 0.18) -> StandardMaterial3D:
	return PS2Materials.make_flat_mat(c, 0.9, 0.0, c, glow)

static func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh = BoxMesh.new()
	mesh.size = size
	return _part(parent, mesh, pos, mat, rot)

static func _cone(parent: Node3D, bottom: float, top: float, height: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, sides: int = 8) -> MeshInstance3D:
	var mesh = CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = height
	mesh.radial_segments = sides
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

static func _pivot(parent: Node3D, pos: Vector3) -> Node3D:
	var n = Node3D.new()
	n.position = pos
	parent.add_child(n)
	return n

static func build_rig() -> Dictionary:
	var fur = _mat(Color(0.40, 0.24, 0.13), 0.05)
	var cream = _mat(Color(0.72, 0.54, 0.36), 0.06)
	var spot = _mat(Color(0.14, 0.07, 0.03), 0.03)
	var black = _mat(Color(0.04, 0.03, 0.03), 0.0)
	var white = _mat(Color(1, 1, 1), 0.9)
	var pink = _mat(Color(0.85, 0.45, 0.45))
	var purple = _mat(Color(0.28, 0.14, 0.55))
	var gold = _mat(Color(1.0, 0.78, 0.22), 0.7)

	var root = Node3D.new()
	root.name = "MageRig"
	root.scale = Vector3.ONE * 0.8
	var body = _pivot(root, Vector3(0, 0.68, 0))

	# torso y pancita
	_box(body, Vector3(0.40, 0.52, 0.28), Vector3(0, 0.20, 0), fur)
	_box(body, Vector3(0.24, 0.36, 0.04), Vector3(0, 0.14, 0.145), cream)
	for s in [Vector3(-0.17, 0.34, 0.145), Vector3(0.15, 0.02, 0.145), Vector3(0.20, 0.30, 0.05), Vector3(-0.20, 0.08, -0.05), Vector3(0.08, 0.28, -0.145), Vector3(-0.08, 0.06, -0.145)]:
		_box(body, Vector3(0.09, 0.08, 0.04) if absf(s.z) > 0.1 else Vector3(0.04, 0.08, 0.10), s, spot)

	# cabeza grande
	_box(body, Vector3(0.60, 0.46, 0.44), Vector3(0, 0.70, 0.02), fur)
	_box(body, Vector3(0.32, 0.17, 0.08), Vector3(0, 0.56, 0.25), cream)
	_box(body, Vector3(0.09, 0.06, 0.04), Vector3(0, 0.62, 0.30), pink)
	for side in [-1.0, 1.0]:
		# orejotas triangulares hacia los lados
		_cone(body, 0.19, 0.0, 0.46, Vector3(side * 0.44, 0.84, 0.0), fur, Vector3(0, 0, -68.0 * side), 4)
		_cone(body, 0.11, 0.0, 0.32, Vector3(side * 0.42, 0.83, 0.07), pink, Vector3(0, 0, -68.0 * side), 4)
		for k in 2:
			_box(body, Vector3(0.13, 0.012, 0.012), Vector3(side * 0.24, 0.55 - k * 0.05, 0.29), white, Vector3(0, 0, side * (8.0 - k * 16.0)))
	var eyes = _box(body, Vector3(0.15, 0.16, 0.04), Vector3(-0.145, 0.73, 0.245), black)
	_box(body, Vector3(0.15, 0.16, 0.04), Vector3(0.145, 0.73, 0.245), black)
	for side in [-1.0, 1.0]:
		_box(body, Vector3(0.045, 0.05, 0.02), Vector3(side * 0.145 - 0.03, 0.77, 0.272), white)
	for s in [Vector3(0, 0.88, 0.245), Vector3(-0.09, 0.86, 0.245), Vector3(0.09, 0.86, 0.245), Vector3(0.305, 0.66, 0.05), Vector3(-0.305, 0.76, -0.05), Vector3(0.12, 0.76, -0.205), Vector3(-0.14, 0.62, -0.205)]:
		_box(body, Vector3(0.05, 0.09, 0.03) if absf(s.x) < 0.3 else Vector3(0.03, 0.09, 0.09), s, spot)

	# sombrero de mago
	_cone(body, 0.42, 0.42, 0.04, Vector3(0, 0.95, 0), purple)
	_cone(body, 0.27, 0.11, 0.30, Vector3(0, 1.11, -0.01), purple)
	_cone(body, 0.11, 0.0, 0.26, Vector3(0.04, 1.36, -0.03), purple, Vector3(0, 0, -18))
	_cone(body, 0.275, 0.262, 0.07, Vector3(0, 1.00, -0.01), gold)
	_box(body, Vector3(0.09, 0.09, 0.03), Vector3(0, 1.13, 0.19), gold, Vector3(0, 0, 45))

	# brazos (el izquierdo sostiene el libro)
	var arm_l = _pivot(body, Vector3(-0.26, 0.42, 0))
	var arm_r = _pivot(body, Vector3(0.26, 0.42, 0))
	for arm in [arm_l, arm_r]:
		_box(arm, Vector3(0.12, 0.34, 0.13), Vector3(0, -0.15, 0), fur)
		_box(arm, Vector3(0.13, 0.04, 0.14), Vector3(0, -0.12, 0), spot)
		_box(arm, Vector3(0.14, 0.09, 0.15), Vector3(0, -0.34, 0.01), cream)
	var book = _pivot(body, Vector3(-0.55, 0.45, 0.15))   # flota a su lado
	book.rotation_degrees = Vector3(-35, 0, 0)
	for side in [-1.0, 1.0]:
		_box(book, Vector3(0.19, 0.045, 0.27), Vector3(side * 0.095, 0, 0), purple, Vector3(0, 0, side * 14.0))
		_box(book, Vector3(0.16, 0.02, 0.23), Vector3(side * 0.09, 0.035, 0), white, Vector3(0, 0, side * 14.0))
	_box(book, Vector3(0.05, 0.02, 0.05), Vector3(0.09, 0.075, 0.02), gold, Vector3(0, 45, 14))

	# patas
	var leg_l = _pivot(root, Vector3(-0.11, 0.62, 0))
	var leg_r = _pivot(root, Vector3(0.11, 0.62, 0))
	for leg in [leg_l, leg_r]:
		_box(leg, Vector3(0.15, 0.56, 0.17), Vector3(0, -0.28, 0), fur)
		_box(leg, Vector3(0.16, 0.05, 0.18), Vector3(0, -0.34, 0), spot)
		_box(leg, Vector3(0.17, 0.09, 0.23), Vector3(0, -0.57, 0.03), cream)

	var tail = _pivot(body, Vector3(0, -0.03, -0.14))
	_box(tail, Vector3(0.10, 0.10, 0.30), Vector3(0, 0.05, -0.14), fur, Vector3(25, 0, 0))
	_box(tail, Vector3(0.10, 0.28, 0.10), Vector3(0, 0.25, -0.30), fur)
	_box(tail, Vector3(0.11, 0.09, 0.11), Vector3(0, 0.43, -0.30), spot)

	var cape = _pivot(body, Vector3(0, 0.36, -0.13))
	var cape2 = _pivot(cape, Vector3.ZERO)
	var cape3 = _pivot(cape2, Vector3.ZERO)
	return {
		"book": book,
		"root": root, "body": body, "arm_l": arm_l, "arm_r": arm_r,
		"cape": cape, "cape_s2": cape2, "cape_s3": cape3,
		"leg_l": leg_l, "leg_r": leg_r, "tail": tail, "eyes": eyes,
	}
