extends RefCounted
# Ambiente de cueva: techo, estalactitas, ramas gigantes, raíces, cristales y hongos.
# Algunas salas quedan a cielo abierto, con pasto y flores.

const CEIL := 13.0

static var _mats: Dictionary = {}
static var _tuft: ArrayMesh = null

static func is_open(coord: Vector2i, type: String) -> bool:
	if type == "start":
		return true
	if type == "secret":
		return false
	return absi(hash(str(coord))) % 4 == 0

# Manchas de luz y sombra pintadas en el piso (sin coste de luces reales)
static func _paint_mat(color: Color, add: bool, radial: bool) -> StandardMaterial3D:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	grad.colors = PackedColorArray([color, Color(color, color.a * 0.55), Color(color, 0.0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL if radial else GradientTexture2D.FILL_LINEAR
	tex.fill_from = Vector2(0.5, 0.5) if radial else Vector2(0.5, 0.0)
	tex.fill_to = Vector2(1.0, 0.5) if radial else Vector2(0.5, 1.0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if add:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = tex
	return m

static func _spot(bag: Dictionary, key: String, at: Vector3, size: float, y: float = 0.066) -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(size, size)
	_add(bag, key, plane, Transform3D(Basis(), Vector3(at.x, y, at.z)))

static func _mat(key: String) -> Material:
	if _mats.has(key):
		return _mats[key]
	if key.begins_with("p_"):
		var paint: StandardMaterial3D
		match key:
			"p_shade": paint = _paint_mat(Color(0.0, 0.0, 0.04, 0.72), false, true)
			"p_wall": paint = _paint_mat(Color(0.0, 0.0, 0.05, 0.75), false, false)
			"p_cyan": paint = _paint_mat(Color(0.25, 0.85, 1.0, 0.42), true, true)
			"p_violet": paint = _paint_mat(Color(0.70, 0.35, 1.0, 0.42), true, true)
			"p_warm": paint = _paint_mat(Color(1.0, 0.55, 0.22, 0.34), true, true)
			_: paint = _paint_mat(Color(0.62, 0.72, 1.0, 0.20), true, true)
		_mats[key] = paint
		return paint
	var m: StandardMaterial3D
	match key:
		"ceil":
			m = PS2Materials.get_mat("stone_wall").duplicate()
			m.albedo_color = Color(0.42, 0.38, 0.50)
			m.uv1_scale = Vector3(16.0, 11.0, 1.0)
		"rock":
			m = PS2Materials.get_mat("stone_wall").duplicate()
			m.albedo_color = Color(0.66, 0.60, 0.74)
			m.uv1_scale = Vector3(2.0, 2.0, 1.0)
		"ground":
			m = PS2Materials.get_mat("dead_grass").duplicate()
			m.albedo_color = Color(0.55, 1.25, 0.50)
		"bark": m = PS2Materials.get_mat("bark")
		"leaf": m = PS2Materials.make_unshaded(Color(0.16, 0.36, 0.20))
		"vine": m = PS2Materials.make_unshaded(Color(0.22, 0.46, 0.24))
		"cyan": m = PS2Materials.make_unshaded(Color(0.40, 0.95, 1.0))
		"violet": m = PS2Materials.make_unshaded(Color(0.76, 0.45, 1.0))
		"cap": m = PS2Materials.make_unshaded(Color(1.0, 0.45, 0.35))
		"stem": m = PS2Materials.make_unshaded(Color(0.90, 0.85, 0.72))
		"petal": m = PS2Materials.make_unshaded(Color(1.0, 0.86, 0.35))
	_mats[key] = m
	return m

# Acumula piezas por material para dibujar cada material de una sola vez
static func _add(bag: Dictionary, key: String, mesh: Mesh, xf: Transform3D) -> void:
	if not bag.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		bag[key] = st
	bag[key].append_from(mesh, 0, xf)

static func _cone(bag: Dictionary, key: String, from: Vector3, to: Vector3, r_from: float, r_to: float, sides: int = 5) -> void:
	var axis := to - from
	var cm := CylinderMesh.new()
	cm.bottom_radius = r_from
	cm.top_radius = r_to
	cm.height = axis.length()
	cm.radial_segments = sides
	cm.rings = 1
	var y := axis.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	_add(bag, key, cm, Transform3D(Basis(x, y, x.cross(y)), (from + to) * 0.5))

static func _box(bag: Dictionary, key: String, size: Vector3, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> void:
	var bm := BoxMesh.new()
	bm.size = size
	_add(bag, key, bm, Transform3D(Basis.from_euler(rot), pos))

# Rama retorcida en tramos cada vez más finos, con raicillas colgando
static func _branch(bag: Dictionary, rng: RandomNumberGenerator, start: Vector3, dir: Vector3, length: float, radius: float, leaves: bool) -> void:
	var at := start
	var heading := dir.normalized()
	for i in 4:
		var next := at + heading * (length / 4.0)
		next.y = maxf(next.y, 8.0)
		var r := radius * (1.0 - i * 0.2)
		_cone(bag, "bark", at, next, r, r * 0.8, 6)
		if i > 0:
			var twig := next + Vector3(rng.randf_range(-2.0, 2.0), rng.randf_range(-0.4, 1.4), rng.randf_range(-2.0, 2.0))
			_cone(bag, "bark", next, twig, r * 0.4, 0.04, 4)
			var drop := rng.randf_range(0.8, 2.2)
			_cone(bag, "vine", next, next - Vector3(0, drop, 0), 0.05, 0.02, 3)
			if leaves:
				for k in 3:
					_box(bag, "leaf", Vector3.ONE * rng.randf_range(0.6, 1.3), twig + Vector3(rng.randf_range(-0.8, 0.8), rng.randf_range(-0.3, 0.6), rng.randf_range(-0.8, 0.8)), Vector3(rng.randf(), rng.randf(), rng.randf()))
		at = next
		heading = (heading + Vector3(rng.randf_range(-0.45, 0.45), rng.randf_range(-0.2, 0.2), rng.randf_range(-0.45, 0.45))).normalized()

# Punto pegado a una pared (lejos de las puertas), y hacia dónde queda el centro
static func _edge(rng: RandomNumberGenerator, inset: float) -> Array:
	var hx: float = Arena.HALF_X - inset
	var hz: float = Arena.HALF_Z - inset
	var side := rng.randi_range(0, 3)
	var along := rng.randf_range(5.0, 1.0 * (hx if side < 2 else hz) - 1.0) * (-1.0 if rng.randf() < 0.5 else 1.0)
	match side:
		0: return [Vector3(along, 0, -hz), Vector3(0, 0, 1)]
		1: return [Vector3(along, 0, hz), Vector3(0, 0, -1)]
		2: return [Vector3(-hx, 0, along), Vector3(1, 0, 0)]
	return [Vector3(hx, 0, along), Vector3(-1, 0, 0)]

static func build(parent: Node3D, arena: Node, coord: Vector2i, type: String) -> void:
	if type == "boss":
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(coord)) + 913
	var open := is_open(coord, type)
	var bag: Dictionary = {}
	var hx: float = Arena.HALF_X
	var hz: float = Arena.HALF_Z

	if not open:
		# techo de roca: solo se ve desde abajo
		var plane := PlaneMesh.new()
		plane.size = Vector2(hx * 2.0 + 5.0, hz * 2.0 + 5.0)
		plane.flip_faces = true
		_add(bag, "ceil", plane, Transform3D(Basis(), Vector3(0, CEIL, 0)))
		# paredes de la cueva por detrás de los muros
		for side in [-1.0, 1.0]:
			var base: float = 4.2 if side < 0.0 else 0.6
			_box(bag, "rock", Vector3(hx * 2.0 + 5.0, CEIL - base, 1.0), Vector3(0, (CEIL + base) * 0.5, side * (hz + 1.9)))
			_box(bag, "rock", Vector3(1.0, CEIL - 4.2, hz * 2.0 + 5.0), Vector3(side * (hx + 1.9), (CEIL + 4.2) * 0.5, 0))
		# estalactitas
		for i in 70:
			var p := Vector3(rng.randf_range(-hx + 1.0, hx - 1.0), CEIL, rng.randf_range(-hz + 1.0, hz - 1.0))
			_cone(bag, "rock", p, p - Vector3(0, rng.randf_range(1.0, 3.6), 0), rng.randf_range(0.35, 1.1), 0.02)
		# columnas de roca que unen los pilares con el techo
		for sp in arena.pillar_spots:
			_cone(bag, "rock", Vector3(sp.x, 8.4, sp.z), Vector3(sp.x, 10.6, sp.z), 1.25, 0.7)
			_cone(bag, "rock", Vector3(sp.x, 10.6, sp.z), Vector3(sp.x, CEIL, sp.z), 0.7, 1.9)

	# sombra pintada al pie de las cuatro paredes y de cada pilar
	for side in [[Vector3(0, 0, -hz + 2.0), 0.0, hx], [Vector3(0, 0, hz - 2.0), PI, hx],
			[Vector3(-hx + 2.0, 0, 0), PI / 2.0, hz], [Vector3(hx - 2.0, 0, 0), -PI / 2.0, hz]]:
		var strip := PlaneMesh.new()
		strip.size = Vector2(float(side[2]) * 2.0, 4.0)
		_add(bag, "p_wall", strip, Transform3D(Basis(Vector3.UP, side[1]), side[0] + Vector3(0, 0.062, 0)))
	for sp in arena.pillar_spots:
		_spot(bag, "p_shade", sp + Vector3(0.7, 0, 0.5), 6.0)
	# charcos de luz: claros de luna en el centro o antorchas cálidas
	for i in 7:
		var at := Vector3(rng.randf_range(-hx + 4.0, hx - 4.0), 0, rng.randf_range(-hz + 4.0, hz - 4.0))
		_spot(bag, "p_moon" if open else "p_warm", at, rng.randf_range(6.0, 11.0), 0.068)

	# ramas gigantes que salen de las paredes y raíces que bajan por ellas
	for i in rng.randi_range(9, 12):
		var e := _edge(rng, 0.3)
		var from: Vector3 = e[0] + Vector3(0, rng.randf_range(8.6, 11.0), 0)
		var into: Vector3 = e[1] + Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.1, 0.15), rng.randf_range(-0.5, 0.5))
		_branch(bag, rng, from, into, rng.randf_range(8.0, 15.0), rng.randf_range(0.5, 0.95), open)
		var foot: Vector3 = e[0] + e[1] * rng.randf_range(0.6, 2.2)
		_cone(bag, "bark", from, e[0] + e[1] * 0.4 + Vector3(0, 3.0, 0), 0.6, 0.4)
		_cone(bag, "bark", e[0] + e[1] * 0.4 + Vector3(0, 3.0, 0), Vector3(foot.x, 0.0, foot.z), 0.4, 0.1)

	# estalagmitas, rocas, cristales y hongos junto a las paredes
	for i in 34:
		var e := _edge(rng, rng.randf_range(0.5, 1.7))
		var p: Vector3 = e[0]
		var kind := rng.randi_range(0, 3)
		if kind < 2:
			_spot(bag, "p_shade", p + Vector3(0.4, 0, 0.3), rng.randf_range(2.4, 3.6))
		match kind:
			0:
				for k in 3:
					var q := p + Vector3(rng.randf_range(-0.8, 0.8), 0, rng.randf_range(-0.8, 0.8))
					_cone(bag, "rock", q, q + Vector3(0, rng.randf_range(0.7, 2.6), 0), rng.randf_range(0.25, 0.6), 0.02)
			1:
				for k in 4:
					_box(bag, "rock", Vector3.ONE * rng.randf_range(0.35, 1.0), p + Vector3(rng.randf_range(-1.0, 1.0), 0.25, rng.randf_range(-1.0, 1.0)), Vector3(rng.randf(), rng.randf(), rng.randf()))
			2:
				var color := "cyan" if rng.randf() < 0.5 else "violet"
				_spot(bag, "p_" + color, p, 5.5, 0.068)
				for k in 4:
					var lean := Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(0.7, 1.8), rng.randf_range(-0.6, 0.6))
					_cone(bag, color, p, p + lean, 0.18, 0.02, 4)
			3:
				for k in 4:
					var q := p + Vector3(rng.randf_range(-0.9, 0.9), 0, rng.randf_range(-0.9, 0.9))
					var tall := rng.randf_range(0.25, 0.7)
					_cone(bag, "stem", q, q + Vector3(0, tall, 0), 0.08, 0.06)
					_cone(bag, "cap", q + Vector3(0, tall, 0), q + Vector3(0, tall + 0.22, 0), 0.32, 0.03, 6)

	if open:
		var lawn := PlaneMesh.new()
		lawn.size = Vector2(hx * 2.0 + 0.4, hz * 2.0 + 0.4)
		_add(bag, "ground", lawn, Transform3D(Basis(), Vector3(0, 0.012, 0)))
		for i in 110:
			var p := Vector3(rng.randf_range(-hx + 1.0, hx - 1.0), 0.0, rng.randf_range(-hz + 1.0, hz - 1.0))
			_box(bag, "vine", Vector3(0.04, 0.34, 0.04), p + Vector3(0, 0.17, 0))
			_box(bag, "petal" if i % 3 else "violet", Vector3(0.18, 0.09, 0.18), p + Vector3(0, 0.37, 0), Vector3(0, rng.randf() * TAU, 0))
		_grass(parent, rng)

	for key in bag:
		var mi := MeshInstance3D.new()
		mi.mesh = bag[key].commit()
		mi.material_override = _mat(key)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)

# Pasto: una sola mata repetida muchas veces (MultiMesh, un solo dibujado)
static func _grass(parent: Node3D, rng: RandomNumberGenerator) -> void:
	if _tuft == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 5:
			var a := i * TAU / 5.0
			var base := Vector3(cos(a), 0, sin(a)) * 0.12
			var side := Vector3(-sin(a), 0, cos(a)) * 0.055
			for v in [[base - side, Color(0.10, 0.26, 0.12)], [base + side, Color(0.10, 0.26, 0.12)],
					[base * 2.3 + Vector3(0, 0.30 + (i % 2) * 0.14, 0), Color(0.45, 0.78, 0.30)]]:
				st.set_color(v[1])
				st.add_vertex(v[0])
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.vertex_color_use_as_albedo = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		st.set_material(m)
		_tuft = st.commit()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _tuft
	mm.instance_count = 2600
	for i in mm.instance_count:
		var pos := Vector3(rng.randf_range(-Arena.HALF_X, Arena.HALF_X), 0.01, rng.randf_range(-Arena.HALF_Z, Arena.HALF_Z))
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.35))
		mm.set_instance_transform(i, Transform3D(basis, pos))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	Ajustes.aplicar_pasto(mm)
	node.add_to_group("pasto")
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
