extends RefCounted
# Castillo 3D colossal sobre un peñasco en la lejanía:
# silueta sombría imponente recortada contra el cielo lunar, con ventanas tenues.

const MOONLIGHT := Vector3(-0.55, 0.60, 0.58)   # de dónde le pega la luz de borde

static var _mesh: ArrayMesh = null

# Añade una pieza como silueta oscura con un levísimo borde lunar
static func _add(st: SurfaceTool, prim: PrimitiveMesh, xf: Transform3D, color: Color, glow: bool = false) -> void:
	var a := prim.get_mesh_arrays()
	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var index: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var light := MOONLIGHT.normalized()
	for i in index:
		var p: Vector3 = xf * verts[i]
		var c := color
		if not glow:
			var n: Vector3 = (xf.basis * normals[i]).normalized()
			var rim := maxf(0.0, n.dot(light))
			# cuerpo en sombra profunda (silueta gótica) con ligero tinte azulado en la arista lunar
			var dark := Color(0.014, 0.015, 0.036)
			var edge := Color(0.075, 0.095, 0.19)
			c = dark.lerp(edge, rim * 0.55)
			c = c.lerp(Color(0.03, 0.045, 0.12), clampf(0.35 - p.y / 48.0, 0.0, 0.35))
		st.set_color(c)
		st.add_vertex(p)

static func _box(st: SurfaceTool, size: Vector3, pos: Vector3, color: Color, glow: bool = false) -> void:
	var m := BoxMesh.new()
	m.size = size
	_add(st, m, Transform3D(Basis(), pos), color, glow)

static func _cyl(st: SurfaceTool, bottom: float, top: float, h: float, pos: Vector3, color: Color, sides: int = 10) -> void:
	var m := CylinderMesh.new()
	m.bottom_radius = bottom
	m.top_radius = top
	m.height = h
	m.radial_segments = sides
	m.rings = 1
	_add(st, m, Transform3D(Basis(), pos), color)

static func _window(st: SurfaceTool, pos: Vector3, h: float = 1.1) -> void:
	_box(st, Vector3(0.55, h, 0.2), pos, Color(0.95, 0.58, 0.20), true)

# Torre redonda con cornisa, almenas, tejado puntiagudo, aguja y ventanas
static func _tower(st: SurfaceTool, at: Vector3, radius: float, height: float) -> void:
	var stone := Color(0.34, 0.34, 0.50)
	_cyl(st, radius * 1.18, radius, height, at + Vector3(0, height * 0.5, 0), stone)
	for band in [0.35, 0.68]:
		_cyl(st, radius * 1.14, radius * 1.14, 0.5, at + Vector3(0, height * band, 0), stone.darkened(0.25))
	_cyl(st, radius * 1.05, radius * 1.3, 1.2, at + Vector3(0, height, 0), stone.lightened(0.08))
	for i in 8:
		var a := i * TAU / 8.0
		_box(st, Vector3(0.8, 0.9, 0.8), at + Vector3(cos(a) * radius * 1.2, height + 1.0, sin(a) * radius * 1.2), stone)
	var roof := radius * 3.2
	_cyl(st, radius * 1.2, 0.0, roof, at + Vector3(0, height + 0.6 + roof * 0.5, 0), Color(0.20, 0.17, 0.45))
	_cyl(st, 0.12, 0.02, 3.0, at + Vector3(0, height + roof + 1.6, 0), Color(0.75, 0.70, 0.55), 4)
	for i in 3:
		_window(st, at + Vector3((i - 1) * radius * 0.35, height * (0.45 + 0.17 * i), radius * 1.1))

static func _curtain(st: SurfaceTool, from: float, to: float, z: float, height: float) -> void:
	var stone := Color(0.29, 0.29, 0.43)
	var mid := (from + to) * 0.5
	_box(st, Vector3(to - from, height, 2.2), Vector3(mid, height * 0.5, z), stone)
	_box(st, Vector3(to - from, 0.5, 2.6), Vector3(mid, height, z), stone.lightened(0.1))
	var x := from + 0.8
	while x < to - 0.5:
		_box(st, Vector3(1.0, 1.1, 2.4), Vector3(x, height + 0.75, z), stone)
		_window(st, Vector3(x + 0.6, height * 0.55, z + 1.15), 0.7)
		x += 2.6

static func _build_mesh() -> ArrayMesh:
	if _mesh != null:
		return _mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rock := Color(0.20, 0.22, 0.32)
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	# peñasco: el castillo queda 9 unidades por encima del suelo
	_cyl(st, 34.0, 23.0, 9.0, Vector3(0, 4.5, 0), rock, 9)
	for i in 22:
		var a := i * TAU / 22.0
		var h := rng.randf_range(5.0, 10.5)
		_cyl(st, rng.randf_range(4.0, 7.0), 1.0, h, Vector3(cos(a) * 26.0, h * 0.5, sin(a) * 19.0), rock.darkened(rng.randf() * 0.3), 5)
	var castle := SurfaceTool.new()
	castle.begin(Mesh.PRIMITIVE_TRIANGLES)
	# murallas y portón
	_curtain(castle, -19.0, -4.0, 9.0, 6.5)
	_curtain(castle, 4.0, 19.0, 9.0, 6.5)
	_box(castle, Vector3(8.0, 10.0, 3.6), Vector3(0, 5.0, 9.0), Color(0.33, 0.33, 0.48))
	_box(castle, Vector3(3.2, 4.6, 0.3), Vector3(0, 2.3, 10.9), Color(0.03, 0.02, 0.07), true)
	for i in 5:
		_box(castle, Vector3(0.18, 4.4, 0.1), Vector3(-1.2 + i * 0.6, 2.2, 11.1), Color(0.12, 0.10, 0.16), true)
	_window(castle, Vector3(-2.3, 7.4, 10.9), 1.6)
	_window(castle, Vector3(2.3, 7.4, 10.9), 1.6)
	# torre del homenaje en tres cuerpos
	for tier in [[16.0, 12.0, 0.0], [11.5, 9.0, 12.0], [7.5, 8.0, 21.0]]:
		var w: float = tier[0]
		var h: float = tier[1]
		var y: float = tier[2]
		_box(castle, Vector3(w, h, w * 0.7), Vector3(0, y + h * 0.5, -3.0), Color(0.36, 0.36, 0.53))
		_box(castle, Vector3(w + 1.0, 0.7, w * 0.7 + 1.0), Vector3(0, y + h, -3.0), Color(0.42, 0.42, 0.60))
		for k in int(w / 2.6):
			_window(castle, Vector3(-w * 0.5 + 1.8 + k * 2.5, y + h * 0.6, -3.0 + w * 0.35 + 0.05), 1.5)
		for side in [-1.0, 1.0]:
			_tower(castle, Vector3(side * w * 0.5, y, -3.0 + w * 0.3), 1.1, h + 1.0)
	_cyl(castle, 5.4, 0.0, 13.0, Vector3(0, 35.8, -3.0), Color(0.20, 0.17, 0.45), 4)
	# torres grandes, desiguales y agujas altísimas para una silueta imponente
	_tower(castle, Vector3(-21.0, 0, 8.0), 3.4, 18.0)
	_tower(castle, Vector3(21.0, 0, 8.0), 3.4, 22.0)
	_tower(castle, Vector3(-13.5, 0, -8.0), 2.8, 30.0)
	_tower(castle, Vector3(14.5, 0, -9.0), 2.6, 37.0)
	_tower(castle, Vector3(-4.0, 0, 9.0), 1.8, 15.0)
	_tower(castle, Vector3(4.0, 0, 9.0), 1.8, 15.0)
	_cyl(castle, 2.2, 0.0, 14.0, Vector3(0, 44.0, -3.0), Color(0.015, 0.015, 0.04), 4)
	st.append_from(castle.commit(), 0, Transform3D(Basis(), Vector3(0, 9.0, 0)))
	_mesh = st.commit()
	return _mesh

static func make(pos: Vector3, scale_factor: float = 2.4) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = _build_mesh()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_fog = true
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	mi.scale = Vector3.ONE * scale_factor
	mi.rotation.y = atan2(-pos.x, -pos.z)   # el portón mira hacia el patio
	return mi
