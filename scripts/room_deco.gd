extends RefCounted
# Decoración por sala: todo se fusiona en una malla (2 superficies) y se guarda en caché

const THEMES := 6   # 0 cementerio, 1 bosque, 2 cripta, 3 armería, 4 ruinas, 5 guarida felina

var _v := [PackedVector3Array(), PackedVector3Array()]
var _n := [PackedVector3Array(), PackedVector3Array()]
var _c := [PackedColorArray(), PackedColorArray()]
var _i := [PackedInt32Array(), PackedInt32Array()]
var trees: Array[Vector3] = []

static var _cache: Dictionary = {}
static var _mats: Array = []
static var _prims: Dictionary = {}

static func clear_cache() -> void:
	_cache.clear()

func _add(prim: String, xf: Transform3D, col: Color, s := 0) -> void:
	if not _prims.has(prim):
		var m: PrimitiveMesh
		if prim == "box":
			m = BoxMesh.new()
		else:
			var cm := CylinderMesh.new()
			cm.top_radius = 0.0 if prim == "cone" else 0.5
			cm.bottom_radius = 0.5
			cm.height = 1.0
			cm.radial_segments = 6
			cm.rings = 1
			m = cm
		_prims[prim] = m.get_mesh_arrays()
	var a: Array = _prims[prim]
	var base: int = _v[s].size()
	var nb := xf.basis.inverse().transposed()
	for p in a[Mesh.ARRAY_VERTEX]:
		_v[s].append(xf * p)
		_c[s].append(col)
	for nn in a[Mesh.ARRAY_NORMAL]:
		_n[s].append((nb * nn).normalized())
	for idx in a[Mesh.ARRAY_INDEX]:
		_i[s].append(base + idx)

func box(size: Vector3, pos: Vector3, col: Color, yaw := 0.0, s := 0, roll := 0.0) -> void:
	_add("box", Transform3D(Basis.from_euler(Vector3(0, yaw, roll)) * Basis.from_scale(size), pos), col, s)

func cyl(r: float, h: float, pos: Vector3, col: Color, prim := "cyl", tilt := 0.0, s := 0) -> void:
	_add(prim, Transform3D(Basis(Vector3.BACK, tilt) * Basis.from_scale(Vector3(r * 2.0, h, r * 2.0)), pos), col, s)

func _floor_piece(theme: int, p: Vector3, r: RandomNumberGenerator) -> void:
	var yaw := r.randf() * TAU
	match theme:
		0:   # lápida y tierra removida
			box(Vector3(1.0, 0.04, 1.7), p + Vector3(0, 0.02, 0.8), Color(0.2, 0.13, 0.09))
			box(Vector3(0.8, 1.0, 0.22), p + Vector3(0, 0.5, 0), Color(0.45, 0.46, 0.5), 0.0, 0, r.randf_range(-0.15, 0.15))
		1:   # pasto, flores y hongos
			for k in 6:
				var o := Vector3(r.randf_range(-0.6, 0.6), 0, r.randf_range(-0.6, 0.6))
				cyl(0.07, 0.4, p + o + Vector3(0, 0.2, 0), Color(0.22, 0.45, 0.16), "cone")
			cyl(0.07, 0.25, p + Vector3(0.5, 0.12, 0), Color(0.85, 0.8, 0.65))
			cyl(0.22, 0.18, p + Vector3(0.5, 0.33, 0), Color(0.8, 0.15, 0.12), "cone")
		2:   # calavera y velas
			box(Vector3(0.34, 0.28, 0.3), p + Vector3(0, 0.14, 0), Color(0.85, 0.82, 0.68), yaw)
			for k in 3:
				var o := Vector3(cos(yaw + k) * 0.5, 0, sin(yaw + k) * 0.5)
				cyl(0.06, 0.2 + k * 0.08, p + o + Vector3(0, 0.1 + k * 0.04, 0), Color(0.9, 0.85, 0.7))
				cyl(0.05, 0.14, p + o + Vector3(0, 0.27 + k * 0.08, 0), Color(1.0, 0.65, 0.15), "cone", 0.0, 1)
		3:   # barril y caja de armas
			cyl(0.45, 0.9, p + Vector3(0, 0.45, 0), Color(0.42, 0.25, 0.12))
			for y in [0.2, 0.7]:
				cyl(0.47, 0.08, p + Vector3(0, y, 0), Color(0.3, 0.3, 0.34))
			box(Vector3(0.12, 0.05, 1.3), p + Vector3(0.8, 0.04, 0), Color(0.7, 0.72, 0.78), yaw)
		4:   # escombros y grietas
			for k in 5:
				var s := r.randf_range(0.15, 0.55)
				box(Vector3(s, s * 0.7, s), p + Vector3(r.randf_range(-0.8, 0.8), s * 0.3, r.randf_range(-0.8, 0.8)), Color(0.38, 0.36, 0.42), r.randf() * TAU)
			for k in 3:
				box(Vector3(0.9, 0.01, 0.07), p + Vector3(k * 0.6 - 0.6, 0.03, sin(k * 2.0) * 0.3), Color(0.05, 0.04, 0.07), yaw * 0.2 + k)
		5:   # alfombra, ovillo y espinas de pescado
			box(Vector3(2.0, 0.02, 1.3), p + Vector3(0, 0.02, 0), Color(0.55, 0.12, 0.2), yaw)
			box(Vector3(1.6, 0.025, 0.95), p + Vector3(0, 0.025, 0), Color(0.8, 0.6, 0.25), yaw)
			cyl(0.26, 0.4, p + Vector3(0.9, 0.2, 0.5), Color(0.9, 0.35, 0.6))
			box(Vector3(0.7, 0.05, 0.05), p + Vector3(-0.8, 0.05, -0.6), Color(0.9, 0.9, 0.85))
			for k in 4:
				box(Vector3(0.05, 0.05, 0.3), p + Vector3(-1.05 + k * 0.16, 0.05, -0.6), Color(0.9, 0.9, 0.85))

func _scale_from(s: int, first: int, center: Vector3, k: float) -> void:
	for idx in range(first, _v[s].size()):
		_v[s][idx] = center + (_v[s][idx] - center) * k

# p = punto sobre la pared; side: 0 norte, 1 oeste, 2 este
func _wall_piece(theme: int, p: Vector3, side: int) -> void:
	var yaw: float = [0.0, PI * 0.5, -PI * 0.5][side]
	var b := Basis(Vector3.UP, yaw)
	var part := func(size: Vector3, off: Vector3, col: Color, s := 0, roll := 0.0) -> void:
		box(size, p + b * off, col, yaw, s, roll)
	match theme:
		0, 2:   # antorcha
			part.call(Vector3(0.36, 0.55, 0.08), Vector3(0, 1.15, 0.03), Color(0.2, 0.2, 0.24))   # placa en el muro
			part.call(Vector3(0.22, 0.12, 0.16), Vector3(0, 1.1, 0.09), Color(0.3, 0.3, 0.34))    # soporte
			part.call(Vector3(0.14, 0.6, 0.14), Vector3(0, 1.2, 0.15), Color(0.35, 0.2, 0.1))
			part.call(Vector3(0.26, 0.34, 0.26), Vector3(0, 1.65, 0.15), Color(1.0, 0.5, 0.1), 1)
			part.call(Vector3(0.12, 0.22, 0.12), Vector3(0, 1.9, 0.15), Color(1.0, 0.85, 0.3), 1)
		1:   # enredaderas
			for k in 9:
				part.call(Vector3(0.32, 0.3, 0.14), Vector3(sin(k * 1.7) * 0.45, 2.2 - k * 0.22, 0.08), Color(0.16, 0.4 + 0.03 * (k % 3), 0.14))
		3:   # escudo con espadas cruzadas
			part.call(Vector3(0.14, 1.6, 0.08), Vector3(0, 1.25, 0.06), Color(0.75, 0.77, 0.82), 0, 0.75)
			part.call(Vector3(0.14, 1.6, 0.08), Vector3(0, 1.25, 0.08), Color(0.75, 0.77, 0.82), 0, -0.75)
			part.call(Vector3(0.75, 0.85, 0.12), Vector3(0, 1.25, 0.15), Color(0.55, 0.12, 0.14))
			part.call(Vector3(0.18, 0.55, 0.14), Vector3(0, 1.25, 0.17), Color(0.85, 0.68, 0.25))
		4:   # cadenas
			for x in [-0.45, 0.45]:
				for k in 7:
					part.call(Vector3(0.16 if k % 2 else 0.08, 0.18, 0.08), Vector3(x, 2.1 - k * 0.19, 0.08), Color(0.5, 0.5, 0.55))
		5:   # estandarte con gato
			part.call(Vector3(1.1, 1.5, 0.08), Vector3(0, 1.3, 0.06), Color(0.3, 0.15, 0.45))
			part.call(Vector3(0.55, 0.42, 0.06), Vector3(0, 1.3, 0.12), Color(0.95, 0.75, 0.3))
			for x in [-0.19, 0.19]:
				part.call(Vector3(0.17, 0.2, 0.06), Vector3(x, 1.6, 0.12), Color(0.95, 0.75, 0.3))
				part.call(Vector3(0.09, 0.09, 0.04), Vector3(x * 0.7, 1.36, 0.17), Color(0.1, 0.1, 0.1))

func _tree(p: Vector3) -> void:
	trees.append(p)
	cyl(0.4, 2.2, p + Vector3(0, 1.1, 0), Color(0.33, 0.2, 0.1))
	for k in 3:
		cyl(1.5 - k * 0.35, 1.2, p + Vector3(0, 2.3 + k * 0.7, 0), Color(0.13, 0.32 + k * 0.05, 0.18), "cone")

func _dead_tree(p: Vector3) -> void:
	trees.append(p)
	var bark := Color(0.22, 0.15, 0.13)
	cyl(0.3, 2.6, p + Vector3(0, 1.3, 0), bark)
	cyl(0.12, 1.4, p + Vector3(0.45, 2.4, 0), bark, "cyl", -0.9)
	cyl(0.1, 1.2, p + Vector3(-0.38, 2.9, 0), bark, "cyl", 0.8)

static func build(parent: Node3D, key: int, theme: int) -> void:
	if _mats.is_empty():
		for unshaded in [false, true]:
			var m := StandardMaterial3D.new()
			m.vertex_color_use_as_albedo = true
			m.vertex_color_is_srgb = true
			m.roughness = 0.9
			if unshaded:
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_mats.append(m)
	if not _cache.has(key):
		var d = load("res://scripts/room_deco.gd").new()
		var r := RandomNumberGenerator.new()
		r.seed = key
		var spots: Array[Vector3] = []
		var ahx: float = Arena.active_half_x - 12.5
		var ahz: float = Arena.active_half_z - 8.5
		for attempt in 60:
			if spots.size() >= 11: break
			# franja exterior de la sala, sin tapar las puertas
			var p := Vector3(r.randf_range(-ahx, ahx), 0, r.randf_range(-ahz, ahz - 0.5))
			if absf(p.x) < 13.0 and absf(p.z) < 8.0 and spots.size() > 3: continue
			if (absf(p.x) < 4.0 and absf(p.z) > 7.0) or (absf(p.z) < 4.0 and absf(p.x) > 13.0) or p.length() < 5.0: continue
			if spots.any(func(q): return q.distance_to(p) < 3.2): continue
			spots.append(p)
			var first: int = d._v[0].size()
			var first_glow: int = d._v[1].size()
			d._floor_piece(theme if spots.size() % 3 != 0 else 4, p, r)
			d._scale_from(0, first, p, 1.4)
			d._scale_from(1, first_glow, p, 1.4)
		# manchas de suelo propias de cada tema (musgo, tierra, cera, óxido, polvo, alfombra)
		var tint: Color = [Color(0.22, 0.15, 0.11), Color(0.14, 0.30, 0.13), Color(0.27, 0.17, 0.30), Color(0.30, 0.19, 0.12), Color(0.22, 0.22, 0.27), Color(0.38, 0.13, 0.20)][theme]
		for patch in 6:
			var c := Vector3(r.randf_range(-ahx, ahx), 0, r.randf_range(-ahz, ahz))
			for k in 6:
				d.box(Vector3(r.randf_range(0.8, 2.2), 0.004, r.randf_range(0.8, 2.2)), c + Vector3(r.randf_range(-1.4, 1.4), 0.003 + k * 0.0012, r.randf_range(-1.4, 1.4)), tint.darkened(r.randf() * 0.2))
		# justo sobre la cara interior de las paredes
		var wx: float = Arena.active_half_x
		var wz: float = Arena.active_half_z
		for x in [-wx + 5.0, -wx + 13.0, -wx + 21.0, wx - 21.0, wx - 13.0, wx - 5.0]:
			if r.randf() < 0.75:
				d._wall_piece(theme, Vector3(x, 0, -(wz + 0.1)), 0)
		for z in [-wz + 7.0, -wz + 14.0, wz - 14.0, wz - 7.0]:
			d._wall_piece(theme, Vector3(-(wx + 0.1), 0, z), 1)
			d._wall_piece(theme, Vector3(wx + 0.1, 0, z), 2)
		if theme == 1 or theme == 0 or r.randf() < 0.25:
			for c in [Vector3(-16.0, 0, -8.5), Vector3(16.0, 0, -8.5), Vector3(15.5, 0, 7.0), Vector3(-15.5, 0, 4.5)]:
				if r.randf() < 0.65:
					if theme == 1: d._tree(c)
					else: d._dead_tree(c)
		var mesh := ArrayMesh.new()
		for s in 2:
			if d._v[s].is_empty(): continue
			var a: Array = []
			a.resize(Mesh.ARRAY_MAX)
			a[Mesh.ARRAY_VERTEX] = d._v[s]
			a[Mesh.ARRAY_NORMAL] = d._n[s]
			a[Mesh.ARRAY_COLOR] = d._c[s]
			a[Mesh.ARRAY_INDEX] = d._i[s]
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			mesh.surface_set_material(mesh.get_surface_count() - 1, _mats[s])
		_cache[key] = [mesh, d.trees]
	var mi := MeshInstance3D.new()
	mi.mesh = _cache[key][0]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	for t in _cache[key][1]:
		var body := StaticBody3D.new()
		body.add_to_group("walls")
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(0.8, 3.0, 0.8)
		col.shape = shape
		col.position.y = 1.5
		body.position = t
		body.add_child(col)
		parent.add_child(body)
