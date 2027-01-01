extends Node3D
# Jarrones, bombas recogibles y bombas lanzadas

var kind := "pickup"   # "pickup" o "thrown"
var main: Node = null
var _t := 0.0
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _spark: MeshInstance3D

static var _meshes: Dictionary = {}

static func _part(parent: Node3D, key: String, make: Callable, mat: Material, pos: Vector3) -> MeshInstance3D:
	if not _meshes.has(key):
		_meshes[key] = make.call()
	var mi := MeshInstance3D.new()
	mi.mesh = _meshes[key]
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func _cyl(top: float, bottom: float, h: float) -> Callable:
	return func():
		var m := CylinderMesh.new()
		m.top_radius = top
		m.bottom_radius = bottom
		m.height = h
		m.radial_segments = 7
		m.rings = 1
		return m

static var _jar_mesh: ArrayMesh = null

static func _build_jar_parts(root: Node3D) -> void:
	var clay := PS2Materials.make_flat_mat(Color(0.62, 0.30, 0.18), 0.8)
	var band := PS2Materials.make_flat_mat(Color(0.24, 0.10, 0.28), 0.8)
	_part(root, "j1", _cyl(0.34, 0.20, 0.34), clay, Vector3(0, 0.17, 0))
	_part(root, "j2", _cyl(0.15, 0.34, 0.30), clay, Vector3(0, 0.49, 0))
	_part(root, "j3", _cyl(0.355, 0.355, 0.07), band, Vector3(0, 0.34, 0))
	_part(root, "j4", _cyl(0.20, 0.15, 0.10), band, Vector3(0, 0.69, 0))

static func build_jar(root: Node3D) -> void:
	if _jar_mesh == null:
		var temp := Node3D.new()
		_build_jar_parts(temp)
		var tools: Dictionary = {}
		for p in temp.get_children():
			var mat: Material = p.material_override
			if not tools.has(mat):
				tools[mat] = SurfaceTool.new()
			tools[mat].append_from(p.mesh, 0, p.transform)
		_jar_mesh = ArrayMesh.new()
		for mat in tools:
			tools[mat].commit(_jar_mesh)
			_jar_mesh.surface_set_material(_jar_mesh.get_surface_count() - 1, mat)
		temp.free()
	var mi := MeshInstance3D.new()
	mi.mesh = _jar_mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)

static func build_bomb(root: Node3D) -> MeshInstance3D:
	var sphere := func():
		var m := SphereMesh.new()
		m.radius = 0.28
		m.height = 0.56
		m.radial_segments = 8
		m.rings = 4
		return m
	_part(root, "b1", sphere, PS2Materials.make_flat_mat(Color(0.10, 0.10, 0.15), 0.5), Vector3(0, 0.3, 0))
	_part(root, "b2", _cyl(0.07, 0.07, 0.14), PS2Materials.make_flat_mat(Color(0.55, 0.45, 0.30)), Vector3(0, 0.62, 0))
	return _part(root, "b3", _cyl(0.0, 0.09, 0.18), PS2Materials.make_unshaded(Color(1.0, 0.65, 0.15)), Vector3(0, 0.77, 0))

static func drop(parent: Node, pos: Vector3, main_node: Node) -> void:
	var b = load("res://scripts/bombs.gd").new()
	b.main = main_node
	parent.add_child(b)
	b.global_position = pos

static func toss(parent: Node, from: Vector3, to: Vector3, main_node: Node) -> void:
	var b = load("res://scripts/bombs.gd").new()
	b.main = main_node
	b.kind = "thrown"
	b._from = from
	b._to = to
	parent.add_child(b)
	b.global_position = from

func _ready() -> void:
	_spark = build_bomb(self)

func _process(delta: float) -> void:
	_t += delta
	_spark.scale = Vector3.ONE * (1.0 + sin(_t * 30.0) * 0.4)
	var p = main.player
	if not is_instance_valid(p):
		return
	if kind == "pickup":
		rotation.y += delta * 2.0
		position.y = 0.1 + sin(_t * 4.0) * 0.08
		if _t > 0.35 and Vector2(p.global_position.x - global_position.x, p.global_position.z - global_position.z).length() < 1.1:
			p.add_bomb()
			queue_free()
		return
	var k := minf(1.0, _t / 0.5)   # vuela en arco y luego chispea
	global_position = _from.lerp(_to, k) + Vector3(0, sin(k * PI) * 2.2, 0)
	if _t > 0.5:
		scale = Vector3.ONE * (1.0 + absf(sin(_t * 18.0)) * 0.25)
	if _t >= 1.2:
		main.bomb_explode(global_position)
		queue_free()
