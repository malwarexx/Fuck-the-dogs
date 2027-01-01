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

	# cabeza grande en su propio pivote para poder inclinarla y sacudirla
	var head = _pivot(body, Vector3(0, 0.70, 0.02))
	_box(head, Vector3(0.60, 0.46, 0.44), Vector3(0, 0, 0), fur)
	_box(head, Vector3(0.32, 0.17, 0.08), Vector3(0, -0.14, 0.23), cream)
	_box(head, Vector3(0.09, 0.06, 0.04), Vector3(0, -0.08, 0.28), pink)
	var ear_l = _pivot(head, Vector3(-0.26, 0.10, -0.02))
	var ear_r = _pivot(head, Vector3(0.26, 0.10, -0.02))
	for side in [-1.0, 1.0]:
		# orejotas triangulares hacia los lados (con pivote propio)
		var ear_piv: Node3D = ear_l if side < 0.0 else ear_r
		_cone(ear_piv, 0.19, 0.0, 0.46, Vector3(side * 0.18, 0.04, 0.0), fur, Vector3(0, 0, -68.0 * side), 4)
		_cone(ear_piv, 0.11, 0.0, 0.32, Vector3(side * 0.16, 0.03, 0.07), pink, Vector3(0, 0, -68.0 * side), 4)
		for k in 2:
			_box(head, Vector3(0.13, 0.012, 0.012), Vector3(side * 0.24, -0.15 - k * 0.05, 0.27), white, Vector3(0, 0, side * (8.0 - k * 16.0)))
	var eyes = _box(head, Vector3(0.15, 0.16, 0.04), Vector3(-0.145, 0.03, 0.225), black)
	var ojo_der = _box(head, Vector3(0.15, 0.16, 0.04), Vector3(0.145, 0.03, 0.225), black)
	eyes.name = "Ojo1"
	ojo_der.name = "Ojo2"
	for side in [-1.0, 1.0]:
		_box(head, Vector3(0.045, 0.05, 0.02), Vector3(side * 0.145 - 0.03, 0.07, 0.252), white).name = "Brillo%d" % (1 if side < 0 else 2)
	# brillo arcano en los ojos (se enciende al dibujar o lanzar runas)
	var eye_glow_mat = PS2Materials.make_unshaded(Color(0.76, 0.46, 1.0, 0.0), true)
	var eye_glow_l = _box(head, Vector3(0.11, 0.12, 0.018), Vector3(-0.145, 0.03, 0.248), eye_glow_mat)
	var eye_glow_r = _box(head, Vector3(0.11, 0.12, 0.018), Vector3(0.145, 0.03, 0.248), eye_glow_mat)
	eye_glow_l.visible = false
	eye_glow_r.visible = false
	for s in [Vector3(0, 0.18, 0.225), Vector3(-0.09, 0.16, 0.225), Vector3(0.09, 0.16, 0.225), Vector3(0.305, -0.04, 0.03), Vector3(-0.305, 0.06, -0.07), Vector3(0.12, 0.06, -0.225), Vector3(-0.14, -0.08, -0.225)]:
		_box(head, Vector3(0.05, 0.09, 0.03) if absf(s.x) < 0.3 else Vector3(0.03, 0.09, 0.09), s, spot)

	# sombrero de mago en pivote propio para rebotar e inclinarse
	var hat = _pivot(head, Vector3(0, 0.25, -0.02))
	_cone(hat, 0.42, 0.42, 0.04, Vector3(0, 0.0, 0), purple)
	_cone(hat, 0.27, 0.11, 0.30, Vector3(0, 0.16, -0.01), purple)
	_cone(hat, 0.11, 0.0, 0.26, Vector3(0.04, 0.41, -0.03), purple, Vector3(0, 0, -18))
	_cone(hat, 0.275, 0.262, 0.07, Vector3(0, 0.05, -0.01), gold)
	_box(hat, Vector3(0.09, 0.09, 0.03), Vector3(0, 0.18, 0.19), gold, Vector3(0, 0, 45))

	# aura arcana flotando detrás de la espalda (visible al dibujar / tener runa cargada)
	var halo = _pivot(body, Vector3(0, 0.56, -0.34))
	var halo_mat = PS2Materials.make_unshaded(Color(0.76, 0.45, 1.0, 0.85), true)
	for i in 4:
		var a := i * TAU * 0.25
		_box(halo, Vector3(0.11, 0.11, 0.04), Vector3(cos(a) * 0.52, sin(a) * 0.52, 0), halo_mat, Vector3(0, 0, 45))
	halo.visible = false

	# brazos (el izquierdo estabiliza el libro y el derecho traza la runa en el aire)
	var arm_l = _pivot(body, Vector3(-0.26, 0.42, 0))
	var arm_r = _pivot(body, Vector3(0.26, 0.42, 0))
	for arm in [arm_l, arm_r]:
		_box(arm, Vector3(0.12, 0.34, 0.13), Vector3(0, -0.15, 0), fur)
		_box(arm, Vector3(0.13, 0.04, 0.14), Vector3(0, -0.12, 0), spot)
		_box(arm, Vector3(0.14, 0.09, 0.15), Vector3(0, -0.34, 0.01), cream)
	# gema mágica en la punta de la patita derecha (brilla al dibujar)
	var paw_glow_mat = PS2Materials.make_unshaded(Color(0.85, 0.55, 1.0, 0.9), true)
	var paw_glow = _box(arm_r, Vector3(0.11, 0.11, 0.11), Vector3(0, -0.40, 0.06), paw_glow_mat, Vector3(45, 45, 0))
	paw_glow.visible = false

	var book = _pivot(body, Vector3(-0.55, 0.45, 0.15))   # flota a su lado
	book.rotation_degrees = Vector3(-35, 0, 0)
	var book_l = _pivot(book, Vector3(0, 0, 0))
	var book_r = _pivot(book, Vector3(0, 0, 0))
	for side in [-1.0, 1.0]:
		var bp: Node3D = book_l if side < 0.0 else book_r
		_box(bp, Vector3(0.19, 0.045, 0.27), Vector3(side * 0.095, 0, 0), purple, Vector3(0, 0, side * 14.0))
		_box(bp, Vector3(0.16, 0.02, 0.23), Vector3(side * 0.09, 0.035, 0), white, Vector3(0, 0, side * 14.0))
	_box(book_r, Vector3(0.05, 0.02, 0.05), Vector3(0.09, 0.075, 0.02), gold, Vector3(0, 45, 14))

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
		"book": book, "book_l": book_l, "book_r": book_r,
		"head": head, "ear_l": ear_l, "ear_r": ear_r, "hat": hat,
		"halo": halo, "halo_mat": halo_mat,
		"eye_glow_l": eye_glow_l, "eye_glow_r": eye_glow_r, "eye_glow_mat": eye_glow_mat,
		"paw_glow": paw_glow, "paw_glow_mat": paw_glow_mat,
		"root": root, "body": body, "arm_l": arm_l, "arm_r": arm_r,
		"cape": cape, "cape_s2": cape2, "cape_s3": cape3,
		"leg_l": leg_l, "leg_r": leg_r, "tail": tail, "eyes": eyes,
		"fur_mat": fur,
	}
