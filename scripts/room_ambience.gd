extends RefCounted
# Ambiente por sala: estatuas guardianas, rayos de luz y rincones oscuros.

static var statue_spots: Array[Vector3] = []
static var _statue: ArrayMesh = null
static var _stone: Material = null
static var _eyes: Material = null
static var _ray: CylinderMesh = null
static var _ray_mat: StandardMaterial3D = null
static var _pool_mat: StandardMaterial3D = null
static var _dark_mats: Array = []

static func _blob(color: Color, additive: bool) -> StandardMaterial3D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([color, Color(color, color.a * 0.85), Color(color, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = tex
	return m

static func _prepare() -> void:
	if _statue != null:
		return
	# gato guardián de piedra sobre un pedestal (una sola malla)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in [[Vector3(1.6, 0.35, 1.6), Vector3(0, 0.17, 0)], [Vector3(1.2, 0.8, 1.2), Vector3(0, 0.75, 0)],
			[Vector3(1.45, 0.2, 1.45), Vector3(0, 1.25, 0)], [Vector3(0.85, 1.0, 0.7), Vector3(0, 1.85, -0.05)],
			[Vector3(0.95, 0.75, 0.75), Vector3(0, 2.72, 0.05)], [Vector3(0.24, 0.36, 0.2), Vector3(-0.3, 3.25, 0.05)],
			[Vector3(0.24, 0.36, 0.2), Vector3(0.3, 3.25, 0.05)], [Vector3(0.22, 0.8, 0.22), Vector3(-0.22, 1.75, 0.42)],
			[Vector3(0.22, 0.8, 0.22), Vector3(0.22, 1.75, 0.42)], [Vector3(0.12, 2.6, 0.12), Vector3(0.68, 2.6, 0.2)],
			[Vector3(0.5, 0.14, 0.14), Vector3(0.68, 3.55, 0.2)]]:
		var box := BoxMesh.new()
		box.size = p[0]
		st.append_from(box, 0, Transform3D(Basis(), p[1]))
	_statue = st.commit()
	_stone = PS2Materials.get_mat("stone_pillar")
	_eyes = PS2Materials.make_unshaded(Color(0.3, 1.0, 0.9))
	_ray = CylinderMesh.new()
	_ray.top_radius = 0.45
	_ray.bottom_radius = 1.9
	_ray.height = 10.0
	_ray.radial_segments = 8
	_ray.rings = 1
	_ray.cap_top = false
	_ray.cap_bottom = false
	_ray_mat = StandardMaterial3D.new()
	_ray_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ray_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ray_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_ray_mat.cull_mode = BaseMaterial3D.CULL_BACK
	_ray_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_ray_mat.albedo_color = Color(1.0, 0.85, 0.5, 0.09)
	_pool_mat = _blob(Color(1.0, 0.80, 0.42, 0.34), true)
	_dark_mats = [_blob(Color(0.0, 0.0, 0.03, 0.85), false), _blob(Color(0.0, 0.0, 0.03, 0.40), false)]

static func _mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	parent.add_child(mi)
	return mi

# Junta todas las manchas del mismo material en una sola malla (un dibujado)
static func _flat(batch: Dictionary, size: float, mat: Material, pos: Vector3) -> void:
	var quad := PlaneMesh.new()
	quad.size = Vector2(size, size)
	if not batch.has(mat):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		batch[mat] = st
	batch[mat].append_from(quad, 0, Transform3D(Basis(), pos))

static func build(parent: Node3D, arena: Node, coord: Vector2i, type: String) -> void:
	statue_spots.clear()
	if type == "boss":
		return
	_prepare()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(coord)) + 77
	var batch: Dictionary = {}

	# 2 a 4 estatuas, mirando al centro
	var spots := [Vector3(-23, 0, -13), Vector3(23, 0, -13), Vector3(-23, 0, 11), Vector3(23, 0, 11), Vector3(-9, 0, -15), Vector3(9, 0, -15)]
	var wanted := rng.randi_range(2, 4)
	while wanted > 0 and not spots.is_empty():
		var pos: Vector3 = spots.pop_at(rng.randi_range(0, spots.size() - 1))
		if arena.is_blocked(pos, 1.0):
			continue
		wanted -= 1
		statue_spots.append(pos)
		var statue := StaticBody3D.new()
		statue.collision_layer = 1
		statue.position = pos
		statue.rotation.y = atan2(-pos.x, -pos.z)
		parent.add_child(statue)
		_mesh(statue, _statue, _stone, Vector3.ZERO)
		for side in [-1.0, 1.0]:
			var eye := BoxMesh.new()
			eye.size = Vector3(0.16, 0.1, 0.05)
			_mesh(statue, eye, _eyes, Vector3(side * 0.22, 2.8, 0.45))
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.5, 3.0, 1.5)
		shape.shape = box
		shape.position.y = 1.5
		statue.add_child(shape)

	# rayos de luz que entran del techo
	for i in (0 if type == "start" else rng.randi_range(2, 3)):   # en el inicio alumbra la luna
		var at := Vector3(rng.randf_range(-22.0, 22.0), 0, rng.randf_range(-13.0, 12.0))
		if not batch.has(_ray_mat):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			batch[_ray_mat] = st
		batch[_ray_mat].append_from(_ray, 0, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(11.0)), at + Vector3(0, 4.8, -0.9)))
		_flat(batch, 6.0, _pool_mat, at + Vector3(0, 0.06, 0))

	# rincones oscuros
	var corners := [Vector3(-25, 0, -15), Vector3(25, 0, -15), Vector3(-25, 0, 14), Vector3(25, 0, 14), Vector3(-14, 0, 2), Vector3(14, 0, -3)]
	for i in rng.randi_range(3, 4):
		var dark: Vector3 = corners.pop_at(rng.randi_range(0, corners.size() - 1))
		var size := rng.randf_range(13.0, 18.0)
		# solo la sombra del piso: la capa flotante costaba mucho relleno
		_flat(batch, size, _dark_mats[0], dark + Vector3(0, 0.05 + i * 0.002, 0))
	for mat in batch:
		_mesh(parent, batch[mat].commit(), mat, Vector3.ZERO)

# True si ahí hay un pilar, un muro o una estatua
static func blocked(arena: Node, pos: Vector3, radius: float) -> bool:
	for s in statue_spots:
		if Vector2(pos.x - s.x, pos.z - s.z).length() < 1.3 + radius:
			return true
	return arena.is_blocked(pos, radius)
