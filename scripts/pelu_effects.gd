extends Node3D
class_name PeluEffects

# ==============================================================================
# EFECTOS 3D DE PELU (BOCA DE GATA CON COLMILLOS CERRANDO + SIESTA) — CACHEADOS
# La boca mira a la cámara para que se lea siempre como un mordisco, nunca como un rombo.
# ==============================================================================

static var _ready_cache: bool = false
static var _cavity_mesh: ArrayMesh = null
static var _tongue_mesh: ArrayMesh = null
static var _gum_up_mesh: ArrayMesh = null
static var _gum_dn_mesh: ArrayMesh = null
static var _fur_up_mesh: ArrayMesh = null
static var _fur_dn_mesh: ArrayMesh = null
static var _teeth_up_mesh: ArrayMesh = null
static var _teeth_dn_mesh: ArrayMesh = null
static var _ring_mesh: TorusMesh = null

static var _fur_mat: StandardMaterial3D = null
static var _gum_mat: StandardMaterial3D = null
static var _tooth_mat: StandardMaterial3D = null
static var _mouth_mat: StandardMaterial3D = null
static var _tongue_mat: StandardMaterial3D = null
static var _bite_ring_mat: StandardMaterial3D = null
static var _absorb_ring_mat: StandardMaterial3D = null
static var _ult_ring_mat: StandardMaterial3D = null

static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_tri(st, a, b, c)
	_tri(st, a, c, d)

static func _append_ellipse(st: SurfaceTool, rx: float, ry: float, z: float, segs: int = 20) -> void:
	var center = Vector3(0.0, 0.0, z)
	for i in range(segs):
		var a0 = TAU * float(i) / float(segs)
		var a1 = TAU * float(i + 1) / float(segs)
		_tri(st, center, Vector3(cos(a0) * rx, sin(a0) * ry, z), Vector3(cos(a1) * rx, sin(a1) * ry, z))

# Banda curva de encía / labio en el plano XY (mirando hacia +Z = cámara)
static func _append_arc_band(st: SurfaceTool, r_in: float, r_out: float, a0: float, a1: float, segs: int, z_back: float, z_front: float) -> void:
	for i in range(segs):
		var t0 = a0 + (a1 - a0) * float(i) / float(segs)
		var t1 = a0 + (a1 - a0) * float(i + 1) / float(segs)
		var p0i = Vector3(cos(t0) * r_in, sin(t0) * r_in * 0.82, 0.0)
		var p1i = Vector3(cos(t1) * r_in, sin(t1) * r_in * 0.82, 0.0)
		var p0o = Vector3(cos(t0) * r_out, sin(t0) * r_out * 0.82, 0.0)
		var p1o = Vector3(cos(t1) * r_out, sin(t1) * r_out * 0.82, 0.0)
		var fz = Vector3(0.0, 0.0, z_front)
		var bz = Vector3(0.0, 0.0, z_back)
		_quad(st, p0i + fz, p0o + fz, p1o + fz, p1i + fz)
		_quad(st, p1i + bz, p1o + bz, p0o + bz, p0i + bz)
		_quad(st, p0o + bz, p0o + fz, p1o + fz, p1o + bz)
		_quad(st, p1i + bz, p1i + fz, p0i + fz, p0i + bz)

# Colmillos triangulares a lo largo del arco, apuntando hacia el centro de la boca
static func _append_teeth(st: SurfaceTool, is_upper: bool) -> void:
	var count = 7
	var a0 = deg_to_rad(20.0)
	var a1 = deg_to_rad(160.0)
	if not is_upper:
		a0 += PI
		a1 += PI
	for i in range(count):
		var shift = 0.0 if is_upper else 0.5
		var t = clampf((float(i) + shift) / float(count), 0.0, 1.0)
		var a = a0 + (a1 - a0) * t
		var canine = (i == 0 or i == count - 1)
		var h = 0.44 if canine else 0.27
		var f = CylinderMesh.new()
		f.top_radius = 0.066 if is_upper else 0.005
		f.bottom_radius = 0.005 if is_upper else 0.066
		f.height = h
		f.radial_segments = 4
		var r = 0.88 - h * 0.5
		var pos = Vector3(cos(a) * r, sin(a) * r * 0.82, 0.16)
		var rot_z = (a - PI * 0.5) if is_upper else (a - PI * 1.5)
		st.append_from(f, 0, Transform3D(Basis.from_euler(Vector3(0, 0, rot_z)), pos))

static func warm_up() -> void:
	if _ready_cache:
		return
	# Cavidad oscura y lengua dentro de la boca
	var st_cav = SurfaceTool.new(); st_cav.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_ellipse(st_cav, 1.02, 0.84, 0.0, 22)
	_cavity_mesh = st_cav.commit()

	var st_ton = SurfaceTool.new(); st_ton.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_ellipse(st_ton, 0.52, 0.30, 0.07, 14)
	_tongue_mesh = st_ton.commit()

	# Mandíbula superior e inferior: arcos de pelaje + encía + colmillos
	var u0: float = deg_to_rad(8.0)
	var u1: float = deg_to_rad(172.0)
	var d0: float = u0 + PI
	var d1: float = u1 + PI

	var st_fu = SurfaceTool.new(); st_fu.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_arc_band(st_fu, 1.18, 1.46, u0, u1, 14, -0.08, 0.12)
	_fur_up_mesh = st_fu.commit()

	var st_fd = SurfaceTool.new(); st_fd.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_arc_band(st_fd, 1.18, 1.46, d0, d1, 14, -0.08, 0.12)
	_fur_dn_mesh = st_fd.commit()

	var st_gu = SurfaceTool.new(); st_gu.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_arc_band(st_gu, 0.86, 1.22, u0, u1, 14, 0.04, 0.22)
	_gum_up_mesh = st_gu.commit()

	var st_gd = SurfaceTool.new(); st_gd.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_arc_band(st_gd, 0.86, 1.22, d0, d1, 14, 0.04, 0.22)
	_gum_dn_mesh = st_gd.commit()

	var st_tu = SurfaceTool.new(); st_tu.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_teeth(st_tu, true)
	_teeth_up_mesh = st_tu.commit()

	var st_td = SurfaceTool.new(); st_td.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_teeth(st_td, false)
	_teeth_dn_mesh = st_td.commit()

	_ring_mesh = TorusMesh.new()
	_ring_mesh.inner_radius = 0.48
	_ring_mesh.outer_radius = 0.62
	_ring_mesh.rings = 4
	_ring_mesh.ring_segments = 16

	_fur_mat = PS2Materials.make_unshaded(Color(0.98, 0.94, 0.88))
	_gum_mat = PS2Materials.make_unshaded(Color(0.92, 0.30, 0.48))
	_tooth_mat = PS2Materials.make_unshaded(Color(1.0, 0.98, 0.92))
	_mouth_mat = PS2Materials.make_unshaded(Color(0.30, 0.03, 0.11))
	_tongue_mat = PS2Materials.make_unshaded(Color(0.98, 0.44, 0.56))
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
	var root = Node3D.new()
	parent.add_child(root)
	root.global_position = Vector3(pos.x, 1.05 + 0.25 * size_mult, pos.z)

	# Que la boca mire siempre al jugador (cámara), para verse como un mordisco y no como un rombo
	var cam: Camera3D = null
	var vp = root.get_viewport()
	if vp != null:
		cam = vp.get_camera_3d()
	if cam != null:
		root.look_at(cam.global_position, Vector3.UP, true)
	elif dir_xz.length_squared() > 0.001:
		root.look_at(root.global_position + Vector3(dir_xz.x, 0.0, dir_xz.z), Vector3.UP, true)

	var maw = Node3D.new()
	maw.name = "SnappingMouth"
	root.add_child(maw)

	var cavity = _add_piece(maw, _cavity_mesh, _mouth_mat)
	cavity.position = Vector3(0.0, 0.0, -0.02)
	var tongue = _add_piece(maw, _tongue_mesh, _tongue_mat)
	tongue.position = Vector3(0.0, -0.20, 0.08)

	var upper = Node3D.new()
	upper.name = "UpperJaw"
	upper.position = Vector3(0.0, 0.06, 0.0)
	maw.add_child(upper)
	_add_piece(upper, _fur_up_mesh, _fur_mat)
	_add_piece(upper, _gum_up_mesh, _gum_mat)
	_add_piece(upper, _teeth_up_mesh, _tooth_mat)

	var lower = Node3D.new()
	lower.name = "LowerJaw"
	lower.position = Vector3(0.0, -0.06, 0.0)
	maw.add_child(lower)
	_add_piece(lower, _fur_dn_mesh, _fur_mat)
	_add_piece(lower, _gum_dn_mesh, _gum_mat)
	_add_piece(lower, _teeth_dn_mesh, _tooth_mat)

	# Anillo en el suelo (independiente de la rotación de la boca hacia la cámara)
	var ring = _add_piece(parent, _ring_mesh, _bite_ring_mat)
	ring.global_position = Vector3(pos.x, 0.16, pos.z)
	ring.scale = Vector3.ONE * (0.4 * size_mult)

	maw.scale = Vector3.ONE * (0.34 * size_mult)
	var lunge_dir = Vector3(dir_xz.x, 0.0, dir_xz.z).normalized() if dir_xz.length_squared() > 0.001 else Vector3.ZERO
	var start_pos = root.global_position
	var open_t = 0.12 if is_ultimate else 0.08
	var snap_t = 0.09 if is_ultimate else 0.07
	var unit = _ring_mesh.outer_radius

	var tw = parent.create_tween()
	tw.set_parallel(true)
	# Anticipación: la boca se abre de par en par mostrando colmillos y lengua
	tw.tween_property(maw, "scale", Vector3.ONE * (0.92 * size_mult), open_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(upper, "position:y", 0.46, open_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lower, "position:y", -0.46, open_t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(upper, "rotation:x", -0.26, open_t)
	tw.tween_property(lower, "rotation:x", 0.26, open_t)
	tw.tween_property(cavity, "scale:y", 1.30, open_t)
	tw.tween_property(ring, "scale", Vector3.ONE * (1.8 * size_mult / unit), open_t)
	# Mordisco: cierre violento, colmillos entrelazándose y embestida
	tw.chain().set_parallel(true)
	tw.tween_property(maw, "scale", Vector3.ONE * (1.22 * size_mult), snap_t).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(upper, "position:y", 0.01, snap_t).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tw.tween_property(lower, "position:y", -0.01, snap_t).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tw.tween_property(upper, "rotation:x", 0.10, snap_t).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tw.tween_property(lower, "rotation:x", -0.10, snap_t).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tw.tween_property(cavity, "scale:y", 0.45, snap_t).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tw.tween_property(root, "global_position", start_pos + lunge_dir * (1.5 * size_mult), snap_t + 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(ring, "scale", Vector3.ONE * (3.6 * size_mult / unit), snap_t + 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(0.05)
	tw.parallel().tween_property(maw, "scale", Vector3.ZERO, 0.09)
	tw.parallel().tween_property(ring, "scale", Vector3.ZERO, 0.09)
	tw.chain().tween_callback(root.queue_free)
	tw.parallel().tween_callback(ring.queue_free)

# Ondas gigantes en el suelo que cubren toda el área del mordidazo despierto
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
