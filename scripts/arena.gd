extends Node3D
class_name Arena

# ==============================================================================
# ARENA 3D DARK FANTASY PS2 AMPLIADA (PATIO GÓTICO + PUERTAS ISAAC + LIMBO)
# - Tamaño ampliado: 41 × 27 unidades (HALF_X=20.5, HALF_Z=13.5)
# - 4 puertas cardinales (N/S/E/O) con rejas y sellos rúnicos
# - Obstáculos/pilares variables por cuarto con colisión real
# - 1 DirectionalLight3D sin sombras + halos falsos aditivos (60 FPS)
# ==============================================================================

const HALF_X: float = 20.5
const HALF_Z: float = 13.5
const DOOR_WIDTH: float = 4.4

var world_env: WorldEnvironment = null
var env_res: Environment = null
var moon_light: DirectionalLight3D = null

var _courtyard_group: Node3D = null
var _limbo_group: Node3D = null
var _limbo_ready: bool = false
var _in_limbo: bool = false

var _torch_pools: Array[MeshInstance3D] = []
var _torch_flames: Array[Node3D] = []
var _floating_stones: Array[Dictionary] = []
var _mandala_mesh: MeshInstance3D = null
var _time: float = 0.0

# Puertas estilo Binding of Isaac: {"N": {...}, "S": {...}, "E": {...}, "W": {...}}
var _doors: Dictionary = {}
# Obstáculos de piedra por cuarto
var _obstacles_group: Node3D = null
var _hero_light: OmniLight3D = null
var _ghost: Dictionary = {}
var _fade_clock: float = 0.0
var pillar_spots: Array = []
static var _gate_mesh: ArrayMesh = null

func _ready() -> void:
	_setup_environment()
	_setup_collision_walls()
	_build_courtyard()
	_build_doors()
	_obstacles_group = Node3D.new()
	_obstacles_group.name = "RoomObstacles"
	add_child(_obstacles_group)

func _setup_environment() -> void:
	env_res = Environment.new()
	env_res.background_mode = Environment.BG_COLOR
	env_res.background_color = Color(0.055, 0.052, 0.10)
	env_res.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env_res.ambient_light_color = Color(0.44, 0.43, 0.64)
	env_res.ambient_light_energy = 1.32
	env_res.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env_res.fog_enabled = true
	env_res.fog_light_color = Color(0.085, 0.075, 0.14)
	env_res.fog_density = 0.013

	world_env = WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env_res
	add_child(world_env)

	moon_light = DirectionalLight3D.new()
	moon_light.name = "MoonLight"
	moon_light.light_color = Color(1.0, 0.90, 0.80)
	moon_light.light_energy = 1.45
	moon_light.rotation_degrees = Vector3(-44.0, -34.0, 0.0)
	moon_light.shadow_enabled = false
	add_child(moon_light)

	_hero_light = OmniLight3D.new()   # farol cálido que sigue al gato
	_hero_light.light_color = Color(1.0, 0.68, 0.40)
	_hero_light.light_energy = 1.1
	_hero_light.omni_range = 9.0
	_hero_light.shadow_enabled = false
	add_child(_hero_light)

func _setup_collision_walls() -> void:
	var wall_defs = [
		{"pos": Vector3(0.0, 1.5, -(HALF_Z + 0.6)), "size": Vector3(HALF_X * 2.0 + 2.4, 3.0, 1.2)},
		{"pos": Vector3(0.0, 1.5, (HALF_Z + 0.6)), "size": Vector3(HALF_X * 2.0 + 2.4, 3.0, 1.2)},
		{"pos": Vector3(-(HALF_X + 0.6), 1.5, 0.0), "size": Vector3(1.2, 3.0, HALF_Z * 2.0 + 2.4)},
		{"pos": Vector3((HALF_X + 0.6), 1.5, 0.0), "size": Vector3(1.2, 3.0, HALF_Z * 2.0 + 2.4)},
	]
	for w in wall_defs:
		var body = StaticBody3D.new()
		body.add_to_group("walls")
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = w["pos"]
		var col = CollisionShape3D.new()
		var box = BoxShape3D.new()
		box.size = w["size"]
		col.shape = box
		body.add_child(col)
		add_child(body)

func _append_box_to_st(st: SurfaceTool, size: Vector3, xform: Transform3D) -> void:
	var bm = BoxMesh.new(); bm.size = size
	st.append_from(bm, 0, xform)

func _append_cyl_to_st(st: SurfaceTool, top_r: float, bot_r: float, h: float, segs: int, xform: Transform3D) -> void:
	var cm = CylinderMesh.new()
	cm.top_radius = top_r; cm.bottom_radius = bot_r; cm.height = h; cm.radial_segments = segs; cm.rings = 1
	st.append_from(cm, 0, xform)

func _commit_st(parent: Node3D, st: SurfaceTool, mat: Material, node_name: String) -> MeshInstance3D:
	var mi = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _build_courtyard() -> void:
	_courtyard_group = Node3D.new()
	_courtyard_group.name = "GothicCourtyard"
	add_child(_courtyard_group)

	var cobble_mat = PS2Materials.get_mat("cobble")
	var grass_mat = PS2Materials.get_mat("dead_grass")
	var wall_mat = PS2Materials.get_mat("stone_wall")
	var pillar_mat = PS2Materials.get_mat("stone_pillar")
	var iron_mat = PS2Materials.get_mat("iron")
	var bark_mat = PS2Materials.get_mat("bark")

	var outer = MeshInstance3D.new()
	var outer_m = PlaneMesh.new()
	outer_m.size = Vector2(92.0, 72.0)
	outer.mesh = outer_m
	outer.material_override = grass_mat
	outer.position = Vector3(0.0, -0.06, 0.0)
	outer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_courtyard_group.add_child(outer)

	var floor_mesh = MeshInstance3D.new()
	var fm = PlaneMesh.new()
	fm.size = Vector2(HALF_X * 2.0 + 0.6, HALF_Z * 2.0 + 0.6)
	floor_mesh.mesh = fm
	floor_mesh.material_override = cobble_mat
	floor_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_courtyard_group.add_child(floor_mesh)

	var rune = MeshInstance3D.new()
	var rm = PlaneMesh.new()
	rm.size = Vector2(13.5, 13.5)
	rune.mesh = rm
	rune.material_override = PS2Materials.get_mat("courtyard_rune")
	rune.position = Vector3(0.0, 0.015, 0.0)
	_courtyard_group.add_child(rune)

	# Muros góticos dejando aberturas para puertas
	var st_wall = SurfaceTool.new(); st_wall.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gap_h = DOOR_WIDTH * 0.5
	var n_seg = (HALF_X - gap_h)
	_append_box_to_st(st_wall, Vector3(n_seg, 2.3, 0.9), Transform3D(Basis(), Vector3(-(gap_h + n_seg * 0.5), 1.15, -(HALF_Z + 0.55))))
	_append_box_to_st(st_wall, Vector3(n_seg, 2.3, 0.9), Transform3D(Basis(), Vector3((gap_h + n_seg * 0.5), 1.15, -(HALF_Z + 0.55))))
	_append_box_to_st(st_wall, Vector3(n_seg, 0.6, 0.8), Transform3D(Basis(), Vector3(-(gap_h + n_seg * 0.5), 0.3, (HALF_Z + 0.55))))
	_append_box_to_st(st_wall, Vector3(n_seg, 0.6, 0.8), Transform3D(Basis(), Vector3((gap_h + n_seg * 0.5), 0.3, (HALF_Z + 0.55))))
	var w_seg = (HALF_Z - gap_h)
	_append_box_to_st(st_wall, Vector3(0.9, 1.9, w_seg), Transform3D(Basis(), Vector3(-(HALF_X + 0.55), 0.95, -(gap_h + w_seg * 0.5))))
	_append_box_to_st(st_wall, Vector3(0.9, 1.9, w_seg), Transform3D(Basis(), Vector3(-(HALF_X + 0.55), 0.95, (gap_h + w_seg * 0.5))))
	_append_box_to_st(st_wall, Vector3(0.9, 1.9, w_seg), Transform3D(Basis(), Vector3((HALF_X + 0.55), 0.95, -(gap_h + w_seg * 0.5))))
	_append_box_to_st(st_wall, Vector3(0.9, 1.9, w_seg), Transform3D(Basis(), Vector3((HALF_X + 0.55), 0.95, (gap_h + w_seg * 0.5))))
	_commit_st(_courtyard_group, st_wall, wall_mat, "WallsBatched")

	# Rejas norte + 4 braseros
	var st_iron = SurfaceTool.new(); st_iron.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(-13, 14):
		var rx = i * 1.5
		if absf(rx) < gap_h + 0.6:
			continue
		_append_cyl_to_st(st_iron, 0.045, 0.045, 1.65, 4, Transform3D(Basis(), Vector3(rx, 3.05, -(HALF_Z + 0.55))))
	var brazier_positions = [
		Vector3(-15.5, 0, -HALF_Z + 0.9),
		Vector3(15.5, 0, -HALF_Z + 0.9),
		Vector3(-HALF_X + 1.0, 0, 7.5),
		Vector3(HALF_X - 1.0, 0, 7.5),
	]
	for bp in brazier_positions:
		_append_cyl_to_st(st_iron, 0.42, 0.28, 0.85, 6, Transform3D(Basis(), bp + Vector3(0, 0.42, 0)))
		_append_cyl_to_st(st_iron, 0.62, 0.38, 0.28, 6, Transform3D(Basis(), bp + Vector3(0, 0.92, 0)))
	_commit_st(_courtyard_group, st_iron, iron_mat, "IronAndBraziersBatched")

	# Pilares y lápidas
	var st_stone = SurfaceTool.new(); st_stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pillar_positions = [
		Vector3(-HALF_X - 0.55, 0, -HALF_Z - 0.55), Vector3(HALF_X + 0.55, 0, -HALF_Z - 0.55),
		Vector3(-HALF_X - 0.55, 0, HALF_Z + 0.55), Vector3(HALF_X + 0.55, 0, HALF_Z + 0.55),
		Vector3(-gap_h - 0.5, 0, -HALF_Z - 0.55), Vector3(gap_h + 0.5, 0, -HALF_Z - 0.55),
		Vector3(-gap_h - 0.5, 0, HALF_Z + 0.55), Vector3(gap_h + 0.5, 0, HALF_Z + 0.55),
		Vector3(-HALF_X - 0.55, 0, -gap_h - 0.5), Vector3(-HALF_X - 0.55, 0, gap_h + 0.5),
		Vector3(HALF_X + 0.55, 0, -gap_h - 0.5), Vector3(HALF_X + 0.55, 0, gap_h + 0.5),
	]
	for p_pos in pillar_positions:
		var ph = 2.0 if p_pos.z > 0.0 else 3.9
		_append_box_to_st(st_stone, Vector3(1.35, ph, 1.35), Transform3D(Basis(), p_pos + Vector3(0, ph * 0.5, 0)))
		_append_box_to_st(st_stone, Vector3(1.65, 0.35, 1.65), Transform3D(Basis(), p_pos + Vector3(0, ph + 0.15, 0)))

	var rng = RandomNumberGenerator.new(); rng.seed = 6661
	for i in range(12):
		var gx = rng.randf_range(-24.0, 24.0) if (i % 2 == 0) else ((-1.0 if i % 4 == 1 else 1.0) * rng.randf_range(HALF_X + 2.5, HALF_X + 7.5))
		var gz = rng.randf_range(-18.5, -HALF_Z - 2.6) if (i % 2 == 0) else rng.randf_range(-12.0, 11.0)
		var rot = Basis.from_euler(Vector3(deg_to_rad(rng.randf_range(-6, 6)), deg_to_rad(rng.randf_range(-26, 26)), deg_to_rad(rng.randf_range(-9, 9))))
		_append_box_to_st(st_stone, Vector3(rng.randf_range(0.8, 1.2), rng.randf_range(1.2, 2.0), 0.32), Transform3D(rot, Vector3(gx, 0.7, gz)))
	_commit_st(_courtyard_group, st_stone, pillar_mat, "PillarsAndGravesBatched")

	# Árboles muertos + poste cartel
	var st_wood = SurfaceTool.new(); st_wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_box_to_st(st_wood, Vector3(0.18, 1.7, 0.18), Transform3D(Basis.from_euler(Vector3(0, 0, deg_to_rad(-5.0))), Vector3(-7.5, 0.85, -(HALF_Z - 0.15))))
	for i in range(16):
		var side = i % 3
		var tx = rng.randf_range(-30.0, 30.0) if side == 0 else ((-1.0 if side == 1 else 1.0) * rng.randf_range(HALF_X + 3.5, HALF_X + 10.5))
		var tz = rng.randf_range(-25.0, -HALF_Z - 3.6) if side == 0 else rng.randf_range(-18.0, 14.0)
		var s = rng.randf_range(0.9, 1.4)
		var root_xf = Transform3D(Basis.from_euler(Vector3(0, rng.randf_range(0, TAU), 0)).scaled(Vector3.ONE * s), Vector3(tx, 0, tz))
		_append_cyl_to_st(st_wood, 0.22, 0.52, 5.2, 5, root_xf * Transform3D(Basis.from_euler(Vector3(0.07, 0, -0.05)), Vector3(0, 2.6, 0)))
		_append_cyl_to_st(st_wood, 0.08, 0.20, 2.8, 4, root_xf * Transform3D(Basis.from_euler(Vector3(0.21, 0, -0.84)), Vector3(1.1, 4.4, 0.2)))
		_append_cyl_to_st(st_wood, 0.08, 0.18, 2.6, 4, root_xf * Transform3D(Basis.from_euler(Vector3(-0.31, 0, 0.73)), Vector3(-1.0, 4.0, -0.3)))
	_commit_st(_courtyard_group, st_wood, bark_mat, "DeadTreesBatched")

	MeshFactory3D.add_box(_courtyard_group, Vector3(1.65, 0.82, 0.12), Vector3(-7.5, 1.75, -(HALF_Z - 0.12)), PS2Materials.get_mat("wood_sign"), Vector3(0, 8, -4))

	var pool_mat = PS2Materials.get_mat("torch_pool")
	var pool_mesh = PlaneMesh.new(); pool_mesh.size = Vector2(13.5, 13.5)
	for bp in brazier_positions:
		var flame_group = Node3D.new(); flame_group.position = bp + Vector3(0, 1.15, 0)
		_courtyard_group.add_child(flame_group)
		MeshFactory3D.add_cyl(flame_group, 0.04, 0.36, 0.85, Vector3(0, 0.32, 0), PS2Materials.get_mat("flame"), 5)
		MeshFactory3D.add_cyl(flame_group, 0.02, 0.18, 0.52, Vector3(0, 0.24, 0), PS2Materials.get_mat("flame_core"), 5)
		_torch_flames.append(flame_group)
		var pool = MeshInstance3D.new(); pool.mesh = pool_mesh; pool.material_override = pool_mat
		pool.position = Vector3(bp.x, 0.025, bp.z)
		_courtyard_group.add_child(pool)
		_torch_pools.append(pool)

# ==============================================================================
# PUERTAS GÓTICAS (N, S, E, W) ESTILO BINDING OF ISAAC
# ==============================================================================
func _build_doors() -> void:
	var defs = {
		"N": {"pos": Vector3(0, 0, -(HALF_Z + 0.35)), "yaw": 0.0},
		"S": {"pos": Vector3(0, 0, (HALF_Z + 0.35)), "yaw": 180.0},
		"W": {"pos": Vector3(-(HALF_X + 0.35), 0, 0), "yaw": 90.0},
		"E": {"pos": Vector3((HALF_X + 0.35), 0, 0), "yaw": -90.0},
	}
	var iron = PS2Materials.get_mat("iron")
	var wall = PS2Materials.get_mat("stone_wall")
	var gold = PS2Materials.get_mat("limbo_gold")

	for dir in defs.keys():
		var d = defs[dir]
		var root = Node3D.new()
		root.name = "Door_" + dir
		root.position = d["pos"]
		root.rotation_degrees = Vector3(0, d["yaw"], 0)
		add_child(root)

		# Muro de bloqueo cuando NO existe cuarto en esa dirección
		var wall_plug = MeshFactory3D.add_box(root, Vector3(DOOR_WIDTH + 0.4, 2.3, 0.85), Vector3(0, 1.15, 0), wall)

		# Marco de puerta + reja que sube/baja
		var frame = Node3D.new(); root.add_child(frame)
		if dir != "S":
			MeshFactory3D.add_box(frame, Vector3(DOOR_WIDTH + 1.2, 0.55, 1.1), Vector3(0, 3.65, 0), gold)
		var gate = Node3D.new(); frame.add_child(gate)
		if _gate_mesh == null:
			var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in range(-3, 4):
				_append_cyl_to_st(st, 0.06, 0.06, 2.8, 4, Transform3D(Basis(), Vector3(i * 0.55, 1.4, 0)))
			_gate_mesh = st.commit()
		var bars = MeshInstance3D.new()
		bars.mesh = _gate_mesh
		bars.material_override = iron
		bars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gate.add_child(bars)

		# Faro/alfombra rúnica en el suelo delante de la puerta
		var beacon = MeshInstance3D.new()
		var bm = PlaneMesh.new(); bm.size = Vector2(3.6, 2.2)
		beacon.mesh = bm
		var bmat = PS2Materials.make_unshaded_unique(Color(0.95, 0.78, 0.28, 0.55), true)
		beacon.material_override = bmat
		beacon.position = Vector3(0, 0.035, 1.15)
		frame.add_child(beacon)

		var art = MeshInstance3D.new()
		art.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		art.visible = false
		root.add_child(art)
		_doors[dir] = {"art": art, "root": root, "wall_plug": wall_plug, "frame": frame, "gate": gate, "beacon": beacon, "beacon_mat": bmat, "is_open": false}

func set_doors(connections: Dictionary, locked: bool, boss_locked: bool = false) -> void:
	# connections = {"N": room_type_str, "E": room_type_str, ...}
	for dir in _doors.keys():
		var info = _doors[dir]
		var art: MeshInstance3D = info["art"]
		var kind: String = connections.get(dir, "")
		art.visible = kind != "" and kind != "secret"
		if art.visible:
			art.mesh = preload("res://scripts/door_art.gd").get_mesh(kind, dir == "S")
		info["gate"].scale = Vector3(1.0, 1.9, 1.0) if kind == "boss" and dir != "S" else Vector3.ONE
		if kind == "cracked" or not connections.has(dir):
			info["wall_plug"].visible = true
			info["frame"].visible = false
			info["is_open"] = false
			continue
		info["wall_plug"].visible = false
		info["frame"].visible = true
		var rtype: String = connections[dir]
		var door_locked: bool = locked or (boss_locked and rtype == "boss")
		info["is_open"] = not door_locked
		var target_y = 0.0 if door_locked else 2.85
		var gate: Node3D = info["gate"]
		gate.position.y = target_y
		var bmat: StandardMaterial3D = info["beacon_mat"]
		if door_locked:
			bmat.albedo_color = Color(0.95, 0.14, 0.22, 0.42)
		elif rtype == "boss":
			bmat.albedo_color = Color(1.0, 0.20, 0.35, 0.78)
		elif rtype == "treasure":
			bmat.albedo_color = Color(0.86, 0.35, 1.0, 0.72)
		elif rtype == "shrine":
			bmat.albedo_color = Color(1.0, 0.85, 0.28, 0.72)
		else:
			bmat.albedo_color = Color(0.28, 0.94, 1.0, 0.60)

func check_door_trigger(player_pos: Vector3) -> String:
	# Devuelve "N", "S", "E", "W" si el jugador cruza una puerta abierta
	if absf(player_pos.x) < 1.9:
		if player_pos.z < -(HALF_Z - 1.15) and _doors["N"]["is_open"]:
			return "N"
		if player_pos.z > (HALF_Z - 1.15) and _doors["S"]["is_open"]:
			return "S"
	if absf(player_pos.z) < 1.9:
		if player_pos.x < -(HALF_X - 1.15) and _doors["W"]["is_open"]:
			return "W"
		if player_pos.x > (HALF_X - 1.15) and _doors["E"]["is_open"]:
			return "E"
	return ""

# ==============================================================================
# OBSTÁCULOS DE PILARES POR CUARTO (CON COLISIÓN REAL)
# ==============================================================================
func set_room_layout(layout_id: int) -> void:
	for c in _obstacles_group.get_children():
		c.queue_free()
	var spots: Array = []
	match layout_id:
		1: spots = [Vector3(-9.5, 0, -5.0), Vector3(9.5, 0, -5.0), Vector3(-9.5, 0, 5.0), Vector3(9.5, 0, 5.0)]
		2: spots = [Vector3(-6.0, 0, 0.0), Vector3(6.0, 0, 0.0)]
		3: spots = [Vector3(0.0, 0, -4.5), Vector3(-11.0, 0, 4.0), Vector3(11.0, 0, 4.0)]
		4: spots = [Vector3(-10.0, 0, -5.5), Vector3(0.0, 0, -5.5), Vector3(10.0, 0, -5.5), Vector3(-10.0, 0, 5.5), Vector3(0.0, 0, 5.5), Vector3(10.0, 0, 5.5)]
		5: spots = [Vector3(-11.0, 0, -6.0), Vector3(-5.5, 0, -3.0), Vector3(5.5, 0, 3.0), Vector3(11.0, 0, 6.0)]
		_: spots = []
	pillar_spots = spots

	var p_mat = PS2Materials.get_mat("stone_pillar")
	var g_mat = PS2Materials.get_mat("limbo_gold")
	for sp in spots:
		var body = StaticBody3D.new()
		body.add_to_group("walls")
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = sp
		var col = CollisionShape3D.new()
		var bshape = BoxShape3D.new()
		bshape.size = Vector3(2.2, 3.0, 2.2)
		col.shape = bshape; col.position = Vector3(0, 1.5, 0)
		body.add_child(col)
		MeshFactory3D.add_box(body, Vector3(2.2, 2.6, 2.2), Vector3(0, 1.3, 0), p_mat, Vector3.ZERO, "", 0.04, 301)
		MeshFactory3D.add_box(body, Vector3(2.5, 0.35, 2.5), Vector3(0, 2.75, 0), g_mat, Vector3.ZERO, "", 0.02, 302)
		_obstacles_group.add_child(body)

# ==============================================================================
# CATEDRAL EN RUINAS / LIMBO CELESTIAL (Ampliada para el nuevo tamaño)
# ==============================================================================
func prepare_limbo() -> void:
	if _limbo_ready:
		return
	_limbo_group = Node3D.new()
	_limbo_group.name = "LimboCathedral"
	_limbo_group.visible = false
	add_child(_limbo_group)

	var floor_mat = PS2Materials.get_mat("limbo_floor")
	var pillar_mat = PS2Materials.get_mat("limbo_pillar")
	var gold_mat = PS2Materials.get_mat("limbo_gold")
	var shaft_mat = PS2Materials.get_mat("shaft_gold")

	var f = MeshInstance3D.new()
	var fm = BoxMesh.new(); fm.size = Vector3(HALF_X * 2.0 + 2.4, 1.2, HALF_Z * 2.0 + 2.4)
	f.mesh = fm; f.material_override = floor_mat; f.position = Vector3(0.0, -0.6, 0.0)
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_limbo_group.add_child(f)

	var st_gold = SurfaceTool.new(); st_gold.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_box_to_st(st_gold, Vector3(HALF_X * 2.0 + 2.6, 0.35, 0.45), Transform3D(Basis(), Vector3(0, 0.15, -HALF_Z - 0.8)))
	_append_box_to_st(st_gold, Vector3(HALF_X * 2.0 + 2.6, 0.35, 0.45), Transform3D(Basis(), Vector3(0, 0.15, HALF_Z + 0.8)))
	_append_box_to_st(st_gold, Vector3(0.45, 0.35, HALF_Z * 2.0 + 2.4), Transform3D(Basis(), Vector3(-HALF_X - 0.8, 0.15, 0)))
	_append_box_to_st(st_gold, Vector3(0.45, 0.35, HALF_Z * 2.0 + 2.4), Transform3D(Basis(), Vector3(HALF_X + 0.8, 0.15, 0)))

	var st_pil = SurfaceTool.new(); st_pil.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_shaft = SurfaceTool.new(); st_shaft.begin(Mesh.PRIMITIVE_TRIANGLES)
	var col_positions = [
		Vector3(-22.2, 0, -14.8), Vector3(-11.0, 0, -15.6), Vector3(11.0, 0, -15.6), Vector3(22.2, 0, -14.8),
		Vector3(-23.0, 0, -4.5), Vector3(23.0, 0, -4.5),
		Vector3(-23.0, 0, 7.0), Vector3(23.0, 0, 7.0),
	]
	for idx in range(col_positions.size()):
		var cp = col_positions[idx]
		var h = 8.0 + float(idx % 3) * 2.8
		_append_cyl_to_st(st_pil, 0.95, 1.1, h, 8, Transform3D(Basis(), cp + Vector3(0, h * 0.5 - 1.5, 0)))
		_append_box_to_st(st_gold, Vector3(2.5, 0.5, 2.5), Transform3D(Basis(), cp + Vector3(0, -1.2, 0)))
		if idx < 4:
			_append_cyl_to_st(st_shaft, 1.3, 3.5, 24.0, 7, Transform3D(Basis.from_euler(Vector3(deg_to_rad(12), 0, 0)), cp + Vector3(0, 9.5, 2.2)))
	_commit_st(_limbo_group, st_gold, gold_mat, "LimboGoldBatched")
	_commit_st(_limbo_group, st_pil, pillar_mat, "LimboPillarsBatched")
	_commit_st(_limbo_group, st_shaft, shaft_mat, "LimboShaftsBatched")

	_mandala_mesh = MeshInstance3D.new()
	var mm = PlaneMesh.new(); mm.size = Vector2(25.0, 25.0)
	_mandala_mesh.mesh = mm
	_mandala_mesh.material_override = PS2Materials.get_mat("mandala_dec")
	_mandala_mesh.position = Vector3(0.0, 0.02, 0.0)
	_limbo_group.add_child(_mandala_mesh)

	var rng = RandomNumberGenerator.new(); rng.seed = 9999
	for i in range(8):
		var ang = (float(i) / 8.0) * TAU
		var dist = rng.randf_range(26.0, 32.0)
		var base_y = rng.randf_range(-1.2, 5.5)
		var stone = MeshFactory3D.add_box(_limbo_group, Vector3(rng.randf_range(1.4, 2.6), rng.randf_range(0.9, 1.9), rng.randf_range(1.4, 2.4)), Vector3(cos(ang) * dist, base_y, sin(ang) * (dist * 0.7)), pillar_mat, Vector3(rng.randf_range(-20, 20), rng.randf_range(0, 180), rng.randf_range(-20, 20)))
		_floating_stones.append({"node": stone, "base_y": base_y, "phase": rng.randf() * TAU, "speed": rng.randf_range(0.8, 1.6)})
	_limbo_ready = true

func enter_limbo_mode() -> void:
	if not _limbo_ready:
		prepare_limbo()
	_in_limbo = true
	if is_instance_valid(_courtyard_group): _courtyard_group.visible = false
	for d in _doors.values():
		d["root"].visible = false
	set_room_layout(0)
	if is_instance_valid(_limbo_group): _limbo_group.visible = true

	if env_res:
		env_res.background_color = Color(0.11, 0.06, 0.09)
		env_res.fog_light_color = Color(0.18, 0.09, 0.11)
		env_res.fog_density = 0.017
		env_res.ambient_light_color = Color(0.60, 0.48, 0.42)
		env_res.ambient_light_energy = 1.48
	if moon_light:
		moon_light.light_color = Color(1.0, 0.92, 0.72)
		moon_light.light_energy = 1.40

# Vuelve translúcido el pilar que tape al gato o a un perro
func _fade_pillars() -> void:
	var targets: Array = get_tree().get_nodes_in_group("enemies")
	if is_instance_valid(Main.player_ref):
		targets.append(Main.player_ref)
	for body in _obstacles_group.get_children():
		var hide := false
		for t in targets:
			var off: Vector3 = body.global_position - t.global_position
			if off.z > 0.6 and off.z < 4.8 and absf(off.x) < 2.1:
				hide = true
				break
		if body.get_meta("ghost", false) == hide:
			continue
		body.set_meta("ghost", hide)
		for mi in body.find_children("*", "MeshInstance3D", true, false):
			if not mi.has_meta("solid"):
				mi.set_meta("solid", mi.material_override)
			var solid = mi.get_meta("solid")
			if not hide or not solid is BaseMaterial3D:
				mi.material_override = solid
				continue
			if not _ghost.has(solid):
				var m: BaseMaterial3D = solid.duplicate()
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				m.albedo_color.a = 0.28
				_ghost[solid] = m
			mi.material_override = _ghost[solid]

func _process(delta: float) -> void:
	if is_instance_valid(Main.player_ref) and _hero_light:
		_hero_light.global_position = Main.player_ref.global_position + Vector3(0, 2.6, 0.8)
	_fade_clock += delta
	if _fade_clock >= 0.1:
		_fade_clock = 0.0
		_fade_pillars()
	_time += delta
	if not _in_limbo:
		for i in range(_torch_flames.size()):
			var fl = _torch_flames[i]
			if is_instance_valid(fl):
				var sy = 0.88 + sin(_time * 13.0 + i * 1.9) * 0.16
				fl.scale = Vector3(1.0 / sqrt(sy), sy, 1.0 / sqrt(sy))
		for i in range(_torch_pools.size()):
			var pl = _torch_pools[i]
			if is_instance_valid(pl):
				var s = 0.94 + sin(_time * 9.5 + i * 2.1) * 0.08
				pl.scale = Vector3(s, 1.0, s)
	else:
		if is_instance_valid(_mandala_mesh):
			_mandala_mesh.rotation.y += delta * 0.18
		for st in _floating_stones:
			var n: Node3D = st["node"]
			if is_instance_valid(n):
				n.position.y = st["base_y"] + sin(_time * st["speed"] + st["phase"]) * 0.6
				n.rotation.y += delta * 0.22
