extends Node3D
class_name GoreEffect

# ==============================================================================
# GORE 3D LOW-POLY ESTILO PS2 (Charcos en suelo + trozos/huesos/plumas con física)
# ==============================================================================

class GorePiece:
	var mesh: MeshInstance3D
	var vel: Vector3
	var rot_vel: Vector3
	var gravity: float
	var size: float
	var settled: bool = false
	var is_feather: bool = false
	var is_bone: bool = false
	var col: Color

var _pieces: Array[GorePiece] = []
var _all_settled: bool = false
var _lifetime: float = 0.0
var _max_lifetime: float = 5.5
var _is_fading: bool = false

func setup_dog(p_pos: Vector3) -> void:
	global_position = Vector3(p_pos.x, 0.0, p_pos.z)
	_max_lifetime = 4.5

	var blood_cols = [Color("#7a0208"), Color("#a80018"), Color("#cc142c"), Color("#4f0004")]
	var meat_cols = [Color("#540611"), Color("#7d1122"), Color("#a01d32")]

	# Charcos en el suelo
	_spawn_pool(Vector3.ZERO, 0.85, blood_cols[0], 0.025)
	for _i in range(2):
		var off = Vector3(randf_range(-0.7, 0.7), 0.0, randf_range(-0.7, 0.7))
		_spawn_pool(off, randf_range(0.30, 0.55), blood_cols.pick_random(), 0.028 + randf() * 0.008)

	# 6 gotas de sangre 3D
	for _i in range(6):
		var ang = randf_range(0.0, TAU)
		var spd = randf_range(2.2, 5.2)
		_spawn_piece(Vector3(0, 0.45, 0), Vector3(cos(ang) * spd, randf_range(2.8, 5.5), sin(ang) * spd), randf_range(0.11, 0.20), blood_cols.pick_random(), 15.0, false, false)

	# 2 trozos de carne
	for _i in range(2):
		var ang = randf_range(0.0, TAU)
		_spawn_piece(Vector3(0, 0.5, 0), Vector3(cos(ang) * randf_range(1.6, 3.6), randf_range(3.8, 6.2), sin(ang) * randf_range(1.6, 3.6)), randf_range(0.22, 0.34), meat_cols.pick_random(), 17.0, false, false)

func setup_boss(p_pos: Vector3) -> void:
	global_position = Vector3(p_pos.x, 0.0, p_pos.z)
	_max_lifetime = 14.0

	var blood_cols = [Color("#5a0004"), Color("#960015"), Color("#c90826"), Color("#eb223b")]
	var meat_cols = [Color("#3b000a"), Color("#6b0d1e"), Color("#9e1c31")]

	# Gigantesco charco central + satélites
	_spawn_pool(Vector3.ZERO, 2.7, blood_cols[0], 0.030)
	for _i in range(5):
		var ang = randf_range(0.0, TAU)
		var d = randf_range(0.9, 3.1)
		_spawn_pool(Vector3(cos(ang) * d, 0.0, sin(ang) * d), randf_range(0.7, 1.5), blood_cols.pick_random(), 0.032 + randf() * 0.012)

	# 14 gotas
	for _i in range(14):
		var ang = randf_range(0.0, TAU)
		var spd = randf_range(3.5, 9.0)
		_spawn_piece(Vector3(randf_range(-0.4, 0.4), 1.4, randf_range(-0.4, 0.4)), Vector3(cos(ang) * spd, randf_range(4.0, 9.5), sin(ang) * spd), randf_range(0.18, 0.34), blood_cols.pick_random(), 16.0, false, false)

	# 5 trozos de carne
	for _i in range(5):
		var ang = randf_range(0.0, TAU)
		_spawn_piece(Vector3(0, 1.3, 0), Vector3(cos(ang) * randf_range(2.5, 6.2), randf_range(5.0, 9.0), sin(ang) * randf_range(2.5, 6.2)), randf_range(0.36, 0.58), meat_cols.pick_random(), 18.0, false, false)

	# 4 huesos
	for _i in range(4):
		var ang = randf_range(0.0, TAU)
		_spawn_piece(Vector3(0, 1.5, 0), Vector3(cos(ang) * randf_range(2.0, 5.5), randf_range(5.5, 9.5), sin(ang) * randf_range(2.0, 5.5)), randf_range(0.42, 0.62), Color("#efe6d8"), 19.0, false, true)

	# 7 plumas celestiales cayendo lentamente
	for _i in range(7):
		var ang = randf_range(0.0, TAU)
		_spawn_piece(Vector3(randf_range(-0.9, 0.9), 2.2, randf_range(-0.9, 0.9)), Vector3(cos(ang) * randf_range(1.2, 4.0), randf_range(2.5, 5.2), sin(ang) * randf_range(1.2, 4.0)), randf_range(0.45, 0.72), Color("#fff6e0"), 3.2, true, false)

static var _pool_mesh: CylinderMesh = null
static var _piece_box_mesh: BoxMesh = null
static var _bone_mesh: BoxMesh = null
static var _feather_mesh: BoxMesh = null
static var _mat_cache: Dictionary = {}
# Pool de MeshInstance3D reutilizables para evitar new() en cada muerte
static var _mi_pool: Array[MeshInstance3D] = []
static var _mi_pool_max: int = 32

static func _acquire_mi() -> MeshInstance3D:
	if _mi_pool.size() > 0:
		return _mi_pool.pop_back()
	var mi = MeshInstance3D.new()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

static func _release_mi(mi: MeshInstance3D) -> void:
	if _mi_pool.size() < _mi_pool_max and is_instance_valid(mi):
		if mi.get_parent() != null:
			mi.get_parent().remove_child(mi)
		_mi_pool.push_back(mi)

static func _get_gore_mat(col: Color) -> StandardMaterial3D:
	var key = col.to_rgba32()
	if not _mat_cache.has(key):
		_mat_cache[key] = PS2Materials.make_unshaded(col)
	return _mat_cache[key]

static func warm_up() -> void:
	if _pool_mesh == null:
		_pool_mesh = CylinderMesh.new()
		_pool_mesh.top_radius = 1.0
		_pool_mesh.bottom_radius = 1.0
		_pool_mesh.height = 0.02
		_pool_mesh.radial_segments = 6
	if _piece_box_mesh == null:
		_piece_box_mesh = BoxMesh.new()
		_piece_box_mesh.size = Vector3(1.0, 0.85, 1.0)
	if _bone_mesh == null:
		_bone_mesh = BoxMesh.new()
		_bone_mesh.size = Vector3(0.24, 0.24, 1.0)
	if _feather_mesh == null:
		_feather_mesh = BoxMesh.new()
		_feather_mesh.size = Vector3(0.32, 0.04, 1.0)
	for c in [Color("#7a0208"), Color("#a80018"), Color("#cc142c"), Color("#4f0004"), Color("#540611"), Color("#7d1122"), Color("#a01d32")]:
		_get_gore_mat(c)
	# Pre-poblar el pool con nodos listos
	for _i in range(24):
		var mi = MeshInstance3D.new()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_mi_pool.push_back(mi)

func _spawn_pool(pos: Vector3, radius: float, col: Color, y_off: float) -> void:
	warm_up()
	var mi = _acquire_mi()
	mi.mesh = _pool_mesh
	mi.scale = Vector3(radius, 1.0, radius)
	mi.material_override = _get_gore_mat(col)
	mi.position = Vector3(pos.x, y_off, pos.z)
	mi.rotation.y = randf_range(0.0, TAU)
	add_child(mi)

func _spawn_piece(pos: Vector3, vel: Vector3, size: float, col: Color, grav: float, is_feather: bool, is_bone: bool) -> void:
	if Ajustes.sangre == 1 and randf() < 0.65:
		return
	warm_up()
	var mi = _acquire_mi()
	if is_feather:
		mi.mesh = _feather_mesh
	elif is_bone:
		mi.mesh = _bone_mesh
	else:
		mi.mesh = _piece_box_mesh
	mi.scale = Vector3.ONE * size
	mi.material_override = _get_gore_mat(col)
	mi.position = pos
	add_child(mi)

	var gp = GorePiece.new()
	gp.mesh = mi
	gp.vel = vel
	gp.rot_vel = Vector3(randf_range(-9, 9), randf_range(-9, 9), randf_range(-9, 9))
	gp.gravity = grav
	gp.size = size
	gp.is_feather = is_feather
	gp.is_bone = is_bone
	gp.col = col
	_pieces.append(gp)

func _process(delta: float) -> void:
	if _all_settled:
		return
	_lifetime += delta
	var any_moving = false

	for p in _pieces:
		if p.settled:
			continue
		p.vel.y -= p.gravity * delta
		if p.is_feather:
			p.vel.x *= maxf(0.0, 1.0 - delta * 2.5)
			p.vel.z *= maxf(0.0, 1.0 - delta * 2.5)
			p.vel.y = maxf(p.vel.y, -1.8)
		p.mesh.position += p.vel * delta
		p.mesh.rotation += p.rot_vel * delta * (0.45 if p.is_feather else 1.0)

		var floor_y = 0.04 if p.is_feather else p.size * 0.35
		if p.mesh.position.y <= floor_y:
			p.mesh.position.y = floor_y
			if p.is_feather or absf(p.vel.y) < 1.2:
				p.settled = true
				p.vel = Vector3.ZERO
				if not p.is_feather and not p.is_bone:
					_spawn_pool(p.mesh.position, p.size * 1.45, p.col, 0.035 + randf() * 0.01)
			else:
				p.vel.y = -p.vel.y * 0.32
				p.vel.x *= 0.55
				p.vel.z *= 0.55
				any_moving = true
		else:
			any_moving = true

	if not any_moving:
		_all_settled = true
		set_process(false)
		_schedule_fadeout()

func _schedule_fadeout() -> void:
	var rem = maxf(0.5, _max_lifetime - _lifetime)
	var t = get_tree().create_timer(rem)
	t.timeout.connect(func():
		if _is_fading or not is_instance_valid(self):
			return
		_is_fading = true
		# Devolver piezas al pool antes de destruir
		for p in _pieces:
			if is_instance_valid(p.mesh):
				_release_mi(p.mesh)
		_pieces.clear()
		queue_free()
	)

static func spawn_dog_gore(target_node: Node, pos: Vector3) -> void:
	if Ajustes.sangre == 0 or not is_instance_valid(target_node):
		return
	var root = target_node.get_tree().current_scene if target_node.is_inside_tree() else target_node
	var gore = GoreEffect.new()
	root.add_child(gore)
	gore.setup_dog(pos)

static func spawn_boss_gore(target_node: Node, pos: Vector3) -> void:
	if Ajustes.sangre == 0 or not is_instance_valid(target_node):
		return
	var root = target_node.get_tree().current_scene if target_node.is_inside_tree() else target_node
	var gore = GoreEffect.new()
	root.add_child(gore)
	gore.setup_boss(pos)
