extends RefCounted
# Una puerta distinta por tipo de sala (malla única con color por vértice). +Z mira hacia la sala.

static var _cache: Dictionary = {}
static var _mats: Array = []
static var _arr: Dictionary = {}

var _st: Array = []

func _add(prim: String, xf: Transform3D, col: Color, glow: bool) -> void:
	if not _arr.has(prim):
		var m: PrimitiveMesh
		if prim == "box":
			m = BoxMesh.new()
		else:
			var c := CylinderMesh.new()
			c.top_radius = 0.0 if prim == "cone" else 0.5
			c.bottom_radius = 0.5
			c.height = 1.0
			c.radial_segments = 6
			c.rings = 1
			m = c
		_arr[prim] = m.get_mesh_arrays()
	var a: Array = _arr[prim]
	var nb := xf.basis.inverse().transposed()
	var st: SurfaceTool = _st[1 if glow else 0]
	for i in a[Mesh.ARRAY_INDEX]:
		st.set_color(col)
		st.set_normal((nb * a[Mesh.ARRAY_NORMAL][i]).normalized())
		st.add_vertex(xf * a[Mesh.ARRAY_VERTEX][i])

func box(size: Vector3, pos: Vector3, col: Color, roll := 0.0, glow := false) -> void:
	_add("box", Transform3D(Basis(Vector3.BACK, roll) * Basis.from_scale(size), pos), col, glow)

func cone(r: float, h: float, pos: Vector3, col: Color, roll := 0.0, glow := false) -> void:
	_add("cone", Transform3D(Basis(Vector3.BACK, roll) * Basis.from_scale(Vector3(r * 2.0, h, r * 2.0)), pos), col, glow)

func _commit() -> ArrayMesh:
	if _mats.is_empty():
		for unshaded in [false, true]:
			var m := StandardMaterial3D.new()
			m.vertex_color_use_as_albedo = true
			m.vertex_color_is_srgb = true
			m.roughness = 0.85
			if unshaded:
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_mats.append(m)
	var mesh := ArrayMesh.new()
	for s in 2:
		_st[s].commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, _mats[s])
	return mesh

# low = puerta sur, baja para no tapar la cámara
static func get_mesh(kind: String, low: bool) -> ArrayMesh:
	var key := "%s%s" % [kind, low]
	if _cache.has(key):
		return _cache[key]
	var d = load("res://scripts/door_art.gd").new()
	for i in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		d._st.append(st)
	d._build(kind, 0.42 if low else 1.0, low)
	_cache[key] = d._commit()
	return _cache[key]

func _pillars(x: float, h: float, w: float, col: Color, cap: Color) -> void:
	for s in [-1.0, 1.0]:
		box(Vector3(w, h, 1.1), Vector3(s * x, h * 0.5, 0.25), col)
		box(Vector3(w + 0.3, 0.3, 1.4), Vector3(s * x, h, 0.25), cap)
		box(Vector3(w + 0.3, 0.35, 1.4), Vector3(s * x, 0.17, 0.25), cap)

func _build(kind: String, k: float, low: bool) -> void:
	var bone := Color(0.88, 0.83, 0.68)
	var gold := Color(0.93, 0.72, 0.28)
	match kind:
		"combat":   # hierro con pinchos y trapos rojos
			_pillars(2.9, 3.2 * k, 0.8, Color(0.28, 0.25, 0.30), Color(0.16, 0.14, 0.18))
			for s in [-1.0, 1.0]:
				box(Vector3(0.6, 1.3 * k, 0.08), Vector3(s * 2.9, 2.1 * k, 0.86), Color(0.55, 0.07, 0.10))
				cone(0.25, 0.8 * k, Vector3(s * 2.9, 3.6 * k, 0.25), Color(0.55, 0.55, 0.62))
			if not low:
				box(Vector3(6.4, 0.45, 0.9), Vector3(0, 3.35, 0.25), Color(0.20, 0.18, 0.23))
				for i in 9:
					cone(0.13, 0.5, Vector3(-2.2 + i * 0.55, 2.95, 0.6), Color(0.6, 0.6, 0.68), PI)
		"treasure":   # arco de oro y monedas
			_pillars(2.9, 3.6 * k, 0.9, Color(0.46, 0.30, 0.12), gold)
			for s in [-1.0, 1.0]:
				box(Vector3(0.55, 0.55, 0.2), Vector3(s * 2.9, 2.2 * k, 0.85), Color(0.85, 0.35, 1.0), PI * 0.25, true)
				for i in 8:
					box(Vector3(0.3, 0.12, 0.3), Vector3(s * (2.5 + (i % 3) * 0.35), 0.06 + (i % 2) * 0.12, 1.1 + (i % 4) * 0.2), gold)
			if not low:
				for i in 9:
					box(Vector3(0.8, 0.5, 1.0), Vector3(-2.6 + i * 0.65, 3.75 + sin(i / 8.0 * PI) * 1.0, 0.25), gold)
				box(Vector3(1.0, 1.0, 0.25), Vector3(0, 4.85, 0.9), Color(0.85, 0.35, 1.0), PI * 0.25, true)
		"shrine":   # santuario claro con velas
			_pillars(2.9, 3.5 * k, 0.7, Color(0.80, 0.76, 0.66), Color(0.62, 0.55, 0.40))
			for s in [-1.0, 1.0]:
				for i in 3:
					var p := Vector3(s * (2.2 + i * 0.45), 0, 1.3 - i * 0.2)
					box(Vector3(0.14, 0.4 + i * 0.15, 0.14), p + Vector3(0, 0.2 + i * 0.07, 0), bone)
					cone(0.09, 0.25, p + Vector3(0, 0.55 + i * 0.15, 0), Color(1.0, 0.7, 0.2), 0.0, true)
				cone(0.35, 1.0 * k, Vector3(s * 2.9, 4.1 * k, 0.25), Color(0.35, 0.95, 1.0), 0.0, true)
			if not low:
				box(Vector3(6.6, 0.4, 1.0), Vector3(0, 3.75, 0.25), Color(0.80, 0.76, 0.66))
				for i in 5:
					box(Vector3(4.8 - i, 0.28, 0.9), Vector3(0, 4.05 + i * 0.27, 0.25), Color(0.72, 0.66, 0.52))
				box(Vector3(0.5, 0.5, 0.2), Vector3(0, 4.45, 0.75), Color(1.0, 0.85, 0.35), PI * 0.25, true)
		"start":   # piedra con musgo
			_pillars(2.9, 2.8 * k, 1.0, Color(0.34, 0.37, 0.40), Color(0.20, 0.40, 0.20))
			if not low:
				box(Vector3(6.8, 0.6, 1.0), Vector3(0, 3.1, 0.25), Color(0.30, 0.33, 0.36))
				for i in 14:
					box(Vector3(0.3, 0.3 + (i % 3) * 0.3, 0.15), Vector3(-2.9 + i * 0.45, 2.75 - (i % 3) * 0.15, 0.8), Color(0.18, 0.45, 0.18))
		"boss":   # gigantesca
			var stone := Color(0.15, 0.10, 0.15)
			var blood := Color(0.55, 0.04, 0.08)
			for s in [-1.0, 1.0]:
				box(Vector3(2.6, 9.0 * k, 2.0), Vector3(s * 4.6, 4.5 * k, 0.1), stone)
				box(Vector3(3.0, 0.6, 2.4), Vector3(s * 4.6, 0.3, 0.1), blood)
				box(Vector3(3.0, 0.5, 2.4), Vector3(s * 4.6, 9.0 * k, 0.1), blood)
				cone(1.6, 3.4 * k, Vector3(s * 4.6, 10.8 * k, 0.1), blood)
				cone(0.6, 1.5 * k, Vector3(s * 4.6, 5.3 * k, 1.5), Color(1.0, 0.2, 0.06), 0.0, true)
				cone(0.3, 0.9 * k, Vector3(s * 4.6, 5.0 * k, 1.75), Color(1.0, 0.8, 0.2), 0.0, true)
				for j in 9:
					box(Vector3(0.35, 0.42 * k, 0.18), Vector3(s * 3.2, (4.4 - j * 0.48) * k, 1.0), Color(0.55, 0.55, 0.6))
				for j in 3:
					cone(0.35, 1.6 * k, Vector3(s * (3.6 + j), (8.0 - j * 2.4) * k, 1.2), bone, -s * 1.2)
			if not low:
				box(Vector3(12.0, 1.8, 1.8), Vector3(0, 7.0, 0.1), stone)
				box(Vector3(3.4, 2.8, 1.4), Vector3(0, 8.6, 0.9), bone)   # calavera
				box(Vector3(2.0, 1.1, 1.2), Vector3(0, 6.9, 1.0), bone)
				for s in [-1.0, 1.0]:
					box(Vector3(0.85, 0.75, 0.2), Vector3(s * 0.8, 8.7, 1.65), Color(1.0, 0.06, 0.08), s * 0.3, true)
					cone(0.6, 3.6, Vector3(s * 2.8, 10.2, 0.9), bone, -s * 1.0)
				for i in 8:
					box(Vector3(0.18, 0.55, 0.15), Vector3(-0.85 + i * 0.24, 6.5, 1.62), Color(0.1, 0.05, 0.08))
				for i in 11:
					cone(0.28, 1.2, Vector3(-3.0 + i * 0.6, 5.6, 0.7), bone, PI)
			box(Vector3(4.2, 0.012, 6.0), Vector3(0, 0.012, 3.3), Color(0.42, 0.02, 0.06))
		"cracked":   # grietas: se abre con una bomba
			var dark := Color(0.03, 0.02, 0.04)
			var h := 2.3 * k + 0.2
			for i in 9:
				box(Vector3(0.8, 0.36 * k + 0.1, 0.12), Vector3(-1.7 + (i % 5) * 0.85, 0.3 + (i / 5) * h * 0.45, 0.45), Color(0.40, 0.33, 0.30).darkened((i % 3) * 0.15))
			var y := h
			var x := 0.0
			for i in 6:
				var nx := x + (0.45 if i % 2 == 0 else -0.35)
				var ny := y - h / 6.0
				var mid := Vector3((x + nx) * 0.5, (y + ny) * 0.5, 0.54)
				box(Vector3(0.11, Vector2(nx - x, ny - y).length() + 0.08, 0.06), mid, dark, -atan2(nx - x, y - ny) * -1.0)
				box(Vector3(0.6, 0.07, 0.06), mid + Vector3(0.35 if i % 2 == 0 else -0.35, 0, 0), dark, 0.5 if i % 2 == 0 else -0.5)
				x = nx
				y = ny
			for i in 5:
				box(Vector3(0.3, 0.22, 0.3), Vector3(-1.1 + i * 0.55, 0.11, 0.85 + (i % 2) * 0.2), Color(0.35, 0.30, 0.28))
