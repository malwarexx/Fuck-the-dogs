extends Node3D
class_name Arena

# ==============================================================================
# ARENA 3D DARK FANTASY PS2 AMPLIADA (PATIO GÓTICO + PUERTAS ISAAC + LIMBO)
# - Tamaño ampliado: 62 × 40 unidades (half_x=31.0, half_z=20.0)
# - 4 puertas cardinales (N/S/E/O) con rejas y sellos rúnicos
# - Obstáculos/pilares/muros bajos variables por cuarto con colisión real
# - 1 DirectionalLight3D sin sombras + halos falsos aditivos (60 FPS)
# ==============================================================================

const BASE_HALF_X: float = 31.0
const BASE_HALF_Z: float = 20.0
var half_x: float = BASE_HALF_X
var half_z: float = BASE_HALF_Z
var zone_theme: String = "dungeon"
static var active_half_x: float = BASE_HALF_X
static var active_half_z: float = BASE_HALF_Z
var _wall_bodies: Array = []
const DOOR_WIDTH: float = 4.4
const WALL_HEIGHT: float = 9.2
const DOOR_HEIGHT: float = 3.8
const WALL_THICK: float = 1.4
const LOW_WALL_SOUTH: float = WALL_HEIGHT   # con la cámara al hombro las cuatro paredes son altas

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
var _hero_paint: MeshInstance3D = null   # la misma luz, pero pintada en el piso
var _ghost: Dictionary = {}
var _fade_clock: float = 0.0
var pillar_spots: Array = []
var layout_walls: Array = []
static var _gate_mesh: ArrayMesh = null
static var _pillar_mesh: ArrayMesh = null
static var _wall_mesh_cache: Dictionary = {}

func _ready() -> void:
	_setup_environment()
	_setup_collision_walls()
	_build_courtyard()
	_build_doors()
	_obstacles_group = Node3D.new()
	_obstacles_group.name = "RoomObstacles"
	add_child(_obstacles_group)

func _night_sky() -> ImageTexture:
	var img := Image.create_empty(512, 256, false, Image.FORMAT_RGB8)
	for y in 256:
		var k := clampf(y / 128.0, 0.0, 1.0)
		var col := Color(0.012, 0.008, 0.035).lerp(Color(0.17, 0.08, 0.21), k * k)
		img.fill_rect(Rect2i(0, y, 512, 1), col)
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	for i in 420:
		var at := Vector2i(rng.randi_range(0, 510), rng.randi_range(0, 108))
		var b := rng.randf_range(0.35, 1.0)
		img.set_pixelv(at, Color(b, b, minf(1.0, b * 1.15)))
	for y in range(-14, 15):   # luna roja
		for x in range(-14, 15):
			var d := Vector2(x, y).length()
			if d <= 14.0:
				var shade := Color(0.95, 0.62, 0.52) if d < 11.0 else Color(0.75, 0.30, 0.30)
				if Vector2(x + 4, y - 3).length() < 4.0 or Vector2(x - 5, y + 5).length() < 3.0:
					shade = shade.darkened(0.2)
				img.set_pixel(150 + x, 66 + y, shade)
	return ImageTexture.create_from_image(img)

func _setup_environment() -> void:
	env_res = Environment.new()
	env_res.background_mode = Environment.BG_COLOR
	env_res.background_color = Color(0.055, 0.052, 0.10)
	env_res.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env_res.ambient_light_color = Color(0.44, 0.43, 0.64)
	env_res.ambient_light_energy = 1.62
	env_res.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env_res.fog_enabled = true
	env_res.fog_light_color = Color(0.085, 0.075, 0.14)
	env_res.fog_density = 0.013

	# cielo nocturno para cuando se mira hacia arriba
	var sky := Sky.new()
	var panorama := PanoramaSkyMaterial.new()
	panorama.panorama = _night_sky()
	sky.sky_material = panorama
	env_res.sky = sky
	env_res.background_mode = Environment.BG_SKY
	env_res.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env_res.fog_sky_affect = 0.0

	world_env = WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env_res
	add_child(world_env)

	moon_light = DirectionalLight3D.new()
	moon_light.name = "MoonLight"
	moon_light.light_color = Color(1.0, 0.90, 0.80)
	moon_light.light_energy = 1.68
	moon_light.rotation_degrees = Vector3(-44.0, -34.0, 0.0)
	moon_light.shadow_enabled = false
	add_child(moon_light)

	_hero_light = OmniLight3D.new()   # farol cálido que sigue al gato
	_hero_light.light_color = Color(1.0, 0.68, 0.40)
	_hero_light.light_energy = 1.4
	_hero_light.omni_range = 9.0
	_hero_light.shadow_enabled = false
	add_child(_hero_light)

	var disco := PlaneMesh.new()
	disco.size = Vector2(11.0, 11.0)
	_hero_paint = MeshInstance3D.new()
	_hero_paint.mesh = disco
	_hero_paint.material_override = preload("res://scripts/room_ambience.gd")._blob(Color(1.0, 0.68, 0.40, 0.30), true)
	_hero_paint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hero_paint.visible = false
	add_child(_hero_paint)

func _setup_collision_walls() -> void:
	for old in _wall_bodies:
		if is_instance_valid(old):
			old.queue_free()
	_wall_bodies.clear()
	var wall_defs = [
		{"pos": Vector3(0.0, WALL_HEIGHT * 0.5, -(half_z + 0.8)), "size": Vector3(half_x * 2.0 + 3.2, WALL_HEIGHT, 1.4)},
		{"pos": Vector3(0.0, WALL_HEIGHT * 0.5, (half_z + 0.8)), "size": Vector3(half_x * 2.0 + 3.2, WALL_HEIGHT, 1.4)},
		{"pos": Vector3(-(half_x + 0.8), WALL_HEIGHT * 0.5, 0.0), "size": Vector3(1.4, WALL_HEIGHT, half_z * 2.0 + 3.2)},
		{"pos": Vector3((half_x + 0.8), WALL_HEIGHT * 0.5, 0.0), "size": Vector3(1.4, WALL_HEIGHT, half_z * 2.0 + 3.2)},
		# Tope invisible sobre los muros para que nada salte fuera de la sala
		{"pos": Vector3(0.0, 4.4, 0.0), "size": Vector3(half_x * 2.0 + 4.0, 0.4, half_z * 2.0 + 4.0)},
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
		if w["pos"].x == 0.0 and w["pos"].z == 0.0:
			body.add_to_group("camera_ignore")   # el tope invisible no frena la cámara
		body.add_child(col)
		add_child(body)
		_wall_bodies.append(body)

# ==============================================================================
# ZONAS DINÁMICAS: afueras / pueblo subterráneo / mazmorra
# ==============================================================================
func set_zone(theme: String, hx: float = BASE_HALF_X, hz: float = BASE_HALF_Z) -> void:
	var dim_changed: bool = absf(hx - half_x) > 0.01 or absf(hz - half_z) > 0.01
	var theme_changed: bool = theme != zone_theme
	zone_theme = theme
	half_x = hx
	half_z = hz
	active_half_x = hx
	active_half_z = hz
	if _in_limbo:
		return
	_apply_zone_environment(theme)
	if dim_changed or theme_changed:
		_rebuild_zone()

func _rebuild_zone() -> void:
	_setup_collision_walls()
	for n in _torch_flames + _torch_pools:
		if is_instance_valid(n):
			n.queue_free()
	_torch_flames.clear()
	_torch_pools.clear()
	if is_instance_valid(_courtyard_group):
		remove_child(_courtyard_group)
		_courtyard_group.queue_free()
	for d in _doors.values():
		var r = d.get("root")
		if is_instance_valid(r):
			remove_child(r)
			r.queue_free()
	_doors.clear()
	_build_courtyard()
	_build_doors()
	if is_instance_valid(_obstacles_group):
		move_child(_obstacles_group, get_child_count() - 1)

func _apply_zone_environment(theme: String) -> void:
	if env_res == null:
		return
	match theme:
		"outskirts":
			env_res.background_color = Color(0.09, 0.12, 0.22)
			env_res.fog_light_color = Color(0.12, 0.15, 0.24)
			env_res.fog_density = 0.007
			env_res.ambient_light_color = Color(0.52, 0.56, 0.72)
			env_res.ambient_light_energy = 1.75
			if moon_light:
				moon_light.light_color = Color(0.90, 0.94, 1.0)
				moon_light.light_energy = 1.72
			if _hero_light:
				_hero_light.light_color = Color(1.0, 0.82, 0.58)
				_hero_light.light_energy = 1.15
				_hero_light.omni_range = 8.0
		"town":
			env_res.background_color = Color(0.035, 0.026, 0.024)
			env_res.fog_light_color = Color(0.10, 0.07, 0.05)
			env_res.fog_density = 0.020
			env_res.ambient_light_color = Color(0.62, 0.46, 0.32)
			env_res.ambient_light_energy = 1.42
			if moon_light:
				moon_light.light_color = Color(1.0, 0.72, 0.42)
				moon_light.light_energy = 1.10
			if _hero_light:
				_hero_light.light_color = Color(1.0, 0.70, 0.38)
				_hero_light.light_energy = 1.85
				_hero_light.omni_range = 11.0
		_:
			env_res.background_color = Color(0.055, 0.052, 0.10)
			env_res.fog_light_color = Color(0.085, 0.075, 0.14)
			env_res.fog_density = 0.013
			env_res.ambient_light_color = Color(0.44, 0.43, 0.64)
			env_res.ambient_light_energy = 1.62
			if moon_light:
				moon_light.light_color = Color(1.0, 0.90, 0.80)
				moon_light.light_energy = 1.68
			if _hero_light:
				_hero_light.light_color = Color(1.0, 0.68, 0.40)
				_hero_light.light_energy = 1.4
				_hero_light.omni_range = 9.0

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

var _side_walls: Array = []

# La pared que queda entre la cámara y el gato se vuelve translúcida
func _fade_walls() -> void:
	var cam := get_viewport().get_camera_3d()
	var cat := get_tree().get_first_node_in_group("player") as Node3D
	if cam == null or cat == null or _side_walls.size() < 4:
		return
	var c := cam.global_position
	var p := cat.global_position
	var blocking := [
		c.z < -half_z and p.z < -half_z + 6.0, c.z > half_z and p.z > half_z - 6.0,
		c.x < -half_x and p.x < -half_x + 6.0, c.x > half_x and p.x > half_x - 6.0]
	for k in 4:
		var mat: StandardMaterial3D = _side_walls[k]
		var faded: bool = mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
		if faded != blocking[k]:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if blocking[k] else BaseMaterial3D.TRANSPARENCY_DISABLED
			mat.albedo_color.a = 0.25 if blocking[k] else 1.0

func _build_courtyard() -> void:
	_courtyard_group = Node3D.new()
	_courtyard_group.name = "GothicCourtyard"
	add_child(_courtyard_group)

	var cobble_mat = PS2Materials.get_mat("cobble")
	if zone_theme == "outskirts":
		var gm = PS2Materials.get_mat("dead_grass").duplicate()
		if gm is StandardMaterial3D:
			(gm as StandardMaterial3D).albedo_color = Color(0.62, 0.80, 0.52)
		cobble_mat = gm
	elif zone_theme == "town":
		var cm = PS2Materials.get_mat("cobble").duplicate()
		if cm is StandardMaterial3D:
			(cm as StandardMaterial3D).albedo_color = Color(0.86, 0.74, 0.60)
		cobble_mat = cm
	var grass_mat = PS2Materials.get_mat("dead_grass")
	if zone_theme != "outskirts":
		grass_mat = PS2Materials.get_mat("stone_wall")
	var wall_mat = PS2Materials.get_mat("stone_wall")
	if zone_theme == "outskirts":
		var wm = PS2Materials.get_mat("stone_wall").duplicate()
		if wm is StandardMaterial3D:
			(wm as StandardMaterial3D).albedo_color = Color(0.72, 0.82, 0.68)
		wall_mat = wm
	var pillar_mat = PS2Materials.get_mat("stone_pillar")
	var iron_mat = PS2Materials.get_mat("iron")
	var bark_mat = PS2Materials.get_mat("bark")

	var outer = MeshInstance3D.new()
	var outer_m = PlaneMesh.new()
	outer_m.size = Vector2(132.0, 104.0)
	outer.mesh = outer_m
	outer.material_override = grass_mat
	outer.position = Vector3(0.0, -0.06, 0.0)
	outer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_courtyard_group.add_child(outer)

	var floor_mesh = MeshInstance3D.new()
	var fm = PlaneMesh.new()
	fm.size = Vector2(half_x * 2.0 + 0.6, half_z * 2.0 + 0.6)
	floor_mesh.mesh = fm
	floor_mesh.material_override = cobble_mat
	floor_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_courtyard_group.add_child(floor_mesh)

	var rune = MeshInstance3D.new()
	var rm = PlaneMesh.new()
	rm.size = Vector2(34.0, 34.0)
	rune.mesh = rm
	rune.material_override = PS2Materials.get_mat("courtyard_rune")
	rune.position = Vector3(0.0, 0.015, 0.0)
	_courtyard_group.add_child(rune)

	# Muros góticos más altos y gruesos, dejando aberturas para puertas
	# una malla por lado: N, S, W, E (así se puede transparentar la que tape)
	var sides: Array = []
	for _k in 4:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		sides.append(st)
	var gap_h = DOOR_WIDTH * 0.5
	var n_seg = (half_x - gap_h)
	var wall_z := half_z + 0.8
	var wall_x := half_x + 0.8
	var wh := WALL_HEIGHT
	var wt := WALL_THICK
	_append_box_to_st(sides[0], Vector3(n_seg, wh, wt), Transform3D(Basis(), Vector3(-(gap_h + n_seg * 0.5), wh * 0.5, -wall_z)))
	_append_box_to_st(sides[0], Vector3(n_seg, wh, wt), Transform3D(Basis(), Vector3((gap_h + n_seg * 0.5), wh * 0.5, -wall_z)))
	# Remate almenado del muro norte y laterales
	for sx in [-1.0, 1.0]:
		for k in range(6):
			var cx: float = sx * (gap_h + 2.0 + k * ((half_x - gap_h - 2.0) / 5.5))
			_append_box_to_st(sides[0], Vector3(1.4, 0.55, wt + 0.25), Transform3D(Basis(), Vector3(cx, wh + 0.27, -wall_z)))
	_append_box_to_st(sides[1], Vector3(n_seg, LOW_WALL_SOUTH, wt), Transform3D(Basis(), Vector3(-(gap_h + n_seg * 0.5), LOW_WALL_SOUTH * 0.5, wall_z)))
	_append_box_to_st(sides[1], Vector3(n_seg, LOW_WALL_SOUTH, wt), Transform3D(Basis(), Vector3((gap_h + n_seg * 0.5), LOW_WALL_SOUTH * 0.5, wall_z)))
	var w_seg = (half_z - gap_h)
	_append_box_to_st(sides[2], Vector3(wt, wh, w_seg), Transform3D(Basis(), Vector3(-wall_x, wh * 0.5, -(gap_h + w_seg * 0.5))))
	_append_box_to_st(sides[2], Vector3(wt, wh, w_seg), Transform3D(Basis(), Vector3(-wall_x, wh * 0.5, (gap_h + w_seg * 0.5))))
	_append_box_to_st(sides[3], Vector3(wt, wh, w_seg), Transform3D(Basis(), Vector3(wall_x, wh * 0.5, -(gap_h + w_seg * 0.5))))
	_append_box_to_st(sides[3], Vector3(wt, wh, w_seg), Transform3D(Basis(), Vector3(wall_x, wh * 0.5, (gap_h + w_seg * 0.5))))
	for sz in [-1.0, 1.0]:
		for k in range(8):
			var cz: float = sz * (gap_h + 1.6 + k * ((half_z - gap_h - 1.6) / 7.5))
			_append_box_to_st(sides[2], Vector3(wt + 0.25, 0.55, 1.4), Transform3D(Basis(), Vector3(-wall_x, wh + 0.27, cz)))
			_append_box_to_st(sides[3], Vector3(wt + 0.25, 0.55, 1.4), Transform3D(Basis(), Vector3(wall_x, wh + 0.27, cz)))
	_side_walls.clear()
	for k in 4:
		var mat: StandardMaterial3D = wall_mat.duplicate()
		_commit_st(_courtyard_group, sides[k], mat, "Wall%d" % k)
		_side_walls.append(mat)

	# Rejas norte + 4 braseros
	var st_iron = SurfaceTool.new(); st_iron.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(-20, 21):
		var rx = i * 1.5
		if absf(rx) < gap_h + 0.6:
			continue
		_append_cyl_to_st(st_iron, 0.045, 0.045, 1.65, 4, Transform3D(Basis(), Vector3(rx, wh - 0.35, -wall_z)))
	var bz_side: float = half_z * 0.52
	var brazier_positions = [
		Vector3(-(half_x - 7.5), 0, -half_z + 1.1),
		Vector3(half_x - 7.5, 0, -half_z + 1.1),
		Vector3(-half_x + 1.2, 0, bz_side),
		Vector3(half_x - 1.2, 0, bz_side),
	]
	for bp in brazier_positions:
		_append_cyl_to_st(st_iron, 0.42, 0.28, 0.85, 6, Transform3D(Basis(), bp + Vector3(0, 0.42, 0)))
		_append_cyl_to_st(st_iron, 0.62, 0.38, 0.28, 6, Transform3D(Basis(), bp + Vector3(0, 0.92, 0)))
	_commit_st(_courtyard_group, st_iron, iron_mat, "IronAndBraziersBatched")

	# Pilares y lápidas
	var st_stone = SurfaceTool.new(); st_stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pillar_positions = [
		Vector3(-wall_x, 0, -wall_z), Vector3(wall_x, 0, -wall_z),
		Vector3(-wall_x, 0, wall_z), Vector3(wall_x, 0, wall_z),
		Vector3(-gap_h - 0.5, 0, -wall_z), Vector3(gap_h + 0.5, 0, -wall_z),
		Vector3(-gap_h - 0.5, 0, wall_z), Vector3(gap_h + 0.5, 0, wall_z),
		Vector3(-wall_x, 0, -gap_h - 0.5), Vector3(-wall_x, 0, gap_h + 0.5),
		Vector3(wall_x, 0, -gap_h - 0.5), Vector3(wall_x, 0, gap_h + 0.5),
	]
	for p_pos in pillar_positions:
		var ph := WALL_HEIGHT + 1.0
		_append_box_to_st(st_stone, Vector3(1.5, ph, 1.5), Transform3D(Basis(), p_pos + Vector3(0, ph * 0.5, 0)))
		_append_box_to_st(st_stone, Vector3(1.85, 0.4, 1.85), Transform3D(Basis(), p_pos + Vector3(0, ph + 0.18, 0)))
		_append_box_to_st(st_stone, Vector3(1.85, 0.3, 1.85), Transform3D(Basis(), p_pos + Vector3(0, 0.15, 0)))

	var rng = RandomNumberGenerator.new(); rng.seed = 6661
	for i in range(12):
		var gx = rng.randf_range(-(half_x + 5.0), half_x + 5.0) if (i % 2 == 0) else ((-1.0 if i % 4 == 1 else 1.0) * rng.randf_range(half_x + 2.5, half_x + 7.5))
		var gz = rng.randf_range(-(half_z + 8.0), -half_z - 2.6) if (i % 2 == 0) else rng.randf_range(-(half_z - 2.0), half_z - 3.0)
		var rot = Basis.from_euler(Vector3(deg_to_rad(rng.randf_range(-6, 6)), deg_to_rad(rng.randf_range(-26, 26)), deg_to_rad(rng.randf_range(-9, 9))))
		_append_box_to_st(st_stone, Vector3(rng.randf_range(0.8, 1.2), rng.randf_range(1.2, 2.0), 0.32), Transform3D(rot, Vector3(gx, 0.7, gz)))
	_commit_st(_courtyard_group, st_stone, pillar_mat, "PillarsAndGravesBatched")

	# Árboles muertos + poste cartel
	var st_wood = SurfaceTool.new(); st_wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_box_to_st(st_wood, Vector3(0.18, 1.7, 0.18), Transform3D(Basis.from_euler(Vector3(0, 0, deg_to_rad(-5.0))), Vector3(-11.0, 0.85, -(half_z - 0.15))))
	for i in range(28):
		var side = i % 3
		var tx = rng.randf_range(-(half_x + 14.0), half_x + 14.0) if side == 0 else ((-1.0 if side == 1 else 1.0) * rng.randf_range(half_x + 7.0, half_x + 16.0))
		var tz = rng.randf_range(-(half_z + 22.0), -half_z - 7.0) if side == 0 else rng.randf_range(-(half_z + 7.0), half_z + 1.0)
		if side == 0 and absf(tx) < 20.0:
			tx += 22.0 * (1.0 if tx >= 0.0 else -1.0)
		var s = rng.randf_range(2.0, 3.1)
		var root_xf = Transform3D(Basis.from_euler(Vector3(0, rng.randf_range(0, TAU), 0)).scaled(Vector3.ONE * s), Vector3(tx, 0, tz))
		_append_cyl_to_st(st_wood, 0.22, 0.52, 5.2, 5, root_xf * Transform3D(Basis.from_euler(Vector3(0.07, 0, -0.05)), Vector3(0, 2.6, 0)))
		_append_cyl_to_st(st_wood, 0.08, 0.20, 2.8, 4, root_xf * Transform3D(Basis.from_euler(Vector3(0.21, 0, -0.84)), Vector3(1.1, 4.4, 0.2)))
		_append_cyl_to_st(st_wood, 0.08, 0.18, 2.6, 4, root_xf * Transform3D(Basis.from_euler(Vector3(-0.31, 0, 0.73)), Vector3(-1.0, 4.0, -0.3)))
	_commit_st(_courtyard_group, st_wood, bark_mat, "DeadTreesBatched")

	MeshFactory3D.add_box(_courtyard_group, Vector3(1.65, 0.82, 0.12), Vector3(-11.0, 1.75, -(half_z - 0.12)), PS2Materials.get_mat("wood_sign"), Vector3(0, 8, -4))

	var pool_mat = PS2Materials.get_mat("torch_pool")
	var pool_mesh = PlaneMesh.new(); pool_mesh.size = Vector2(24.0, 24.0)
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
		"N": {"pos": Vector3(0, 0, -(half_z + 0.8)), "yaw": 0.0},
		"S": {"pos": Vector3(0, 0, (half_z + 0.8)), "yaw": 180.0},
		"W": {"pos": Vector3(-(half_x + 0.8), 0, 0), "yaw": 90.0},
		"E": {"pos": Vector3((half_x + 0.8), 0, 0), "yaw": -90.0},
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
		var plug_h: float = LOW_WALL_SOUTH if dir == "S" else WALL_HEIGHT
		var wall_plug = MeshFactory3D.add_box(root, Vector3(DOOR_WIDTH + 0.4, plug_h, WALL_THICK), Vector3(0, plug_h * 0.5, 0), wall)

		# Marco de puerta + pared superior hasta arriba + reja que sube/baja
		var frame = Node3D.new(); root.add_child(frame)
		var header_h: float = WALL_HEIGHT - DOOR_HEIGHT
		if header_h > 0.05:
			MeshFactory3D.add_box(frame, Vector3(DOOR_WIDTH + 0.4, header_h, WALL_THICK), Vector3(0, DOOR_HEIGHT + header_h * 0.5, 0), wall)
		MeshFactory3D.add_box(frame, Vector3(DOOR_WIDTH + 1.4, 0.55, WALL_THICK + 0.18), Vector3(0, DOOR_HEIGHT + 0.1, 0), gold)
		MeshFactory3D.add_box(frame, Vector3(DOOR_WIDTH + 1.4, 0.5, WALL_THICK + 0.15), Vector3(0, WALL_HEIGHT + 0.1, 0), gold)
		var gate = Node3D.new(); frame.add_child(gate)
		if _gate_mesh == null:
			var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var bars_h: float = 3.4
			for i in range(-4, 5):
				_append_cyl_to_st(st, 0.065, 0.065, bars_h, 4, Transform3D(Basis(), Vector3(i * 0.52, bars_h * 0.5, 0)))
			_append_box_to_st(st, Vector3(DOOR_WIDTH, 0.12, 0.14), Transform3D(Basis(), Vector3(0, 0.35, 0)))
			_append_box_to_st(st, Vector3(DOOR_WIDTH, 0.12, 0.14), Transform3D(Basis(), Vector3(0, bars_h - 0.35, 0)))
			_gate_mesh = st.commit()
		var bars = MeshInstance3D.new()
		bars.mesh = _gate_mesh
		bars.material_override = iron
		bars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gate.add_child(bars)
		if dir == "S":
			gate.scale = Vector3(1.0, 0.45, 1.0)

		# Faro/alfombra rúnica en el suelo delante de la puerta
		var beacon = MeshInstance3D.new()
		var bm = PlaneMesh.new(); bm.size = Vector2(3.8, 2.4)
		beacon.mesh = bm
		var bmat = PS2Materials.make_unshaded_unique(Color(0.95, 0.78, 0.28, 0.55), true)
		beacon.material_override = bmat
		beacon.position = Vector3(0, 0.035, 1.45)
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
			art.mesh = preload("res://scripts/door_art.gd").get_mesh(kind, false)
		if kind == "boss":
			info["gate"].scale = Vector3(1.0, 0.95 if dir == "S" else 1.3, 1.0)
		else:
			info["gate"].scale = Vector3(1.0, 0.45 if dir == "S" else 1.0, 1.0)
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
		var target_y = 0.0 if door_locked else (1.35 if dir == "S" else 3.35)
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
		if player_pos.z < -(half_z - 1.15) and _doors["N"]["is_open"]:
			return "N"
		if player_pos.z > (half_z - 1.15) and _doors["S"]["is_open"]:
			return "S"
	if absf(player_pos.z) < 1.9:
		if player_pos.x < -(half_x - 1.15) and _doors["W"]["is_open"]:
			return "W"
		if player_pos.x > (half_x - 1.15) and _doors["E"]["is_open"]:
			return "E"
	return ""

# ==============================================================================
# OBSTÁCULOS DE PILARES POR CUARTO (CON COLISIÓN REAL)
# ==============================================================================
# Definición estática de layouts: pilares + muros bajos en ruinas.
# Cada layout tiene una estructura distinta (columnata, cruz, anillo roto, etc.).
static func get_layout_defs(layout_id: int) -> Dictionary:
	var spots: Array = []
	var walls: Array = []
	match layout_id:
		1: spots = [Vector3(-15.5, 0, -9.0), Vector3(15.5, 0, -9.0), Vector3(-15.5, 0, 9.0), Vector3(15.5, 0, 9.0)]
		2: spots = [Vector3(-8.5, 0, 0.0), Vector3(8.5, 0, 0.0)]
		3: spots = [Vector3(0.0, 0, -8.5), Vector3(-17.0, 0, 7.0), Vector3(17.0, 0, 7.0)]
		4: spots = [Vector3(-16.0, 0, -9.0), Vector3(0.0, 0, -9.0), Vector3(16.0, 0, -9.0), Vector3(-16.0, 0, 9.0), Vector3(0.0, 0, 9.0), Vector3(16.0, 0, 9.0)]
		5: spots = [Vector3(-17.0, 0, -10.0), Vector3(-8.5, 0, -5.0), Vector3(8.5, 0, 5.0), Vector3(17.0, 0, 10.0)]
		6: spots = [Vector3(-18.0, 0, -10.5), Vector3(-6.0, 0, -10.5), Vector3(6.0, 0, -10.5), Vector3(18.0, 0, -10.5), Vector3(-18.0, 0, 10.5), Vector3(-6.0, 0, 10.5), Vector3(6.0, 0, 10.5), Vector3(18.0, 0, 10.5)]
		7: spots = [Vector3(-10.4, 0, -6.0), Vector3(0.0, 0, -12.0), Vector3(10.4, 0, -6.0), Vector3(-10.4, 0, 6.0), Vector3(0.0, 0, 12.0), Vector3(10.4, 0, 6.0)]
		8: spots = [Vector3(-12.0, 0, -7.5), Vector3(-12.0, 0, 0.0), Vector3(-12.0, 0, 7.5), Vector3(12.0, 0, -7.5), Vector3(12.0, 0, 0.0), Vector3(12.0, 0, 7.5)]
		9:  # ruinas en esquina: pilares extremos + muros bajos en diagonal
			spots = [Vector3(-22.0, 0, -12.0), Vector3(22.0, 0, -12.0), Vector3(-22.0, 0, 12.0), Vector3(22.0, 0, 12.0)]
			walls = [
				{"pos": Vector3(-11.5, 0, -6.5), "rot": 0.0, "len": 9.0, "h": 1.9},
				{"pos": Vector3(11.5, 0, 6.5), "rot": 0.0, "len": 9.0, "h": 1.9},
				{"pos": Vector3(-17.0, 0, 8.5), "rot": PI * 0.5, "len": 6.0, "h": 2.1},
				{"pos": Vector3(17.0, 0, -8.5), "rot": PI * 0.5, "len": 6.0, "h": 2.1},
			]
		10:  # columnata: dos hileras de pilares + muros flanqueando el centro
			spots = [Vector3(-19.0, 0, -9.0), Vector3(-19.0, 0, 0.0), Vector3(-19.0, 0, 9.0), Vector3(19.0, 0, -9.0), Vector3(19.0, 0, 0.0), Vector3(19.0, 0, 9.0)]
			walls = [
				{"pos": Vector3(-11.0, 0, -11.5), "rot": 0.0, "len": 9.0, "h": 1.8},
				{"pos": Vector3(11.0, 0, 11.5), "rot": 0.0, "len": 9.0, "h": 1.8},
			]
		11:  # ruinas asimétricas: muros en zigzag y pilares en las esquinas
			spots = [Vector3(-24.0, 0, -14.0), Vector3(24.0, 0, -14.0), Vector3(-24.0, 0, 14.0), Vector3(24.0, 0, 14.0)]
			walls = [
				{"pos": Vector3(-13.0, 0, -7.5), "rot": 0.0, "len": 9.0, "h": 1.9},
				{"pos": Vector3(13.0, 0, 7.5), "rot": 0.0, "len": 9.0, "h": 1.9},
				{"pos": Vector3(0.0, 0, -13.5), "rot": PI * 0.5, "len": 6.0, "h": 2.0},
				{"pos": Vector3(0.0, 0, 13.5), "rot": PI * 0.5, "len": 6.0, "h": 2.0},
			]
		_:
			spots = []
			walls = []
	return {"spots": spots, "walls": walls}

static func is_layout_blocked(layout_id: int, pos: Vector3, radius: float = 0.0) -> bool:
	var defs := get_layout_defs(layout_id)
	for sp in defs["spots"]:
		if Vector2(pos.x - sp.x, pos.z - sp.z).length() < 1.7 + radius:
			return true
	for w in defs["walls"]:
		var wp: Vector3 = w["pos"]
		var d := Vector3(pos.x - wp.x, 0.0, pos.z - wp.z).rotated(Vector3.UP, -float(w["rot"]))
		if absf(d.x) < float(w["len"]) * 0.5 + radius + 0.55 and absf(d.z) < 0.55 + radius + 0.55:
			return true
	return false

# True si pos pisa un pilar o muro de la sala actual (margen opcional).
func is_blocked(pos: Vector3, radius: float = 0.0) -> bool:
	for sp in pillar_spots:
		if Vector2(pos.x - sp.x, pos.z - sp.z).length() < 1.7 + radius:
			return true
	for w in layout_walls:
		var wp: Vector3 = w["pos"]
		var d := Vector3(pos.x - wp.x, 0.0, pos.z - wp.z).rotated(Vector3.UP, -float(w["rot"]))
		if absf(d.x) < float(w["len"]) * 0.5 + radius + 0.55 and absf(d.z) < 0.55 + radius + 0.55:
			return true
	return false

static func _get_pillar_mesh() -> ArrayMesh:
	if _pillar_mesh == null:
		var mesh := ArrayMesh.new()
		var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var bm := BoxMesh.new()
		for d in [
			[Vector3(2.4, 0.35, 2.4), Vector3(0, 0.175, 0)],
			[Vector3(2.0, 7.7, 2.0), Vector3(0, 4.1, 0)],
			[Vector3(2.4, 0.3, 2.4), Vector3(0, 8.05, 0)],
		]:
			bm = BoxMesh.new(); bm.size = d[0]
			st.append_from(bm, 0, Transform3D(Basis(), d[1]))
		st.commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, PS2Materials.get_mat("stone_pillar"))
		var st2 = SurfaceTool.new(); st2.begin(Mesh.PRIMITIVE_TRIANGLES)
		var gm := BoxMesh.new(); gm.size = Vector3(2.55, 0.25, 2.55)
		st2.append_from(gm, 0, Transform3D(Basis(), Vector3(0, 8.3, 0)))
		st2.commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, PS2Materials.get_mat("limbo_gold"))
		_pillar_mesh = mesh
	return _pillar_mesh

static func _get_wall_mesh(length: float, height: float) -> ArrayMesh:
	var key := "%d_%d" % [int(round(length * 10.0)), int(round(height * 10.0))]
	if not _wall_mesh_cache.has(key):
		var mesh := ArrayMesh.new()
		var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var parts = [
			[Vector3(length, height, 1.0), Vector3(0, height * 0.5, 0)],
			[Vector3(length + 0.4, 0.35, 1.35), Vector3(0, 0.175, 0)],
			[Vector3(length + 0.25, 0.2, 1.2), Vector3(0, height + 0.02, 0)],
		]
		# Almenas rotas (solo algunas, para dar aspecto de ruina)
		var crenels := maxi(2, int(length / 2.6))
		for i in range(crenels):
			if i % 3 == 1:
				continue
			var cx: float = -length * 0.5 + (float(i) + 0.5) * (length / float(crenels))
			parts.append([Vector3(0.9, 0.45, 1.1), Vector3(cx, height + 0.3, 0)])
		for p in parts:
			var bm := BoxMesh.new(); bm.size = p[0]
			st.append_from(bm, 0, Transform3D(Basis(), p[1]))
		st.commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, PS2Materials.get_mat("stone_pillar"))
		_wall_mesh_cache[key] = mesh
	return _wall_mesh_cache[key]

func set_room_layout(layout_id: int) -> void:
	for c in _obstacles_group.get_children():
		_obstacles_group.remove_child(c)
		c.queue_free()
	var defs := get_layout_defs(layout_id)
	var spots: Array = defs["spots"]
	var walls: Array = defs["walls"]
	pillar_spots = spots
	layout_walls = walls

	for sp in spots:
		var body = StaticBody3D.new()
		body.add_to_group("walls")
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = sp
		body.set_meta("fade_hx", 1.2)
		body.set_meta("fade_hz", 1.2)
		body.set_meta("fade_top", 8.4)
		body.set_meta("cull_r", 2.6)
		var col = CollisionShape3D.new()
		var bshape = BoxShape3D.new()
		bshape.size = Vector3(2.4, 3.4, 2.4)
		col.shape = bshape; col.position = Vector3(0, 1.7, 0)
		body.add_child(col)
		var mi = MeshInstance3D.new()
		mi.mesh = _get_pillar_mesh()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(mi)
		_obstacles_group.add_child(body)

	for w in walls:
		var body = StaticBody3D.new()
		body.add_to_group("walls")
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = w["pos"]
		body.rotation.y = float(w["rot"])
		var length: float = float(w["len"])
		var height: float = float(w["h"])
		body.set_meta("fade_hx", length * 0.5)
		body.set_meta("fade_hz", 0.65)
		body.set_meta("fade_top", height + 0.5)
		body.set_meta("cull_r", length * 0.5 + 1.2)
		var col = CollisionShape3D.new()
		var cshape = BoxShape3D.new()
		cshape.size = Vector3(length, height, 1.0)
		col.shape = cshape; col.position = Vector3(0, height * 0.5, 0)
		body.add_child(col)
		var mi = MeshInstance3D.new()
		mi.mesh = _get_wall_mesh(length, height)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(mi)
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
	var fm = BoxMesh.new(); fm.size = Vector3(half_x * 2.0 + 2.4, 1.2, half_z * 2.0 + 2.4)
	f.mesh = fm; f.material_override = floor_mat; f.position = Vector3(0.0, -0.6, 0.0)
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_limbo_group.add_child(f)

	var st_gold = SurfaceTool.new(); st_gold.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_box_to_st(st_gold, Vector3(half_x * 2.0 + 2.6, 0.35, 0.45), Transform3D(Basis(), Vector3(0, 0.15, -half_z - 0.8)))
	_append_box_to_st(st_gold, Vector3(half_x * 2.0 + 2.6, 0.35, 0.45), Transform3D(Basis(), Vector3(0, 0.15, half_z + 0.8)))
	_append_box_to_st(st_gold, Vector3(0.45, 0.35, half_z * 2.0 + 2.4), Transform3D(Basis(), Vector3(-half_x - 0.8, 0.15, 0)))
	_append_box_to_st(st_gold, Vector3(0.45, 0.35, half_z * 2.0 + 2.4), Transform3D(Basis(), Vector3(half_x + 0.8, 0.15, 0)))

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
		env_res.ambient_light_energy = 1.72
	if moon_light:
		moon_light.light_color = Color(1.0, 0.92, 0.72)
		moon_light.light_energy = 1.62

# Sale del modo Limbo: restaura el patio, puertas y ambiente normal.
# La catedral queda oculta para no renderizarla fuera de la sala del jefe.
func exit_limbo_mode() -> void:
	if not _in_limbo:
		return
	_in_limbo = false
	if is_instance_valid(_limbo_group): _limbo_group.visible = false
	if is_instance_valid(_courtyard_group): _courtyard_group.visible = true
	for d in _doors.values():
		d["root"].visible = true
		d["art"].visible = false
		d["frame"].visible = false
		d["gate"].visible = false
		d["wall_plug"].visible = true
		d["is_open"] = false
	if env_res:
		env_res.background_color = Color(0.055, 0.052, 0.10)
		env_res.fog_light_color = Color(0.085, 0.075, 0.14)
		env_res.fog_density = 0.013
		env_res.ambient_light_color = Color(0.44, 0.43, 0.64)
		env_res.ambient_light_energy = 1.62
	if moon_light:
		moon_light.light_color = Color(1.0, 0.90, 0.80)
		moon_light.light_energy = 1.68

# Vuelve translúcido el pilar que tape al gato o a un perro
func _fade_pillars() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var targets: Array = get_tree().get_nodes_in_group("enemies")
	if is_instance_valid(Main.player_ref):
		targets.append(Main.player_ref)
	var eye := Vector2(cam.global_position.x, cam.global_position.z)
	for body in _obstacles_group.get_children():
		if not body.is_in_group("camera_ignore"):
			body.add_to_group("camera_ignore")
		var spot := Vector2(body.global_position.x, body.global_position.z)
		var hide := eye.distance_to(spot) < 2.2
		for t in targets:
			var to := Vector2(t.global_position.x, t.global_position.z)
			if Geometry2D.get_closest_point_to_segment(spot, eye, to).distance_to(spot) < 1.6 and spot.distance_to(to) > 1.3:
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
		_hero_paint.global_position = Vector3(Main.player_ref.global_position.x, 0.065, Main.player_ref.global_position.z)
	_fade_clock += delta
	if _fade_clock >= 0.1:
		_fade_clock = 0.0
		_fade_pillars()
	_fade_walls()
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
