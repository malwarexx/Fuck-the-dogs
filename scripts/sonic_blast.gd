extends Node3D
class_name SonicBlast

# ==============================================================================
# ONDA SÓNICA — POOL DE NODOS para 0 allocaciones después del warmup
# ==============================================================================

static var _ring_mesh: TorusMesh = null
static var _ring_mat_cyan: StandardMaterial3D = null
static var _pool: Array[SonicBlast] = []
static var _pool_size: int = 12

static func warm_up() -> void:
	if _ring_mesh != null:
		return
	_ring_mesh = TorusMesh.new()
	_ring_mesh.inner_radius = 0.24
	_ring_mesh.outer_radius = 0.36
	_ring_mesh.rings = 8
	_ring_mesh.ring_segments = 4
	_ring_mat_cyan = PS2Materials.make_unshaded(Color(0.18, 0.94, 1.0, 0.85), true)

static func _acquire(parent: Node3D) -> SonicBlast:
	warm_up()
	# Limpiar entradas inválidas del pool antes de sacar una
	while _pool.size() > 0 and not is_instance_valid(_pool.back()):
		_pool.pop_back()
	if _pool.size() > 0:
		var pooled = _pool.pop_back()
		pooled.visible = true
		return pooled
	# Pool vacío: crear uno nuevo
	var blast = SonicBlast.new()
	parent.add_child(blast)
	var ring = MeshInstance3D.new()
	ring.name = "Ring"
	ring.mesh = _ring_mesh
	ring.material_override = _ring_mat_cyan
	ring.rotation_degrees.x = 90.0
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blast.add_child(ring)
	return blast

func setup(pos: Vector3, dir_xz: Vector3, _col: Color = Color("#00f0ff")) -> void:
	global_position = Vector3(pos.x, maxf(0.65, pos.y), pos.z)
	if dir_xz.length_squared() > 0.001:
		look_at(global_position + Vector3(dir_xz.x, 0.0, dir_xz.z), Vector3.UP)
	scale = Vector3.ONE * 0.45
	var tw = create_tween()
	tw.tween_property(self, "scale", Vector3(2.1, 2.1, 0.5), 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", Vector3(0.01, 0.01, 0.01), 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(_return_to_pool)

func _return_to_pool() -> void:
	visible = false
	scale = Vector3.ONE
	if SonicBlast._pool.size() < SonicBlast._pool_size:
		SonicBlast._pool.push_back(self)
	else:
		queue_free()
