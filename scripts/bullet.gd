extends Area3D
class_name Bullet

# ==============================================================================
# PROYECTIL 3D LOW-POLY (Armas, Críticos, Perforación, Homing, Nuevos Enemigos)
# ==============================================================================

@export var speed: float = 14.0
@export var damage: int = 1
@export var is_enemy: bool = false
@export var lifetime: float = 2.2

var direction: Vector3 = Vector3.FORWARD
var projectile_type: String = "note"
var is_popping: bool = false
var shooter: Node3D = null

var homing_strength: float = 0.0
var pierce_left: int = 0
var player_bounces_left: int = 0
var can_split: bool = false
var is_crit: bool = false
var _hit_ids: Array[int] = []
var _pelu_charged: bool = false
var _homing_target: Node3D = null
var _homing_search_timer: float = 0.0

var bounce_count: int = 0
const MAX_BOUNCES: int = 1
# Límites dinámicos según la zona actual (Arena.active_half_* - 0.2)
const BULLET_Y: float = 0.78

# Onda en media luna de NEGRO: sprite pixelado estilo sweep attack (8 frames de
# 40x22 en un atlas horizontal, quad acostado en el plano XZ como el arco de DIAMOND).
const WAVE_FRAMES: int = 8
const WAVE_CELL_W: int = 42      # 40 + 1px de margen por lado
const WAVE_CELL_H: int = 24      # 22 + 1px
const WAVE_WIDTH: float = 2.45   # ancho local (x p_size_mult 1.8 = ~4.4)
const WAVE_DEPTH: float = 1.40   # fondo del plano acostado (x 1.8 = ~2.5)
const WAVE_ANIM_FPS: float = 16.0
const WAVE_ART: Array = [
	[
		"................########................",
		".............###gggggggg###.............",
		"............#gggggggggggggg#............",
		"..........##gddgddddddddgddg##..........",
		".........##gd..d........d..dgg#.........",
		".......###dd................ddg##.......",
		"......###......................gg#......",
		".....##..........................g#.....",
		"....##............................gg....",
		"........................................",
		"...#................................g...",
		"..#..................................g..",
		".#....................................g.",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
	],
	[
		"................########................",
		"..............##gggggggg###.............",
		"............###gggggggggggg##...........",
		"..........####dgddddddddgddgg#..........",
		".........###dd.d........d..ddg##........",
		"........##dd.................dgg#.......",
		".......##.......................g#......",
		"......##.........................g#.....",
		".....##...........................gg....",
		"....##..............................g...",
		"...#.................................g..",
		"......................................g.",
		"..#.....................................",
		".g......................................",
		"........................................",
		".......................................g",
		"g.......................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
	],
	[
		"................########................",
		"..............#####ggggg###.............",
		"............####ggggggggggg##...........",
		"..........####dgddddddddgddgg#..........",
		".........###dd.d........d..ddg##........",
		"........##dd.................dgg#.......",
		".......##.......................g#......",
		"......##.........................g#.....",
		".....##...........................gg....",
		"....gg..............................g...",
		"...g.................................g..",
		"......................................g.",
		"..g.....................................",
		".g......................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
	],
	[
		"................########................",
		".............##########g###.............",
		"............####ggggggggggg#............",
		"..........###ddgddddddddgddg##..........",
		".........###d..d........d..dgg#.........",
		".......##gdd................ddg##.......",
		"......#gg......................gg#......",
		".....#g..........................g#.....",
		"....gg............................gg....",
		"........................................",
		"...g................................g...",
		"..g..................................g..",
		".g....................................g.",
		"........................................",
		"........................................",
		".......................................g",
		"g.......................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
	],
	[
		"................########................",
		".............##############.............",
		"............#g##gggggggg####............",
		"..........##gddgddddddddgddg##..........",
		".........#ggd..d........d..dgg#.........",
		".......##gdd................ddg##.......",
		"......#gg......................gg#......",
		".....#g..........................g#.....",
		"....gg............................gg....",
		"........................................",
		"...g................................g...",
		"..g..................................g..",
		".g....................................g.",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
	],
	[
		"................########................",
		".............###gg########..............",
		"...........##ggggggggggg####............",
		"..........#ggddgddddddddgd####..........",
		"........##gdd..d........d.dd###.........",
		".......#ggd.................dd##........",
		"......#g.......................g#.......",
		".....#g.........................g#......",
		"....gg...........................g#.....",
		"...g..............................gg....",
		"..g.................................g...",
		".g......................................",
		".....................................g..",
		"......................................g.",
		"........................................",
		".......................................g",
		"g.......................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
	],
	[
		"................########................",
		".............###gggggg####..............",
		"...........##ggggggggggg####............",
		"..........#ggddgddddddddgd####..........",
		"........##gdd..d........d.dd###.........",
		".......#ggd.................dd##........",
		"......#g.......................##.......",
		".....#g.........................##......",
		"....gg...........................##.....",
		"...g..............................#g....",
		"..g.................................g...",
		".g......................................",
		".....................................g..",
		"......................................g.",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
	],
	[
		"................########................",
		".............###gggggggg###.............",
		"............#gggggggggggggg#............",
		"..........##gddgddddddddgddg##..........",
		".........#ggd..d........d..dg##.........",
		".......##gdd................dd###.......",
		"......#gg......................###......",
		".....#g..........................##.....",
		"....gg............................##....",
		"........................................",
		"...g................................#...",
		"..g..................................#..",
		".g....................................#.",
		"........................................",
		"........................................",
		".......................................g",
		"g.......................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
		"........................................",
	],
]

var mesh_node: MeshInstance3D = null
var _wave_anim_t: float = 0.0
var _wave_frame: int = 0

static var _cache_ready: bool = false
static var _mesh_orb: Mesh
static var _mesh_orb_c: Mesh
static var _mesh_feather: Mesh
static var _mesh_arrow: Mesh
static var _mesh_note: Mesh
static var _mesh_bolt: Mesh
static var _mesh_pellet: Mesh
static var _mesh_hairball: Mesh
static var _mesh_shockwave: Mesh

static var _mat_orb: Material
static var _mat_orb_c: Material
static var _mat_feather: Material
static var _mat_arrow: Material
static var _mat_arrow_bounced: Material
static var _mat_note: Material
static var _mat_homing: Material
static var _mat_crit: Material
static var _mat_bolt: Material
static var _mat_pellet: Material
static var _mat_plague: Material
static var _mat_mage: Material
static var _mat_hairball: Material
static var _mat_shockwave: Material

static var _shape_orb: SphereShape3D
static var _shape_orb_c: SphereShape3D
static var _shape_feather: SphereShape3D
static var _shape_arrow: SphereShape3D
static var _shape_note: SphereShape3D
static var _shape_big: SphereShape3D
static var _shape_hairball: SphereShape3D
static var _shape_shockwave: SphereShape3D
static var _mesh_crescent: Mesh
static var _mats_crescent: Array = []
static var _mats_onda: Dictionary = {}   # nivel -> materiales
var _mis_ondas: Array = []
static var _shape_crescent: SphereShape3D

static func _ensure_cache() -> void:
	if _cache_ready:
		return
	var s1 = SphereMesh.new(); s1.radius = 0.35; s1.height = 0.70; s1.radial_segments = 6; s1.rings = 3
	_mesh_orb = s1
	var s2 = SphereMesh.new(); s2.radius = 0.37; s2.height = 0.74; s2.radial_segments = 6; s2.rings = 3
	_mesh_orb_c = s2
	var s3 = SphereMesh.new(); s3.radius = 0.24; s3.height = 0.48; s3.radial_segments = 5; s3.rings = 3
	_mesh_pellet = s3

	var sf = SurfaceTool.new(); sf.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fb = BoxMesh.new(); fb.size = Vector3(0.24, 0.10, 0.96); sf.append_from(fb, 0, Transform3D())
	var ft = BoxMesh.new(); ft.size = Vector3(0.12, 0.06, 0.62); sf.append_from(ft, 0, Transform3D(Basis(), Vector3(0, 0, 0.62)))
	_mesh_feather = sf.commit()

	var sa = SurfaceTool.new(); sa.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ac = CylinderMesh.new(); ac.top_radius = 0.02; ac.bottom_radius = 0.13; ac.height = 0.98; ac.radial_segments = 4
	sa.append_from(ac, 0, Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)), Vector3.ZERO))
	var at = CylinderMesh.new(); at.top_radius = 0.08; at.bottom_radius = 0.02; at.height = 0.55; at.radial_segments = 4
	sa.append_from(at, 0, Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)), Vector3(0, 0, 0.68)))
	_mesh_arrow = sa.commit()

	var sn = SurfaceTool.new(); sn.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nb = BoxMesh.new(); nb.size = Vector3(0.28, 0.28, 0.52); sn.append_from(nb, 0, Transform3D(Basis.from_euler(Vector3(0, 0, PI * 0.25)), Vector3.ZERO))
	var nt = BoxMesh.new(); nt.size = Vector3(0.16, 0.16, 0.44); sn.append_from(nt, 0, Transform3D(Basis.from_euler(Vector3(0, 0, PI * 0.25)), Vector3(0, 0, 0.42)))
	_mesh_note = sn.commit()

	var sb = SurfaceTool.new(); sb.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bb = BoxMesh.new(); bb.size = Vector3(0.18, 0.18, 1.35); sb.append_from(bb, 0, Transform3D())
	var bt = CylinderMesh.new(); bt.top_radius = 0.02; bt.bottom_radius = 0.18; bt.height = 0.45; bt.radial_segments = 4
	sb.append_from(bt, 0, Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)), Vector3(0, 0, -0.78)))
	_mesh_bolt = sb.commit()

	_mat_orb = PS2Materials.make_unshaded(Color(1.0, 0.90, 0.30))
	_mat_orb_c = PS2Materials.make_unshaded(Color(1.0, 0.22, 0.44))
	_mat_feather = PS2Materials.make_unshaded(Color(0.25, 0.96, 1.0))
	_mat_arrow = PS2Materials.make_unshaded(Color(1.0, 0.98, 0.90))
	_mat_arrow_bounced = PS2Materials.make_unshaded(Color(1.0, 0.56, 0.14))
	_mat_note = PS2Materials.make_unshaded(Color(0.25, 0.96, 1.0))
	_mat_homing = PS2Materials.make_unshaded(Color(0.92, 0.34, 1.0))
	_mat_crit = PS2Materials.make_unshaded(Color(1.0, 0.88, 0.22))
	_mat_bolt = PS2Materials.make_unshaded(Color(0.96, 0.91, 0.78))
	_mat_pellet = PS2Materials.make_unshaded(Color(1.0, 0.36, 0.20))
	_mat_plague = PS2Materials.make_unshaded(Color(0.58, 1.0, 0.22))
	_mat_mage = PS2Materials.make_unshaded(Color(0.82, 0.24, 1.0))
	_mat_hairball = PS2Materials.make_unshaded(Color("#d8b592"))
	_mat_shockwave = PS2Materials.make_unshaded(Color("#ff8fc4", 0.92), true)

	# Bola de pelo mediana de Pelu (esfera low-poly + 4 mechones)
	var sh = SurfaceTool.new(); sh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hb = SphereMesh.new(); hb.radius = 0.36; hb.height = 0.72; hb.radial_segments = 7; hb.rings = 4
	sh.append_from(hb, 0, Transform3D())
	for ti in range(4):
		var ang = ti * (TAU / 4.0)
		var tuft = CylinderMesh.new(); tuft.top_radius = 0.01; tuft.bottom_radius = 0.11; tuft.height = 0.20; tuft.radial_segments = 4
		sh.append_from(tuft, 0, Transform3D(Basis.from_euler(Vector3(cos(ang) * 0.9, 0.0, sin(ang) * 0.9)), Vector3(cos(ang) * 0.30, sin(ang) * 0.30, 0.0)))
	_mesh_hairball = sh.commit()

	var sw = TorusMesh.new(); sw.inner_radius = 0.62; sw.outer_radius = 0.96; sw.rings = 4; sw.ring_segments = 12
	_mesh_shockwave = sw

	_shape_hairball = SphereShape3D.new(); _shape_hairball.radius = 0.38
	_shape_shockwave = SphereShape3D.new(); _shape_shockwave.radius = 0.92
	_shape_orb = SphereShape3D.new(); _shape_orb.radius = 0.32
	_shape_orb_c = SphereShape3D.new(); _shape_orb_c.radius = 0.34
	_shape_feather = SphereShape3D.new(); _shape_feather.radius = 0.28
	_shape_arrow = SphereShape3D.new(); _shape_arrow.radius = 0.24
	_shape_note = SphereShape3D.new(); _shape_note.radius = 0.30
	_shape_big = SphereShape3D.new(); _shape_big.radius = 0.42
	# Media luna pixelada de NEGRO: atlas de 8 frames + un material por frame (creados una sola vez).
	_build_crescent_assets()
	_shape_crescent = SphereShape3D.new(); _shape_crescent.radius = 0.80
	_cache_ready = true

static func _build_crescent_assets() -> void:
	if not _mats_crescent.is_empty():
		return
	var cw: int = WAVE_CELL_W
	var ch: int = WAVE_CELL_H
	var img := Image.create_empty(cw * WAVE_FRAMES, ch, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var c_hi := Color(0.84, 1.0, 0.88, 1.0)     # '#' filo menta claro
	var c_green := Color(0.30, 0.93, 0.46, 1.0) # 'g' verde NEGRO
	var c_dark := Color(0.13, 0.59, 0.26, 1.0)  # 'd' verde oscuro (borde inferior)
	for f in range(WAVE_FRAMES):
		var rows: Array = WAVE_ART[f]
		var ox: int = f * cw + 1
		for ry in range(rows.size()):
			var row: String = rows[ry]
			for x in range(row.length()):
				var chr: int = row.unicode_at(x)
				if chr == 35:      # '#'
					img.set_pixel(ox + x, 1 + ry, c_hi)
				elif chr == 103:   # 'g'
					img.set_pixel(ox + x, 1 + ry, c_green)
				elif chr == 100:   # 'd'
					img.set_pixel(ox + x, 1 + ry, c_dark)
	var tex := ImageTexture.create_from_image(img)
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0, 1.0)
	_mesh_crescent = quad
	# Un material por frame (mismo pipeline, solo cambia el offset UV): animar es
	# reasignar material_override, sin crear recursos por disparo.
	for f in range(WAVE_FRAMES):
		var m := StandardMaterial3D.new()
		m.shading_mode    = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency    = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode      = BaseMaterial3D.BLEND_MODE_MIX
		m.cull_mode       = BaseMaterial3D.CULL_DISABLED
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		m.texture_filter  = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.albedo_texture  = tex
		m.albedo_color    = Color(1.0, 1.0, 1.0, 1.0)
		m.uv1_scale       = Vector3(1.0 / float(WAVE_FRAMES), 1.0, 1.0)
		m.uv1_offset      = Vector3(float(f) / float(WAVE_FRAMES), 0.0, 0.0)
		_mats_crescent.append(m)

# La media luna cambia de dibujo según el nivel (solo se ve distinta, pega igual)
func _vestir_onda() -> void:
	_mis_ondas = _mats_crescent
	var st := preload("res://scripts/sweep_tier.gd")
	var nv: int = 1
	if is_instance_valid(shooter) and shooter.has_method("weapon_level"):
		nv = st.Tier.tier(shooter.weapon_level())
	if nv == 1 or _mats_crescent.is_empty():
		return
	if not _mats_onda.has(nv):
		var lista: Array = []
		for m in _mats_crescent:
			var copia: StandardMaterial3D = m.duplicate()
			copia.albedo_texture = st.textura("onda", nv)
			if nv == 2:
				copia.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			lista.append(copia)
		_mats_onda[nv] = lista
	_mis_ondas = _mats_onda[nv]
	mesh_node.material_override = _mis_ondas[0]
	var lado: float = WAVE_WIDTH * (1.35 if nv == 2 else 0.8)
	mesh_node.scale = Vector3(lado, lado, 1.0)
	mesh_node.position = Vector3(0.0, 0.0, lado * 0.3)

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func setup(p_direction_xz: Vector3, p_is_enemy: bool, p_speed: float = 14.0, p_damage: int = 1, p_type: String = "note", p_homing: float = 0.0, p_pierce: int = 0, p_size_mult: float = 1.0, p_crit: bool = false, p_lifetime: float = -1.0) -> void:
	_ensure_cache()
	var d = Vector3(p_direction_xz.x, 0.0, p_direction_xz.z)
	direction = d.normalized() if d.length_squared() > 0.0001 else Vector3.FORWARD
	is_enemy = p_is_enemy
	speed = p_speed
	damage = p_damage
	projectile_type = p_type
	homing_strength = p_homing
	pierce_left = p_pierce
	is_crit = p_crit
	if p_lifetime > 0.0:
		lifetime = p_lifetime
	_hit_ids.clear()
	_pelu_charged = false

	global_position = Vector3(global_position.x, BULLET_Y, global_position.z)
	scale = Vector3.ONE * p_size_mult
	_orient_to_direction()

	collision_layer = 16 if is_enemy else 8
	collision_mask = 1 | (2 if is_enemy else 4)

	if not mesh_node:
		mesh_node = MeshInstance3D.new()
		mesh_node.name = "MainMesh"
		mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mesh_node)

	var col_shape = get_node_or_null("CollisionShape3D") as CollisionShape3D

	if is_enemy:
		match projectile_type:
			"holy_orb":
				mesh_node.mesh = _mesh_orb; mesh_node.material_override = _mat_orb
				if col_shape: col_shape.shape = _shape_orb
			"holy_orb_crimson":
				mesh_node.mesh = _mesh_orb_c; mesh_node.material_override = _mat_orb_c
				if col_shape: col_shape.shape = _shape_orb_c
			"holy_feather":
				mesh_node.mesh = _mesh_feather; mesh_node.material_override = _mat_feather
				if col_shape: col_shape.shape = _shape_feather
			"plague_orb":
				mesh_node.mesh = _mesh_orb; mesh_node.material_override = _mat_plague
				if col_shape: col_shape.shape = _shape_orb
			"mage_orb":
				mesh_node.mesh = _mesh_orb; mesh_node.material_override = _mat_mage
				if col_shape: col_shape.shape = _shape_orb
			_:
				mesh_node.mesh = _mesh_arrow; mesh_node.material_override = _mat_arrow
				if col_shape: col_shape.shape = _shape_arrow
	else:
		match projectile_type:
			"bone_bolt":
				mesh_node.mesh = _mesh_bolt
				mesh_node.material_override = _mat_crit if is_crit else _mat_bolt
			"arcane_orb":
				mesh_node.mesh = _mesh_orb
				mesh_node.material_override = _mat_crit if is_crit else _mat_homing
			"bell_pellet":
				mesh_node.mesh = _mesh_pellet
				mesh_node.material_override = _mat_crit if is_crit else _mat_pellet
				if lifetime == 2.2:
					lifetime = 0.72
			"hairball":
				mesh_node.mesh = _mesh_hairball
				mesh_node.material_override = _mat_crit if is_crit else _mat_hairball
				if col_shape: col_shape.shape = _shape_hairball
				if lifetime == 2.2:
					lifetime = 2.0
			"pelu_shockwave":
				mesh_node.mesh = _mesh_shockwave
				mesh_node.material_override = _mat_shockwave
				if col_shape: col_shape.shape = _shape_shockwave
				pierce_left = maxi(pierce_left, 8)
				if lifetime == 2.2:
					lifetime = 1.05
			"crescent_wave":
				mesh_node.mesh = _mesh_crescent
				mesh_node.material_override = _mats_crescent[0] if not _mats_crescent.is_empty() else null
				# Quad acostado en el plano XZ del proyectil: +V (arriba del sprite)
				# mira hacia el avance (-Z local) y +U a la derecha.
				mesh_node.position = Vector3.ZERO
				mesh_node.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
				mesh_node.scale = Vector3(WAVE_WIDTH, WAVE_DEPTH, 1.0)
				_vestir_onda()
				_wave_anim_t = 0.0
				_wave_frame = 0
				if col_shape: col_shape.shape = _shape_crescent
				if lifetime == 2.2:
					lifetime = 1.4
			_:
				mesh_node.mesh = _mesh_note
				mesh_node.material_override = _mat_crit if is_crit else (_mat_homing if homing_strength > 0.0 else _mat_note)
		if col_shape and projectile_type != "hairball" and projectile_type != "pelu_shockwave":
			col_shape.shape = _shape_big if p_size_mult > 1.15 else _shape_note

	_add_enemy_deco()
	preload("res://scripts/bullet_sprite.gd").apply(self, mesh_node, _deco)
	if not is_enemy and not has_meta("tier"):
		set_meta("tier", true)
		preload("res://scripts/efectos_tier.gd").bala.call_deferred(self)

var _deco: Node3D = null

func _add_enemy_deco() -> void:
	if not is_enemy or projectile_type not in ["arrow", "mage_orb", "plague_orb"]:
		return
	mesh_node.mesh = null
	_deco = preload("res://scripts/monster_skins.gd").decorate_bullet(self, projectile_type)

func _orient_to_direction() -> void:
	if direction.length_squared() > 0.0001:
		rotation.y = atan2(-direction.x, -direction.z)

func _physics_process(delta: float) -> void:
	if is_popping:
		return
	if _deco != null:
		_deco.rotate_z(delta * 9.0)

	if homing_strength > 0.0 and not is_enemy:
		_homing_search_timer -= delta
		if _homing_search_timer <= 0.0:
			_homing_search_timer = 0.20   # reducido de 0.12 a 0.20
			_homing_target = _find_nearest_enemy()
		if is_instance_valid(_homing_target):
			var to_t = _homing_target.global_position - global_position
			to_t.y = 0.0
			if to_t.length_squared() > 0.01:
				to_t = to_t.normalized()
				var cur_ang = atan2(-direction.x, -direction.z)
				var tgt_ang = atan2(-to_t.x, -to_t.z)
				var diff = wrapf(tgt_ang - cur_ang, -PI, PI)
				var turn = homing_strength * 3.5 * delta
				var new_ang = cur_ang + clampf(diff, -turn, turn)
				direction = Vector3(-sin(new_ang), 0.0, -cos(new_ang)).normalized()
				_orient_to_direction()

	global_position += direction * speed * delta
	global_position.y = BULLET_Y

	# Onda de NEGRO: animacion pixelada en bucle (8 frames), sin crear recursos.
	if projectile_type == "crescent_wave" and not is_enemy and mesh_node != null and not _mats_crescent.is_empty():
		_wave_anim_t += delta
		var wf: int = int(_wave_anim_t * WAVE_ANIM_FPS) % WAVE_FRAMES
		if wf != _wave_frame:
			_wave_frame = wf
			mesh_node.material_override = _mis_ondas[wf]

	if is_enemy:
		if projectile_type == "arrow" and bounce_count < MAX_BOUNCES:
			var bounced = false
			if absf(global_position.x) > Arena.active_half_x - 0.2:
				direction.x = -direction.x
				global_position.x = clampf(global_position.x, -(Arena.active_half_x - 0.2), Arena.active_half_x - 0.2)
				bounced = true
			if absf(global_position.z) > Arena.active_half_z - 0.2:
				direction.z = -direction.z
				global_position.z = clampf(global_position.z, -(Arena.active_half_z - 0.2), Arena.active_half_z - 0.2)
				bounced = true
			if bounced:
				bounce_count += 1
				_orient_to_direction()
				if mesh_node:
					mesh_node.material_override = _mat_arrow_bounced
		elif absf(global_position.x) > 32.0 or absf(global_position.z) > 21.0:
			queue_free()
	else:
		lifetime -= delta
		if lifetime <= 0.0:
			despawn()

func despawn() -> void:
	if is_popping:
		return
	is_popping = true
	set_physics_process(false)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	# Balas enemigas: despawn inmediato sin animación (hay decenas en pantalla)
	if is_enemy:
		queue_free()
		return
	# Balas del jugador: animación mínima de pop
	var tw = create_tween()
	tw.tween_property(self, "scale", Vector3.ONE * 0.01, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(queue_free)

func _find_nearest_enemy() -> Node3D:
	var tree = get_tree()
	if not tree: return null
	var best: Node3D = null
	var best_dist: float = 144.0
	for e in tree.get_nodes_in_group("enemies"):
		if not is_instance_valid(e): continue
		if e.get_instance_id() in _hit_ids: continue
		if ("is_dead" in e and e.is_dead) or ("is_defeated" in e and e.is_defeated) or ("hp" in e and e.hp <= 0): continue
		var d = global_position.distance_squared_to(e.global_position)
		if d < best_dist:
			best_dist = d
			best = e
	return best

func _on_body_entered(body: Node3D) -> void:
	if is_enemy:
		# Si el jugador está saltando, la bala sigue de largo
		if body.is_in_group("player") and body.has_method("is_airborne") and body.is_airborne():
			return
		if body.is_in_group("player") and body.has_method("absorb_enemy_bullet") and body.absorb_enemy_bullet():
			despawn()
		elif body.is_in_group("player") and body.has_method("try_diamond_block"):
			var actual_dmg = body.try_diamond_block(damage, direction)
			if actual_dmg <= 0:
				despawn()
				return
			elif body.has_method("try_negro_block"):
				actual_dmg = body.try_negro_block(actual_dmg, self, direction)
				if actual_dmg <= 0:
					despawn()
				elif body.has_method("take_damage"):
					body.take_damage(actual_dmg, direction)
					SoundManager.play_hit()
					despawn()
			elif body.has_method("take_damage"):
				body.take_damage(actual_dmg, direction)
				SoundManager.play_hit()
				despawn()
		elif body.is_in_group("player") and body.has_method("try_negro_block"):
			var actual_dmg = body.try_negro_block(damage, self, direction)
			if actual_dmg <= 0:
				despawn()  # parry: bala absorbida
			elif body.has_method("take_damage"):
				body.take_damage(actual_dmg, direction)
				SoundManager.play_hit()
				despawn()
		elif body.is_in_group("player") and body.has_method("take_damage"):
			body.take_damage(damage, direction)
			SoundManager.play_hit()
			despawn()
		elif body.is_in_group("walls"):
			despawn()
	else:
		if body.is_in_group("enemies") and body.has_method("take_damage"):
			var bid = body.get_instance_id()
			if bid in _hit_ids:
				return
			_hit_ids.append(bid)
			if projectile_type == "hairball" and not _pelu_charged and is_instance_valid(shooter) and shooter.has_method("on_pelu_basic_hit"):
				_pelu_charged = true
				shooter.on_pelu_basic_hit()
			elif projectile_type == "crescent_wave" and not _pelu_charged and is_instance_valid(shooter) and shooter.has_method("on_negro_hit"):
				_pelu_charged = true
				shooter.on_negro_hit()
			elif projectile_type != "hairball" and projectile_type != "crescent_wave" and not _pelu_charged and is_instance_valid(shooter) and shooter.has_method("on_cat_basic_hit"):
				_pelu_charged = true
				shooter.on_cat_basic_hit()
			if can_split and randf() < 0.30:
				_spawn_split_shards(body.global_position, body.get_instance_id())
			body.take_damage(damage)
			SoundManager.play_hit()
			if pierce_left > 0:
				pierce_left -= 1
			else:
				despawn()
		elif body.is_in_group("walls"):
			if player_bounces_left > 0:
				player_bounces_left -= 1
				if absf(global_position.x) / (Arena.active_half_x - 0.2) > absf(global_position.z) / (Arena.active_half_z - 0.2):
					direction.x = -direction.x
				else:
					direction.z = -direction.z
				global_position += direction * 0.45
				_orient_to_direction()
				return
			despawn()

func _spawn_split_shards(at: Vector3, skip_id: int) -> void:
	var p_node := get_parent()
	if not is_instance_valid(p_node) or not is_instance_valid(shooter) or not ("bullet_scene" in shooter):
		return
	var shard_dmg := maxi(1, int(floor(float(damage) * 0.45)))
	for side in [-1.0, 1.0]:
		var s = shooter.bullet_scene.instantiate() as Bullet
		p_node.add_child(s)
		s.global_position = Vector3(at.x, BULLET_Y, at.z)
		s.shooter = shooter
		s._hit_ids.append(skip_id)
		s.setup(direction.rotated(Vector3.UP, side * 0.56), false, speed * 1.1, shard_dmg, projectile_type, 0.0, 0, maxf(0.55, scale.x * 0.68), false, 0.75)
		s.can_split = false
		s.player_bounces_left = 0
