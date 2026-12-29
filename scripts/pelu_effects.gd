extends Node3D
class_name PeluEffects

# ==============================================================================
# EFECTOS 3D DE PELU (BOCA DE GATA CON COLMILLOS CERRANDO + SIESTA) — CACHEADOS
# La boca mira a la cámara para que se lea siempre como un mordisco, nunca como un rombo.
# ==============================================================================

static var _ready_cache: bool = false
static var _gum_mesh: ArrayMesh = null
static var _tongue_mesh: ArrayMesh = null
static var _teeth_up_mesh: ArrayMesh = null
static var _teeth_dn_mesh: ArrayMesh = null
static var _ring_mesh: TorusMesh = null

static var _gum_mat: StandardMaterial3D = null
static var _tooth_mat: StandardMaterial3D = null
static var _tongue_mat: StandardMaterial3D = null
static var _bite_ring_mat: StandardMaterial3D = null
static var _absorb_ring_mat: StandardMaterial3D = null
static var _ult_ring_mat: StandardMaterial3D = null

# Mandibula 3D: herradura con el frente hacia +Z
const JAW_W: float = 0.85
const JAW_D: float = 1.0

static func _jaw_point(a: float) -> Vector3:
	return Vector3(sin(a) * JAW_W, 0.0, cos(a) * JAW_D)

static func _append_box(st: SurfaceTool, size: Vector3, pos: Vector3, yaw: float = 0.0) -> void:
	var box = BoxMesh.new()
	box.size = size
	st.append_from(box, 0, Transform3D(Basis(Vector3.UP, yaw), pos))

static func _make_gum_mesh() -> ArrayMesh:
	var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(16):
		var a = lerpf(deg_to_rad(-105.0), deg_to_rad(105.0), float(i) / 15.0)
		var tangent = Vector3(cos(a) * JAW_W, 0.0, -sin(a) * JAW_D)
		var yaw = atan2(-tangent.z, tangent.x)
		# alturas alternadas para que la encia se vea con volumen
		var h = 0.26 if i % 2 == 0 else 0.23
		_append_box(st, Vector3(0.27, h, 0.32), _jaw_point(a), yaw)
	return st.commit()

static func _make_teeth_mesh(is_upper: bool) -> ArrayMesh:
	var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count = 12 if is_upper else 11
	var limit = deg_to_rad(92.0 if is_upper else 84.0)
	for i in range(count):
		var a = lerpf(-limit, limit, float(i) / float(count - 1))
		var fang = absf(absf(rad_to_deg(a)) - 30.0) < 9.0
		var cone = CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.12 if fang else 0.085
		cone.height = 0.52 if fang else 0.26
		cone.radial_segments = 4
		cone.rings = 1
		var turn = Basis(Vector3.RIGHT, PI) if is_upper else Basis.IDENTITY
		var y = -cone.height * 0.5 - 0.10 if is_upper else cone.height * 0.5 + 0.10
		st.append_from(cone, 0, Transform3D(turn, _jaw_point(a) + Vector3(0.0, y, 0.0)))
	return st.commit()

static func _jaw_mat(col: Color) -> StandardMaterial3D:
	# un poco de emision para que no se pierda en salas oscuras
	return PS2Materials.make_flat_mat(col, 0.7, 0.0, col, 0.3)

static func warm_up() -> void:
	if _ready_cache:
		return
	_gum_mesh = _make_gum_mesh()
	_teeth_up_mesh = _make_teeth_mesh(true)
	_teeth_dn_mesh = _make_teeth_mesh(false)

	var st_ton = SurfaceTool.new(); st_ton.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_box(st_ton, Vector3(0.62, 0.12, 0.90), Vector3(0.0, 0.0, 0.10))
	_append_box(st_ton, Vector3(0.40, 0.10, 0.26), Vector3(0.0, 0.0, 0.65))
	_tongue_mesh = st_ton.commit()

	_ring_mesh = TorusMesh.new()
	_ring_mesh.inner_radius = 0.48
	_ring_mesh.outer_radius = 0.62
	_ring_mesh.rings = 4
	_ring_mesh.ring_segments = 16

	_gum_mat = _jaw_mat(Color(0.86, 0.24, 0.40))
	_tooth_mat = _jaw_mat(Color(1.0, 0.96, 0.84))
	_tongue_mat = _jaw_mat(Color(0.62, 0.10, 0.22))
	_bite_ring_mat = PS2Materials.make_unshaded(Color("#ffb0d4", 0.92), true)
	_absorb_ring_mat = PS2Materials.make_unshaded(Color("#ffe6a8", 0.85), true)
	_ult_ring_mat = PS2Materials.make_unshaded(Color("#ff70b0", 0.80), true)
	_ready_cache = true

static func _add_piece(parent: Node3D, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

# Boca abierta de par en par que cierra de golpe con colmillos, mirando a la cámara
static func spawn_bite(parent: Node3D, pos: Vector3, dir_xz: Vector3, size_mult: float = 1.0, is_ultimate: bool = false) -> void:
	warm_up()
	if not is_instance_valid(parent):
		return
	var dir = Vector3(dir_xz.x, 0.0, dir_xz.z)
	dir = dir.normalized() if dir.length_squared() > 0.001 else Vector3.BACK

	var root = Node3D.new()
	parent.add_child(root)
	root.global_position = Vector3(pos.x, 0.5 + 0.55 * size_mult, pos.z)
	root.rotation.y = atan2(dir.x, dir.z)   # la boca mira hacia donde apuntas

	# Las dos mitades giran desde la bisagra de atras
	var upper = Node3D.new()
	var lower = Node3D.new()
	for jaw in [upper, lower]:
		jaw.position = Vector3(0.0, 0.0, -0.35)
		root.add_child(jaw)

	for piece in [[upper, _gum_mesh, _gum_mat, 0.28], [upper, _teeth_up_mesh, _tooth_mat, 0.28],
			[lower, _gum_mesh, _gum_mat, -0.28], [lower, _teeth_dn_mesh, _tooth_mat, -0.28],
			[lower, _tongue_mesh, _tongue_mat, -0.24]]:
		var mi = _add_piece(piece[0], piece[1], piece[2])
		mi.position = Vector3(0.0, piece[3], 0.35)

	var ring = _add_piece(parent, _ring_mesh, _bite_ring_mat)
	ring.global_position = Vector3(pos.x, 0.16, pos.z)
	ring.scale = Vector3.ONE * (0.4 * size_mult)

	root.scale = Vector3.ONE * (0.3 * size_mult)
	var start_pos = root.global_position
	var open_t = 0.20 if is_ultimate else 0.11
	var snap_t = 0.08 if is_ultimate else 0.06
	var hold_t = 0.22 if is_ultimate else 0.11
	var unit = _ring_mesh.outer_radius

	var tw = root.create_tween()
	# 1) aparece y abre
	tw.tween_property(root, "scale", Vector3.ONE * (1.1 * size_mult), open_t).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(upper, "rotation:x", -0.85, open_t).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(lower, "rotation:x", 0.60, open_t).set_ease(Tween.EASE_OUT)
	# 2) ÑAM
	tw.tween_property(upper, "rotation:x", 0.0, snap_t).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(lower, "rotation:x", 0.0, snap_t).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(root, "global_position", start_pos + dir * (1.3 * size_mult), snap_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# 3) rebote del golpe, se queda cerrada y desaparece
	tw.tween_property(root, "scale", Vector3(1.28, 0.95, 1.28) * size_mult, 0.04)
	tw.tween_property(root, "scale", Vector3.ONE * (1.15 * size_mult), 0.05)
	tw.tween_interval(hold_t)
	tw.tween_property(root, "scale", Vector3.ZERO, 0.10)
	tw.tween_callback(root.queue_free)

	var tw_ring = ring.create_tween()
	tw_ring.tween_interval(open_t)
	tw_ring.tween_property(ring, "scale", Vector3.ONE * (3.4 * size_mult / unit), 0.18).set_ease(Tween.EASE_OUT)
	tw_ring.tween_property(ring, "scale", Vector3.ZERO, 0.09)
	tw_ring.tween_callback(ring.queue_free)

static func spawn_ultimate_ring(parent: Node3D, pos: Vector3, max_radius: float = 26.0) -> void:
	warm_up()
	if not is_instance_valid(parent):
		return
	var unit = _ring_mesh.outer_radius
	for i in range(3):
		var ring = _add_piece(parent, _ring_mesh, _ult_ring_mat)
		ring.global_position = Vector3(pos.x, 0.14 + float(i) * 0.04, pos.z)
		ring.scale = Vector3.ONE * 0.6
		var tw = ring.create_tween()
		tw.tween_property(ring, "scale", Vector3.ONE * (max_radius * (1.0 - float(i) * 0.18) / unit), 0.52 + float(i) * 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(ring, "scale", Vector3.ZERO, 0.14)
		tw.chain().tween_callback(ring.queue_free)

static func spawn_absorb(parent: Node3D, pos: Vector3) -> void:
	warm_up()
	if not is_instance_valid(parent):
		return
	var ring = _add_piece(parent, _ring_mesh, _absorb_ring_mat)
	ring.global_position = Vector3(pos.x, 0.82, pos.z)
	ring.scale = Vector3.ONE * 1.5
	var tw = ring.create_tween()
	tw.tween_property(ring, "scale", Vector3.ONE * 0.08, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(ring.queue_free)
