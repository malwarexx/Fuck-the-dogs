extends Node
class_name MeshFactory3D

# ==============================================================================
# FÁBRICA DE MODELOS 3D LOW-POLY PS2 CON IMPERFECCIONES Y TEXTURAS SUCIAS
# - Cajas/cilindros deformados con jitter determinista cacheado (look PS2 real)
# - Fusión de partes estáticas con SurfaceTool para menos draw calls (60 FPS)
# ==============================================================================

static var _box_cache: Dictionary = {}
static var _plain_box_cache: Dictionary = {}
static var _cyl_cache: Dictionary = {}
static var _sphere_cache: Dictionary = {}

# Caja low-poly ligeramente imperfecta (asimetria sutil estilo modelado PS2)
static func get_rough_box(size: Vector3, jitter: float = 0.03, seed_val: int = 1) -> ArrayMesh:
	var key = "%.2f_%.2f_%.2f_%.3f_%d" % [size.x, size.y, size.z, jitter, seed_val]
	if _box_cache.has(key):
		return _box_cache[key]
	var bm = BoxMesh.new()
	bm.size = size
	var arr = bm.get_mesh_arrays()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var rng = RandomNumberGenerator.new()
	# Mismo desplazamiento por posición (no separa caras!)
	var offset_map: Dictionary = {}
	for i in range(verts.size()):
		var v = verts[i]
		var vk = Vector3i(int(round(v.x * 100.0)), int(round(v.y * 100.0)), int(round(v.z * 100.0)))
		if not offset_map.has(vk):
			rng.seed = seed_val * 73856093 ^ (vk.x * 19349663) ^ (vk.y * 83492791) ^ (vk.z * 2971215073)
			var dx = rng.randf_range(-jitter, jitter) * size.x
			var dy = rng.randf_range(-jitter, jitter) * size.y
			var dz = rng.randf_range(-jitter, jitter) * size.z
			offset_map[vk] = Vector3(dx, dy, dz)
		verts[i] = v + offset_map[vk]
	arr[Mesh.ARRAY_VERTEX] = verts
	var am = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_box_cache[key] = am
	return am

static func add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, node_name: String = "", jitter: float = 0.04, seed_val: int = 1) -> MeshInstance3D:
	var mi = MeshInstance3D.new()
	if node_name != "":
		mi.name = node_name
	if jitter > 0.001:
		mi.mesh = get_rough_box(size, jitter, seed_val)
	else:
		var bkey = "%.3f_%.3f_%.3f" % [size.x, size.y, size.z]
		if not _plain_box_cache.has(bkey):
			var bm = BoxMesh.new()
			bm.size = size
			_plain_box_cache[bkey] = bm
		mi.mesh = _plain_box_cache[bkey]
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func add_cyl(parent: Node3D, top_r: float, bot_r: float, height: float, pos: Vector3, mat: Material, segs: int = 6, rot_deg: Vector3 = Vector3.ZERO, node_name: String = "") -> MeshInstance3D:
	var mi = MeshInstance3D.new()
	if node_name != "":
		mi.name = node_name
	var ckey = "%.3f_%.3f_%.3f_%d" % [top_r, bot_r, height, segs]
	if not _cyl_cache.has(ckey):
		var cm = CylinderMesh.new()
		cm.top_radius = top_r
		cm.bottom_radius = bot_r
		cm.height = height
		cm.radial_segments = segs
		cm.rings = 1
		_cyl_cache[ckey] = cm
	mi.mesh = _cyl_cache[ckey]
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func add_octa(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi = MeshInstance3D.new()
	var skey = "%.3f_%.3f" % [radius, height]
	if not _sphere_cache.has(skey):
		var sm = SphereMesh.new()
		sm.radius = radius
		sm.height = height
		sm.radial_segments = 6
		sm.rings = 3
		_sphere_cache[skey] = sm
	mi.mesh = _sphere_cache[skey]
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func _append_rough_box(st: SurfaceTool, size: Vector3, xform: Transform3D, jitter: float = 0.045, seed_val: int = 1) -> void:
	st.append_from(get_rough_box(size, jitter, seed_val), 0, xform)

static func _append_cyl(st: SurfaceTool, top_r: float, bot_r: float, h: float, segs: int, xform: Transform3D) -> void:
	var cm = CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = segs
	cm.rings = 1
	st.append_from(cm, 0, xform)

static func _append_sphere(st: SurfaceTool, radius: float, xform: Transform3D, segs: int = 8, rings: int = 4) -> void:
	var sm = SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = segs
	sm.rings = rings
	st.append_from(sm, 0, xform)

static var _shadow_mesh_cache: Dictionary = {}

static func add_shadow_blob(parent: Node3D, radius: float) -> MeshInstance3D:
	var key = "%.2f" % radius
	if not _shadow_mesh_cache.has(key):
		var pm = PlaneMesh.new()
		pm.size = Vector2(radius * 2.0, radius * 2.0)
		_shadow_mesh_cache[key] = pm
	var mi = MeshInstance3D.new()
	mi.name = "ShadowBlob"
	mi.mesh = _shadow_mesh_cache[key]
	mi.material_override = PS2Materials.get_mat("shadow_blob")
	mi.position = Vector3(0.0, 0.07, 0.0)   # por encima de pasto, manchas y baldosas: no parpadea
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

# ==============================================================================
# GATO GUERRERO DARK FANTASY PS2 (Brazos, patas marcadas y capa de 3 segmentos)
# ==============================================================================
# Mallas y materiales del rig del gato cacheados por personaje (0 allocs al reiniciar!)
static var _cat_assets_cache: Dictionary = {}

# Dos siluetas bien distintas:
# - "cat"  -> Gato Guerrero gótico: delgado, orejas altas y afiladas, capa rota, botas de hierro.
# - "pelu" -> Pelu gata calico: MUY FLAQUITA (como la gata real), orejitas finas, lazo rosa, cola larga con punta negra.
static func _get_cat_assets(character_id: String) -> Dictionary:
	if _cat_assets_cache.has(character_id):
		return _cat_assets_cache[character_id]
	# Si existen meshes bakeadas en disco, usarlas en vez de regenerar con SurfaceTool
	var bake_prefix = "res://assets/baked/meshes/char_%s_" % character_id
	var _baked_meshes: Dictionary = {}
	var _has_baked = ResourceLoader.exists(bake_prefix + "mesh_body.res")
	if _has_baked:
		for mk in ["mesh_body","mesh_chest","mesh_ear","mesh_eye","mesh_hem",
				   "mesh_bow","mesh_whisker","mesh_jaw","mesh_tuft",
				   "mesh_patch_orange","mesh_patch_black","mesh_pupil","mesh_shine","mesh_claw"]:
			var p = bake_prefix + mk + ".res"
			if ResourceLoader.exists(p):
				_baked_meshes[mk] = load(p)
	var is_pelu = (character_id == "pelu")

	var fur_dark: Material
	var fur_chest: Material
	var scarf_col: Material
	var cape_dark: Material
	var inner_ear: Material
	var eye_glow: Material
	var eye_sleep: Material
	var iron_col = PS2Materials.get_mat("iron")

	var st_fur = SurfaceTool.new(); st_fur.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_chest = SurfaceTool.new(); st_chest.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_ear = SurfaceTool.new(); st_ear.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_eye = SurfaceTool.new(); st_eye.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_hem = SurfaceTool.new(); st_hem.begin(Mesh.PRIMITIVE_TRIANGLES)

	if is_pelu:
		# PELU: Muy flaquita y esbelta, carita fina y elegante
		fur_dark = PS2Materials.get_mat("fur_calico")
		fur_chest = PS2Materials.make_flat_mat(Color(1.0, 0.97, 0.92), 0.88, 0.0, Color(0.30, 0.24, 0.20), 0.10)
		scarf_col = PS2Materials.make_flat_mat(Color(0.98, 0.48, 0.68), 0.86, 0.0, Color(0.44, 0.14, 0.26), 0.12)
		cape_dark = PS2Materials.make_flat_mat(Color(0.99, 0.74, 0.84), 0.88, 0.0, Color(0.52, 0.26, 0.36), 0.10)
		inner_ear = PS2Materials.make_flat_mat(Color(0.98, 0.58, 0.70), 0.9)
		# Ojos grandes ambarinos con brillo - el material principal del iris
		eye_glow = PS2Materials.make_unshaded(Color(1.0, 0.72, 0.18))
		eye_sleep = PS2Materials.make_unshaded(Color(0.30, 0.20, 0.10))

		# Torso fino y esbelto (flaquita): cuello angosto, cadera estrecha
		_append_cyl(st_fur, 0.17, 0.22, 0.72, 6, Transform3D(Basis(), Vector3(0, -0.02, 0)))
		# Cabeza ligeramente más ancha que el cuello pero delicada
		_append_sphere(st_fur, 0.28, Transform3D(Basis.from_scale(Vector3(1.05, 0.96, 0.98)), Vector3(0, 0.66, 0.01)), 8, 5)
		# Orejas finas y proporcionadas
		_append_cyl(st_fur, 0.01, 0.10, 0.22, 4, Transform3D(Basis.from_euler(Vector3(0, 0.32, 0.28)), Vector3(-0.17, 0.94, 0.02)))
		_append_cyl(st_fur, 0.01, 0.10, 0.22, 4, Transform3D(Basis.from_euler(Vector3(0, -0.32, -0.28)), Vector3(0.17, 0.94, 0.02)))

		# Pecho fino y hocico suave al ras
		_append_rough_box(st_chest, Vector3(0.18, 0.26, 0.13), Transform3D(Basis(), Vector3(0, 0.02, 0.14)), 0.02, 13)
		_append_rough_box(st_chest, Vector3(0.16, 0.11, 0.10), Transform3D(Basis(), Vector3(0, 0.56, 0.25)), 0.02, 14)

		# Interior de orejas y naricita
		_append_cyl(st_ear, 0.008, 0.06, 0.15, 4, Transform3D(Basis.from_euler(Vector3(0, 0.32, 0.28)), Vector3(-0.17, 0.92, 0.05)))
		_append_cyl(st_ear, 0.008, 0.06, 0.15, 4, Transform3D(Basis.from_euler(Vector3(0, -0.32, -0.28)), Vector3(0.17, 0.92, 0.05)))
		_append_rough_box(st_ear, Vector3(0.05, 0.04, 0.03), Transform3D(Basis(), Vector3(0, 0.60, 0.30)), 0.0, 1)

		# Ojos grandes almendrados - iris ambarino con pupila vertical
		# Ojo izquierdo: iris grande
		_append_sphere(st_eye, 0.075, Transform3D(Basis.from_scale(Vector3(1.4, 1.1, 0.35)), Vector3(-0.115, 0.695, 0.258)), 7, 4)
		# Ojo derecho: iris grande
		_append_sphere(st_eye, 0.075, Transform3D(Basis.from_scale(Vector3(1.4, 1.1, 0.35)), Vector3(0.115, 0.695, 0.258)), 7, 4)

		_append_sphere(st_hem, 0.12, Transform3D(Basis(), Vector3(-0.14, -0.08, 0.0)), 5, 3)
		_append_sphere(st_hem, 0.13, Transform3D(Basis(), Vector3(0.0, -0.09, 0.0)), 5, 3)
		_append_sphere(st_hem, 0.12, Transform3D(Basis(), Vector3(0.14, -0.08, 0.0)), 5, 3)
	else:
		# GATO GUERRERO: gótico, anguloso, orejas largas y afiladas
		fur_dark = PS2Materials.get_mat("cat_fur")
		fur_chest = PS2Materials.make_flat_mat(Color(0.84, 0.79, 0.86), 0.88, 0.0, Color(0.24, 0.20, 0.26), 0.14)
		scarf_col = PS2Materials.get_mat("scarf_cloth")
		cape_dark = PS2Materials.make_flat_mat(Color(0.52, 0.07, 0.13), 0.90, 0.0, Color(0.20, 0.03, 0.05), 0.14)
		inner_ear = PS2Materials.make_flat_mat(Color(0.58, 0.14, 0.24), 0.9)
		eye_glow = PS2Materials.make_unshaded(Color(0.25, 0.98, 1.0))
		eye_sleep = PS2Materials.make_unshaded(Color(0.24, 0.11, 0.16))

		_append_cyl(st_fur, 0.27, 0.40, 0.70, 6, Transform3D(Basis(), Vector3(0, -0.02, 0)))
		_append_rough_box(st_fur, Vector3(0.60, 0.50, 0.54), Transform3D(Basis(), Vector3(0, 0.64, 0.04)), 0.06, 11)
		_append_cyl(st_fur, 0.02, 0.15, 0.36, 4, Transform3D(Basis.from_euler(Vector3(0, 0.35, 0.24)), Vector3(-0.21, 1.01, 0.02)))
		_append_cyl(st_fur, 0.02, 0.15, 0.33, 4, Transform3D(Basis.from_euler(Vector3(0, -0.35, -0.20)), Vector3(0.21, 1.00, 0.02)))

		_append_rough_box(st_chest, Vector3(0.32, 0.34, 0.26), Transform3D(Basis(), Vector3(0, 0.02, 0.19)), 0.05, 13)
		_append_rough_box(st_chest, Vector3(0.29, 0.18, 0.17), Transform3D(Basis(), Vector3(0, 0.55, 0.30)), 0.05, 14)

		_append_cyl(st_ear, 0.01, 0.08, 0.21, 4, Transform3D(Basis.from_euler(Vector3(0, 0.35, 0.24)), Vector3(-0.21, 0.98, 0.08)))
		_append_cyl(st_ear, 0.01, 0.08, 0.20, 4, Transform3D(Basis.from_euler(Vector3(0, -0.35, -0.20)), Vector3(0.21, 0.97, 0.08)))
		_append_rough_box(st_ear, Vector3(0.08, 0.06, 0.05), Transform3D(Basis(), Vector3(0, 0.61, 0.39)), 0.0, 1)

		_append_rough_box(st_eye, Vector3(0.11, 0.09, 0.04), Transform3D(Basis(), Vector3(-0.14, 0.69, 0.31)), 0.0, 1)
		_append_rough_box(st_eye, Vector3(0.11, 0.09, 0.04), Transform3D(Basis(), Vector3(0.14, 0.69, 0.31)), 0.0, 1)

		_append_rough_box(st_hem, Vector3(0.72, 0.24, 0.06), Transform3D(Basis(), Vector3(0.0, -0.12, 0.0)), 0.09, 23)
		_append_rough_box(st_hem, Vector3(0.20, 0.14, 0.06), Transform3D(Basis(), Vector3(-0.26, -0.26, 0.0)), 0.1, 24)
		_append_rough_box(st_hem, Vector3(0.22, 0.16, 0.06), Transform3D(Basis(), Vector3(0.02, -0.28, 0.0)), 0.1, 29)
		_append_rough_box(st_hem, Vector3(0.18, 0.14, 0.06), Transform3D(Basis(), Vector3(0.26, -0.26, 0.0)), 0.1, 30)

	var assets = {
		"fur_dark": fur_dark, "fur_chest": fur_chest, "scarf_col": scarf_col,
		"cape_dark": cape_dark, "iron_col": iron_col, "inner_ear": inner_ear,
		"eye_glow": eye_glow, "eye_sleep": eye_sleep,
		"mesh_body": st_fur.commit(), "mesh_chest": st_chest.commit(),
		"mesh_ear": st_ear.commit(), "mesh_eye": st_eye.commit(),
		"mesh_hem": st_hem.commit(),
	}

	if is_pelu:
		# Lazito rosa en la oreja
		var st_bow = SurfaceTool.new(); st_bow.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_cyl(st_bow, 0.015, 0.10, 0.18, 4, Transform3D(Basis.from_euler(Vector3(0, 0, 0.85)), Vector3(-0.14, 1.05, -0.06)))
		_append_cyl(st_bow, 0.015, 0.10, 0.18, 4, Transform3D(Basis.from_euler(Vector3(0, 0, -0.85)), Vector3(0.14, 1.05, -0.06)))
		_append_rough_box(st_bow, Vector3(0.07, 0.07, 0.06), Transform3D(Basis(), Vector3(0, 1.05, -0.05)), 0.0, 1)
		assets["mesh_bow"] = st_bow.commit()
		assets["bow_mat"] = PS2Materials.make_unshaded(Color(1.0, 0.44, 0.68))

		# Pupila vertical negra (encima del iris)
		var st_pupil = SurfaceTool.new(); st_pupil.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_sphere(st_pupil, 0.042, Transform3D(Basis.from_scale(Vector3(0.55, 1.0, 0.5)), Vector3(-0.115, 0.695, 0.274)), 6, 3)
		_append_sphere(st_pupil, 0.042, Transform3D(Basis.from_scale(Vector3(0.55, 1.0, 0.5)), Vector3(0.115, 0.695, 0.274)), 6, 3)
		assets["mesh_pupil"] = st_pupil.commit()
		assets["pupil_mat"] = PS2Materials.make_unshaded(Color(0.08, 0.04, 0.06))

		# Brillo blanco pequeño en cada ojo (highlight tipo anime)
		var st_shine = SurfaceTool.new(); st_shine.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_sphere(st_shine, 0.025, Transform3D(Basis(), Vector3(-0.102, 0.715, 0.278)), 5, 3)
		_append_sphere(st_shine, 0.025, Transform3D(Basis(), Vector3(0.128, 0.715, 0.278)), 5, 3)
		assets["mesh_shine"] = st_shine.commit()
		assets["shine_mat"] = PS2Materials.make_unshaded(Color(1.0, 1.0, 1.0))

		# Bigotes finos de gatita
		var st_whisk = SurfaceTool.new(); st_whisk.begin(Mesh.PRIMITIVE_TRIANGLES)
		for side in [-1.0, 1.0]:
			for k in range(3):
				var wy = 0.54 + float(k) * 0.035
				var wz = 0.25 + float(k) * 0.015
				var rot = Vector3(0, 0, side * (0.20 - float(k) * 0.18))
				_append_rough_box(st_whisk, Vector3(0.16, 0.009, 0.009), Transform3D(Basis.from_euler(Vector3(0, side * 0.20, rot.z)), Vector3(side * 0.22, wy, wz)), 0.0, 1)
		assets["mesh_whisker"] = st_whisk.commit()
		assets["whisker_mat"] = PS2Materials.make_unshaded(Color(1.0, 0.96, 0.90))

		var st_jaw = SurfaceTool.new(); st_jaw.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_rough_box(st_jaw, Vector3(0.24, 0.08, 0.16), Transform3D(Basis(), Vector3(0, -0.04, 0.06)), 0.02, 17)
		for fx in [-0.09, -0.03, 0.03, 0.09]:
			_append_cyl(st_jaw, 0.004, 0.025, 0.09, 4, Transform3D(Basis.from_euler(Vector3(PI, 0, 0)), Vector3(fx, 0.02, 0.12)))
		assets["mesh_jaw"] = st_jaw.commit()
		assets["jaw_mat"] = PS2Materials.make_unshaded(Color(1.0, 0.96, 0.88))

		var st_tuft = SurfaceTool.new(); st_tuft.begin(Mesh.PRIMITIVE_TRIANGLES)
		var tf = SphereMesh.new(); tf.radius = 0.14; tf.height = 0.28; tf.radial_segments = 6; tf.rings = 3
		st_tuft.append_from(tf, 0, Transform3D())
		assets["mesh_tuft"] = st_tuft.commit()

		# Manchas calico irregulares dark-fantasy: varias cajas superpuestas, asimétricas, jitter alto
		var patch_o_mat = PS2Materials.make_flat_mat(Color(0.88, 0.38, 0.06), 0.92, 0.0, Color(0.46, 0.14, 0.02), 0.18)
		var patch_b_mat = PS2Materials.make_flat_mat(Color(0.10, 0.08, 0.12), 0.95, 0.0, Color(0.18, 0.06, 0.22), 0.14)
		assets["patch_orange_mat"] = patch_o_mat
		assets["patch_black_mat"] = patch_b_mat

		# Mancha naranja: lomo derecho + hombro, 3 cajas irregulares
		var st_orange = SurfaceTool.new(); st_orange.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_rough_box(st_orange, Vector3(0.11, 0.22, 0.18), Transform3D(Basis.from_euler(Vector3(0.0, 0.18, 0.12)), Vector3(0.20, 0.14, 0.00)), 0.10, 71)
		_append_rough_box(st_orange, Vector3(0.07, 0.14, 0.12), Transform3D(Basis.from_euler(Vector3(0.0, -0.22, 0.08)), Vector3(0.18, -0.04, -0.06)), 0.09, 72)
		_append_rough_box(st_orange, Vector3(0.06, 0.09, 0.10), Transform3D(Basis.from_euler(Vector3(0.1, 0.30, -0.10)), Vector3(0.26, 0.22, 0.08)), 0.11, 73)
		assets["mesh_patch_orange"] = st_orange.commit()

		# Mancha negra: hombro izquierdo + costado, forma irregular asimétrica
		var st_black = SurfaceTool.new(); st_black.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_rough_box(st_black, Vector3(0.10, 0.20, 0.14), Transform3D(Basis.from_euler(Vector3(0.0, -0.20, -0.14)), Vector3(-0.21, 0.06, -0.02)), 0.10, 81)
		_append_rough_box(st_black, Vector3(0.06, 0.10, 0.09), Transform3D(Basis.from_euler(Vector3(0.08, 0.15, 0.20)), Vector3(-0.17, 0.20, 0.06)), 0.09, 82)
		_append_rough_box(st_black, Vector3(0.08, 0.07, 0.11), Transform3D(Basis.from_euler(Vector3(-0.1, -0.25, -0.08)), Vector3(-0.24, -0.06, 0.04)), 0.12, 83)
		assets["mesh_patch_black"] = st_black.commit()

	# Reemplazar meshes con versiones bakeadas si están disponibles
	for mk in _baked_meshes:
		assets[mk] = _baked_meshes[mk]

	_cat_assets_cache[character_id] = assets
	return assets

# ==============================================================================
# NEGRO: gato negro atlético, cuerpo a cuerpo, ojos verde eléctrico
# ==============================================================================
static func _get_negro_assets() -> Dictionary:
	if _cat_assets_cache.has("negro"):
		return _cat_assets_cache["negro"]
	# Cargar meshes bakeadas si existen
	var _neg_baked: Dictionary = {}
	var neg_prefix = "res://assets/baked/meshes/char_negro_"
	for mk in ["mesh_body","mesh_chest","mesh_ear","mesh_eye","mesh_hem",
			   "mesh_pupil","mesh_shine","mesh_claw"]:
		var p = neg_prefix + mk + ".res"
		if ResourceLoader.exists(p):
			_neg_baked[mk] = load(p)

	var fur_dark  = PS2Materials.make_flat_mat(Color(0.07, 0.07, 0.09), 0.78, 0.10, Color(0.08, 0.26, 0.10), 0.32)
	var fur_chest = PS2Materials.make_flat_mat(Color(0.12, 0.12, 0.16), 0.80, 0.05, Color(0.06, 0.18, 0.08), 0.18)
	# Collar: banda fina verde que se hornea junto con el cuerpo → sin superposición
	var collar_mat = PS2Materials.make_unshaded(Color(0.14, 0.72, 0.22))
	var inner_ear  = PS2Materials.make_flat_mat(Color(0.30, 0.06, 0.12), 0.9)
	var eye_glow   = PS2Materials.make_unshaded(Color(0.18, 1.0, 0.28))
	var claw_mat   = PS2Materials.make_unshaded(Color(0.90, 0.92, 0.84))

	# ── CUERPO + CABEZA + OREJAS (una sola mesh batched) ──────────────────────
	var st_fur = SurfaceTool.new(); st_fur.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Torso: cilindro único, radio cuidadosamente elegido para no penetrar el pecho
	_append_cyl(st_fur, 0.22, 0.28, 0.68, 7, Transform3D(Basis(), Vector3(0, 0.0, 0)))
	# Cabeza esférica robusta, centrada justo encima del torso
	_append_sphere(st_fur, 0.28, Transform3D(Basis.from_scale(Vector3(1.06, 0.98, 1.0)), Vector3(0, 0.72, 0.0)), 8, 5)
	# Orejas puntiagudas simétricas
	_append_cyl(st_fur, 0.008, 0.11, 0.28, 4, Transform3D(Basis.from_euler(Vector3(0.0, 0.28, 0.24)), Vector3(-0.18, 0.98, 0.0)))
	_append_cyl(st_fur, 0.008, 0.11, 0.28, 4, Transform3D(Basis.from_euler(Vector3(0.0, -0.28, -0.24)), Vector3( 0.18, 0.98, 0.0)))

	# ── PECHO (patch claro frontal, cuidadosamente alineado con el torso) ─────
	var st_chest = SurfaceTool.new(); st_chest.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Pecho: caja estrecha y poco profunda, z=0.18 = ras de la superficie del cilindro
	_append_rough_box(st_chest, Vector3(0.22, 0.28, 0.08), Transform3D(Basis(), Vector3(0, 0.08, 0.18)), 0.02, 113)
	# Mentón/hocico: caja pequeña pegada a la cara
	_append_rough_box(st_chest, Vector3(0.16, 0.10, 0.06), Transform3D(Basis(), Vector3(0, 0.60, 0.26)), 0.02, 114)

	# ── INTERIOR DE OREJAS + NARIZ ────────────────────────────────────────────
	var st_ear = SurfaceTool.new(); st_ear.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_cyl(st_ear, 0.004, 0.058, 0.18, 4, Transform3D(Basis.from_euler(Vector3(0.0, 0.28, 0.24)), Vector3(-0.18, 0.96, 0.03)))
	_append_cyl(st_ear, 0.004, 0.058, 0.18, 4, Transform3D(Basis.from_euler(Vector3(0.0, -0.28, -0.24)), Vector3( 0.18, 0.96, 0.03)))
	_append_rough_box(st_ear, Vector3(0.05, 0.03, 0.02), Transform3D(Basis(), Vector3(0, 0.63, 0.27)), 0.0, 1)

	# ── OJOS: iris verde, pupila, brillo (todo separado para capas) ───────────
	var st_eye = SurfaceTool.new(); st_eye.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Iris: esferas muy achatadas en Z, pegadas a la superficie de la cabeza (z≈0.27)
	_append_sphere(st_eye, 0.068, Transform3D(Basis.from_scale(Vector3(1.30, 1.05, 0.30)), Vector3(-0.12, 0.72, 0.265)), 7, 4)
	_append_sphere(st_eye, 0.068, Transform3D(Basis.from_scale(Vector3(1.30, 1.05, 0.30)), Vector3( 0.12, 0.72, 0.265)), 7, 4)

	var st_pupil = SurfaceTool.new(); st_pupil.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_sphere(st_pupil, 0.036, Transform3D(Basis.from_scale(Vector3(0.45, 1.0, 0.35)), Vector3(-0.12, 0.72, 0.278)), 6, 3)
	_append_sphere(st_pupil, 0.036, Transform3D(Basis.from_scale(Vector3(0.45, 1.0, 0.35)), Vector3( 0.12, 0.72, 0.278)), 6, 3)

	var st_shine = SurfaceTool.new(); st_shine.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_sphere(st_shine, 0.019, Transform3D(Basis(), Vector3(-0.108, 0.738, 0.283)), 5, 3)
	_append_sphere(st_shine, 0.019, Transform3D(Basis(), Vector3( 0.132, 0.738, 0.283)), 5, 3)

	# ── HEM / DETALLE DE LOMO (mínimo, solo una franja) ──────────────────────
	var st_hem = SurfaceTool.new(); st_hem.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_rough_box(st_hem, Vector3(0.36, 0.08, 0.05), Transform3D(Basis(), Vector3(0, -0.06, 0)), 0.05, 123)

	# ── GARRAS: cilindros cortos, en coordenadas locales del antebrazo ────────
	# Se instancian como nodos hijo del brazo en build_cat_rig, NO horneados en mesh_body
	# La mesh aquí define 3 garras en espacio local del extremo del brazo (y≈0, z=hacia delante)
	var st_claw = SurfaceTool.new(); st_claw.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ci in range(3):
		var cx2 = (ci - 1) * 0.055
		_append_cyl(st_claw, 0.006, 0.022, 0.12, 4,
			Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)), Vector3(cx2, 0.02, 0.10)))

	var assets = {
		"fur_dark":   fur_dark,
		"fur_chest":  fur_chest,
		"scarf_col":  collar_mat,
		"cape_dark":  PS2Materials.make_flat_mat(Color(0.08, 0.08, 0.10), 0.90),
		"iron_col":   PS2Materials.get_mat("iron"),
		"inner_ear":  inner_ear,
		"eye_glow":   eye_glow,
		"eye_sleep":  PS2Materials.make_unshaded(Color(0.04, 0.14, 0.06)),
		"mesh_body":  st_fur.commit(),
		"mesh_chest": st_chest.commit(),
		"mesh_ear":   st_ear.commit(),
		"mesh_eye":   st_eye.commit(),
		"mesh_hem":   st_hem.commit(),
		"mesh_pupil": st_pupil.commit(),
		"pupil_mat":  PS2Materials.make_unshaded(Color(0.03, 0.05, 0.03)),
		"mesh_shine": st_shine.commit(),
		"shine_mat":  PS2Materials.make_unshaded(Color(1.0, 1.0, 1.0)),
		"mesh_claw":  st_claw.commit(),
		"claw_mat":   claw_mat,
	}
	# Reemplazar con meshes bakeadas si están disponibles
	for mk in _neg_baked:
		assets[mk] = _neg_baked[mk]

	_cat_assets_cache["negro"] = assets
	return assets

# ==============================================================================
# DIAMOND: Gato acorazado con armadura de diamante (estilo Minecraft PS2)
# Cuerpo cuadrado y robusto, pecho de placas azul-cian, orejas con casco,
# ojos amarillo verdoso, botas de hierro, hombreras, cola recta negra.
# ==============================================================================
static func _get_diamond_assets() -> Dictionary:
	if _cat_assets_cache.has("diamond"):
		return _cat_assets_cache["diamond"]

	# Cargar meshes bakeadas si existen
	var _dia_baked: Dictionary = {}
	var dia_prefix = "res://assets/baked/meshes/char_diamond_"
	for mk in ["mesh_body","mesh_chest","mesh_ear","mesh_eye","mesh_hem",
			   "mesh_pupil","mesh_shine"]:
		var p = dia_prefix + mk + ".res"
		if ResourceLoader.exists(p):
			_dia_baked[mk] = load(p)

	# Materiales
	var armor_main  = PS2Materials.make_flat_mat(Color(0.26, 0.82, 0.80), 0.60, 0.18, Color(0.08, 0.40, 0.42), 0.35)
	var armor_dark  = PS2Materials.make_flat_mat(Color(0.14, 0.52, 0.56), 0.65, 0.15, Color(0.04, 0.22, 0.26), 0.28)
	var armor_trim  = PS2Materials.make_flat_mat(Color(0.06, 0.08, 0.10), 0.80, 0.20, Color(0.14, 0.26, 0.30), 0.18)
	var fur_dark    = PS2Materials.make_flat_mat(Color(0.08, 0.08, 0.10), 0.85, 0.05, Color(0.04, 0.10, 0.12), 0.12)
	var eye_glow    = PS2Materials.make_unshaded(Color(0.88, 0.96, 0.32))
	var inner_ear   = PS2Materials.make_flat_mat(Color(0.18, 0.60, 0.65), 0.7)

	# ── CUERPO + CABEZA (armadura cúbica tipo Minecraft) ──────────────────────
	var st_fur = SurfaceTool.new(); st_fur.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Torso cuadrado con placas de armadura
	_append_rough_box(st_fur, Vector3(0.58, 0.68, 0.44), Transform3D(Basis(), Vector3(0, 0.0, 0)), 0.03, 501)
	# Cabeza cúbica característica Minecraft
	_append_rough_box(st_fur, Vector3(0.52, 0.52, 0.50), Transform3D(Basis(), Vector3(0, 0.68, 0.0)), 0.03, 502)
	# Visera del casco (placa superior)
	_append_rough_box(st_fur, Vector3(0.56, 0.08, 0.54), Transform3D(Basis(), Vector3(0, 0.96, -0.01)), 0.02, 503)
	# Orejas cuadradas con placa de casco
	_append_rough_box(st_fur, Vector3(0.14, 0.18, 0.14), Transform3D(Basis(), Vector3(-0.18, 1.00, 0.0)), 0.02, 504)
	_append_rough_box(st_fur, Vector3(0.14, 0.18, 0.14), Transform3D(Basis(), Vector3( 0.18, 1.00, 0.0)), 0.02, 505)

	# ── PECHO / PLACAS FRONTALES ──────────────────────────────────────────────
	var st_chest = SurfaceTool.new(); st_chest.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Placa pectoral grande
	_append_rough_box(st_chest, Vector3(0.46, 0.44, 0.08), Transform3D(Basis(), Vector3(0, 0.08, 0.24)), 0.02, 511)
	# Placa abdominal
	_append_rough_box(st_chest, Vector3(0.38, 0.22, 0.07), Transform3D(Basis(), Vector3(0, -0.26, 0.23)), 0.02, 512)
	# Placa facial (mentón y mejillas)
	_append_rough_box(st_chest, Vector3(0.44, 0.22, 0.06), Transform3D(Basis(), Vector3(0, 0.62, 0.26)), 0.02, 513)
	# Hombreras
	_append_rough_box(st_chest, Vector3(0.16, 0.14, 0.42), Transform3D(Basis(), Vector3(-0.37, 0.28, 0.02)), 0.03, 514)
	_append_rough_box(st_chest, Vector3(0.16, 0.14, 0.42), Transform3D(Basis(), Vector3( 0.37, 0.28, 0.02)), 0.03, 515)

	# ── INTERIOR OREJAS + NARIZ ───────────────────────────────────────────────
	var st_ear = SurfaceTool.new(); st_ear.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_rough_box(st_ear, Vector3(0.08, 0.10, 0.06), Transform3D(Basis(), Vector3(-0.18, 1.00, 0.06)), 0.0, 1)
	_append_rough_box(st_ear, Vector3(0.08, 0.10, 0.06), Transform3D(Basis(), Vector3( 0.18, 1.00, 0.06)), 0.0, 1)
	_append_rough_box(st_ear, Vector3(0.08, 0.05, 0.04), Transform3D(Basis(), Vector3(0, 0.70, 0.27)), 0.0, 1)

	# ── OJOS: iris amarillo-verde, pupila, brillo ─────────────────────────────
	var st_eye = SurfaceTool.new(); st_eye.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_rough_box(st_eye, Vector3(0.12, 0.09, 0.03), Transform3D(Basis(), Vector3(-0.13, 0.72, 0.263)), 0.0, 1)
	_append_rough_box(st_eye, Vector3(0.12, 0.09, 0.03), Transform3D(Basis(), Vector3( 0.13, 0.72, 0.263)), 0.0, 1)

	var st_pupil = SurfaceTool.new(); st_pupil.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_rough_box(st_pupil, Vector3(0.06, 0.09, 0.02), Transform3D(Basis(), Vector3(-0.13, 0.72, 0.278)), 0.0, 1)
	_append_rough_box(st_pupil, Vector3(0.06, 0.09, 0.02), Transform3D(Basis(), Vector3( 0.13, 0.72, 0.278)), 0.0, 1)

	var st_shine = SurfaceTool.new(); st_shine.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_sphere(st_shine, 0.018, Transform3D(Basis(), Vector3(-0.106, 0.730, 0.284)), 5, 3)
	_append_sphere(st_shine, 0.018, Transform3D(Basis(), Vector3( 0.148, 0.730, 0.284)), 5, 3)

	# ── HEM / DETALLE ESPALDA ─────────────────────────────────────────────────
	var st_hem = SurfaceTool.new(); st_hem.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_rough_box(st_hem, Vector3(0.52, 0.12, 0.08), Transform3D(Basis(), Vector3(0, -0.08, -0.24)), 0.04, 521)

	var assets = {
		"fur_dark":   fur_dark,
		"fur_chest":  armor_main,
		"scarf_col":  armor_trim,
		"cape_dark":  armor_dark,
		"iron_col":   PS2Materials.get_mat("iron"),
		"inner_ear":  inner_ear,
		"eye_glow":   eye_glow,
		"eye_sleep":  PS2Materials.make_unshaded(Color(0.14, 0.26, 0.30)),
		"mesh_body":  st_fur.commit(),
		"mesh_chest": st_chest.commit(),
		"mesh_ear":   st_ear.commit(),
		"mesh_eye":   st_eye.commit(),
		"mesh_hem":   st_hem.commit(),
		"mesh_pupil": st_pupil.commit(),
		"pupil_mat":  PS2Materials.make_unshaded(Color(0.04, 0.06, 0.04)),
		"mesh_shine": st_shine.commit(),
		"shine_mat":  PS2Materials.make_unshaded(Color(1.0, 1.0, 1.0)),
		# materiales de armadura extra para los brazos/patas/botas
		"armor_main": armor_main,
		"armor_dark": armor_dark,
		"armor_trim": armor_trim,
	}
	for mk in _dia_baked:
		assets[mk] = _dia_baked[mk]

	_cat_assets_cache["diamond"] = assets
	return assets


# ==============================================================================
# PERSONAJES JUGABLES VOXEL / PIXEL ART (ESTILO MINECRAFT DARK FANTASY)
# - Cajas nítidas (jitter 0) fusionadas por material y pivote (pocos draw calls)
# - Texturas pixel art 16x16 con filtro NEAREST (PS2Materials.make_pixel_mat)
# - Rig compatible: root, body, arm_l, arm_r, leg_l, leg_r, tail, cape,
#   cape_s2, cape_s3, eyes (+ jaw para Pelu)
# ==============================================================================
static var _negro_claws_mesh: ArrayMesh = null

static func _mat_pix(key: String, tex_id: String, emission: Color = Color.BLACK, emission_energy: float = 0.0, uv_scale: Vector2 = Vector2.ONE, roughness: float = 0.86, metallic: float = 0.0) -> StandardMaterial3D:
	return PS2Materials.make_pixel_mat("pixmat_" + key, tex_id, emission, emission_energy, uv_scale, roughness, metallic)

static func _vbox(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, nm: String = "") -> MeshInstance3D:
	return add_box(parent, size, pos, mat, rot_deg, nm, 0.0, 1)

static func _item(size: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> Array:
	return [size, Transform3D(Basis.from_euler(rot_deg * (PI / 180.0)), pos)]

static func _seg_item(a: Vector3, b: Vector3, w: float, h: float = -1.0) -> Array:
	# Caja alargada entre dos puntos (para colas y bufandas voxel)
	var d = b - a
	var length = maxf(0.0001, d.length())
	if h < 0.0:
		h = w
	var dir = d / length
	var up = Vector3.UP if absf(dir.y) < 0.92 else Vector3.RIGHT
	return [Vector3(w, h, length), Transform3D(Basis.looking_at(dir, up), (a + b) * 0.5)]

static func _vmerge(parent: Node3D, items: Array, mat: Material, nm: String = "") -> MeshInstance3D:
	# Fusiona varias cajas del mismo material en una sola MeshInstance3D
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for it in items:
		var bm = BoxMesh.new()
		bm.size = it[0]
		st.append_from(bm, 0, it[1])
	var mi = MeshInstance3D.new()
	if nm != "":
		mi.name = nm
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

# ==============================================================================
# DIAMOND: Gato acorazado con armadura de diamante pixelada (referencia Minecraft)
# Cabeza cúbica con yelmo (banda frontal, carrilleras, protector nasal),
# orejas oscuras con interior rosa, ojos amarillo-verde, bigotes grises,
# peto y hombreras de diamante, brazos oscuros, grebas/botas cyan, cola oscura.
# ==============================================================================
static func _build_diamond_rig() -> Dictionary:
	var armor   = _mat_pix("d_armor", "pix_diamond_armor", Color(0.045, 0.28, 0.30), 0.28, Vector2.ONE, 0.55, 0.20)
	var legs_m  = _mat_pix("d_legs", "pix_diamond_armor", Color(0.045, 0.28, 0.30), 0.28, Vector2(1.0, 2.0), 0.55, 0.20)
	var boots_m = _mat_pix("d_boots", "pix_diamond_boots", Color(0.045, 0.28, 0.30), 0.28, Vector2.ONE, 0.55, 0.20)
	var dark_m  = _mat_pix("d_dark", "pix_diamond_armor_dark", Color(0.02, 0.12, 0.14), 0.22, Vector2.ONE, 0.65, 0.15)
	var light_m = _mat_pix("d_light", "pix_diamond_armor_light", Color(0.10, 0.40, 0.40), 0.30, Vector2.ONE, 0.50, 0.20)
	var glint_m = _mat_pix("d_glint", "pix_diamond_glint", Color(0.20, 0.55, 0.55), 0.42, Vector2.ONE, 0.45, 0.20)
	var fur_m   = _mat_pix("d_fur", "pix_diamond_fur", Color(0.04, 0.035, 0.06), 0.24, Vector2.ONE, 0.90)
	var fur_arm = _mat_pix("d_fur_arm", "pix_diamond_fur", Color(0.04, 0.035, 0.06), 0.24, Vector2(1.0, 3.0), 0.90)
	var fur_lt  = _mat_pix("d_fur_lt", "pix_diamond_fur_light", Color(0.05, 0.045, 0.07), 0.24, Vector2.ONE, 0.90)
	var ear_m   = _mat_pix("d_ear", "pix_diamond_ear", Color(0.22, 0.10, 0.16), 0.22, Vector2.ONE, 0.90)
	var eye_m   = PS2Materials.make_unshaded(Color(0.80, 0.82, 0.48))
	var whisk_m = PS2Materials.make_unshaded(Color(0.62, 0.61, 0.68))
	var nose_m  = PS2Materials.make_unshaded(Color(0.07, 0.055, 0.08))

	var root = Node3D.new(); root.name = "CatRig"
	var body = Node3D.new(); body.name = "BodyPivot"; body.position = Vector3(0, 0.68, 0); root.add_child(body)

	# ── Peto, tirantes, hombreras (sin yelmo — el yelmo está en HeadPivot) ──
	# Peto y tirantes (hombreras separadas — la derecha va en arm_r para moverse con el brazo)
	_vmerge(body, [
		_item(Vector3(0.43, 0.47, 0.245), Vector3(0, 0.18, 0)),
		_item(Vector3(0.115, 0.11, 0.245), Vector3(-0.1575, 0.455, 0)),
		_item(Vector3(0.115, 0.11, 0.245), Vector3( 0.1575, 0.455, 0)),
		_item(Vector3(0.265, 0.25, 0.285), Vector3(-0.36, 0.50, 0.0), Vector3(0, 0, 5)),
	], armor, "Armor")

	_vmerge(body, [
		_item(Vector3(0.38, 0.10, 0.225), Vector3(0, -0.075, 0)),
		_item(Vector3(0.272, 0.045, 0.292), Vector3(-0.349, 0.361, 0.0), Vector3(0, 0, 5)),
		_item(Vector3(0.272, 0.045, 0.292), Vector3( 0.349, 0.361, 0.0), Vector3(0, 0, -5)),
	], dark_m, "ArmorDark")

	_vbox(body, Vector3(0.445, 0.055, 0.255), Vector3(0, -0.035, 0), light_m, Vector3.ZERO, "Belt")
	_vmerge(body, [
		_item(Vector3(0.09, 0.07, 0.03), Vector3(0, -0.035, 0.132)),
	], glint_m, "Glint")

	# ── Pelaje oscuro: torso y orejas (el torso es un nodo separado del cuerpo) ──
	_vmerge(body, [
		_item(Vector3(0.40, 0.60, 0.22), Vector3(0, 0.22, 0)),
	], fur_m, "FurTorso")

	# HeadPivot: nodo separado para rotación de cabeza independiente
	var head = Node3D.new(); head.name = "HeadPivot"
	head.position = Vector3(0, 0.56, 0)   # pivot en base del cuello
	body.add_child(head)
	_vmerge(head, [
		_item(Vector3(0.42, 0.42, 0.42), Vector3(0, 0.17, 0)),
	], fur_m, "FurHead")
	var d_ear_l = Node3D.new(); d_ear_l.name = "EarL"; d_ear_l.position = Vector3(-0.155, 0.41, -0.055); head.add_child(d_ear_l)
	var d_ear_r = Node3D.new(); d_ear_r.name = "EarR"; d_ear_r.position = Vector3( 0.155, 0.41, -0.055); head.add_child(d_ear_r)
	for d_ear in [d_ear_l, d_ear_r]:
		_vmerge(d_ear, [_item(Vector3(0.115, 0.17, 0.085), Vector3(0, 0.04, 0))], fur_m, "Ear")
		_vmerge(d_ear, [_item(Vector3(0.062, 0.105, 0.022), Vector3(0, 0.03, 0.051))], ear_m, "EarInner")
	# Yelmo, carrilleras y protector nasal — en head también
	_vmerge(head, [
		_item(Vector3(0.47, 0.15, 0.47), Vector3(0, 0.325, 0)),
		_item(Vector3(0.05, 0.27, 0.25), Vector3(-0.2275, 0.185, 0.105)),
		_item(Vector3(0.05, 0.27, 0.25), Vector3( 0.2275, 0.185, 0.105)),
		_item(Vector3(0.47, 0.24, 0.05), Vector3(0, 0.18, -0.2275)),
		_item(Vector3(0.08, 0.16, 0.055), Vector3(0, 0.285, 0.222)),
	], armor, "Helmet")

	# Ojos, bigotes y nariz — colgados del head
	var eye_mi = _vmerge(head, [
		_item(Vector3(0.075, 0.115, 0.02), Vector3(-0.105, 0.175, 0.213)),
		_item(Vector3(0.075, 0.115, 0.02), Vector3( 0.105, 0.175, 0.213)),
	], eye_m, "Eyes")
	var whisk_items: Array = []
	for side in [-1.0, 1.0]:
		var rows = [[0.10, 7.0], [0.065, 0.0], [0.030, -6.0]]
		for r in rows:
			whisk_items.append(_item(Vector3(0.095, 0.014, 0.016), Vector3(side * 0.19, r[0], 0.23), Vector3(0, 0, side * r[1])))
	_vmerge(head, whisk_items, whisk_m, "Whiskers")
	_vbox(head, Vector3(0.038, 0.026, 0.02), Vector3(0, 0.108, 0.218), nose_m, Vector3.ZERO, "Nose")

	# ── Brazos oscuros con mano más clara ──
	var arm_l = Node3D.new(); arm_l.name = "ArmL"; arm_l.position = Vector3(-0.32, 0.49, 0.0); body.add_child(arm_l)
	var arm_r = Node3D.new(); arm_r.name = "ArmR"; arm_r.position = Vector3( 0.32, 0.49, 0.0); body.add_child(arm_r)
	for arm in [arm_l, arm_r]:
		_vbox(arm, Vector3(0.19, 0.40, 0.19), Vector3(0, -0.20, 0), fur_arm, Vector3.ZERO, "Arm")
		_vbox(arm, Vector3(0.196, 0.19, 0.196), Vector3(0, -0.475, 0), fur_lt, Vector3.ZERO, "Hand")
	# Hombrera derecha en arm_r para que se mueva con el brazo
	_vbox(arm_r, Vector3(0.265, 0.25, 0.285), Vector3(0.04, 0.09, 0.0), armor, Vector3(0, 0, -5), "PauldronR")

	# ── Piernas: grebas de diamante + botas grandes con suela oscura ──
	var leg_l = Node3D.new(); leg_l.name = "LegL"; leg_l.position = Vector3(-0.115, 0.62, 0.0); root.add_child(leg_l)
	var leg_r = Node3D.new(); leg_r.name = "LegR"; leg_r.position = Vector3( 0.115, 0.62, 0.0); root.add_child(leg_r)
	for leg in [leg_l, leg_r]:
		_vbox(leg, Vector3(0.205, 0.44, 0.22), Vector3(0, -0.20, 0), legs_m, Vector3.ZERO, "Legging")
		_vbox(leg, Vector3(0.25, 0.25, 0.28), Vector3(0, -0.495, 0.02), boots_m, Vector3.ZERO, "Boot")
		_vmerge(leg, [
			_item(Vector3(0.215, 0.035, 0.23), Vector3(0, -0.355, 0)),
			_item(Vector3(0.252, 0.035, 0.282), Vector3(0, -0.6025, 0.02)),
		], dark_m, "BootTrim")

	# ── Cola oscura gruesa curvada hacia un lado ──
	var tail_pivot = Node3D.new(); tail_pivot.name = "TailPivot"; tail_pivot.position = Vector3(0, -0.03, -0.125); body.add_child(tail_pivot)
	var tp = [Vector3(0.0, 0.0, 0.02), Vector3(0.06, -0.03, -0.13), Vector3(0.19, -0.09, -0.23), Vector3(0.34, -0.13, -0.27), Vector3(0.47, -0.10, -0.26), Vector3(0.56, 0.0, -0.22)]
	var tw = [0.10, 0.094, 0.088, 0.082, 0.076]
	var tail_items: Array = []
	for i in range(5):
		tail_items.append(_seg_item(tp[i], tp[i + 1], tw[i]))
	tail_items.append(_item(Vector3(0.08, 0.08, 0.08), tp[5] + Vector3(0.015, 0.02, 0.0), Vector3(12, 14, 0)))
	_vmerge(tail_pivot, tail_items, fur_m, "Tail")

	# ── Pivotes de capa vacíos (compatibilidad con física/animación) ──
	var cape_p1 = Node3D.new(); cape_p1.name = "CapeSeg1"; cape_p1.position = Vector3(0, 0.29, -0.15); body.add_child(cape_p1)
	var cape_p2 = Node3D.new(); cape_p2.name = "CapeSeg2"; cape_p2.position = Vector3(0, -0.10, 0); cape_p1.add_child(cape_p2)
	var cape_p3 = Node3D.new(); cape_p3.name = "CapeSeg3"; cape_p3.position = Vector3(0, -0.10, 0); cape_p2.add_child(cape_p3)

	var rig := {
		"root": root, "body": body, "head": head, "arm_l": arm_l, "arm_r": arm_r,
		"cape": cape_p1, "cape_s2": cape_p2, "cape_s3": cape_p3,
		"leg_l": leg_l, "leg_r": leg_r, "tail": tail_pivot, "eyes": eye_mi,
		"ear_l": d_ear_l, "ear_r": d_ear_r, "ears": [d_ear_l, d_ear_r],
	}
	load("res://scripts/dia_style.gd").apply(rig)
	return rig

# ==============================================================================
# CAT: Gato Guerrero gótico (pelaje índigo, peto claro, bufanda y capa rojas,
# hombrera de hierro, guantelete, botas de hierro, orejas altas y cola clara)
# ==============================================================================
static func _build_cat_rig() -> Dictionary:
	var fur_m   = _mat_pix("cat_fur", "pix_cat_fur", Color(0.085, 0.075, 0.14), 0.26, Vector2.ONE, 0.90)
	var fur_arm = _mat_pix("cat_fur_arm", "pix_cat_fur", Color(0.085, 0.075, 0.14), 0.26, Vector2(1.0, 3.0), 0.90)
	var fur_leg = _mat_pix("cat_fur_leg", "pix_cat_fur", Color(0.085, 0.075, 0.14), 0.26, Vector2(1.0, 2.6), 0.90)
	var fur_lt  = _mat_pix("cat_fur_lt", "pix_cat_fur_light", Color(0.10, 0.09, 0.16), 0.26, Vector2.ONE, 0.90)
	var chest_m = _mat_pix("cat_chest", "pix_cat_chest", Color(0.20, 0.18, 0.25), 0.18, Vector2.ONE, 0.88)
	var scarf_m = _mat_pix("cat_scarf", "pix_cat_scarf", Color(0.30, 0.04, 0.08), 0.22, Vector2.ONE, 0.90)
	var cape_m  = _mat_pix("cat_cape", "pix_cat_cape_dark", Color(0.17, 0.025, 0.05), 0.20, Vector2(1.0, 1.4), 0.90)
	var iron_m  = _mat_pix("cat_iron", "pix_cat_iron", Color(0.10, 0.10, 0.15), 0.20, Vector2.ONE, 0.55, 0.35)
	var earin_m = _mat_pix("cat_earin", "pix_cat_ear", Color(0.24, 0.04, 0.08), 0.22, Vector2.ONE, 0.90)
	var eye_m   = PS2Materials.make_unshaded(Color(0.25, 0.98, 1.0))
	var pupil_m = PS2Materials.make_unshaded(Color(0.03, 0.07, 0.10))
	var shine_m = PS2Materials.make_unshaded(Color(0.95, 1.0, 1.0))
	var whisk_m = PS2Materials.make_unshaded(Color(0.68, 0.66, 0.78))
	var nose_m  = PS2Materials.make_unshaded(Color(0.14, 0.08, 0.12))

	var root = Node3D.new(); root.name = "CatRig"
	var body = Node3D.new(); body.name = "BodyPivot"; body.position = Vector3(0, 0.68, 0); root.add_child(body)

	# ── Pelaje: torso, cabeza y orejas altas escalonadas ──
	_vmerge(body, [
		_item(Vector3(0.38, 0.54, 0.24), Vector3(0, 0.21, 0)),
		_item(Vector3(0.40, 0.40, 0.40), Vector3(0, 0.72, 0)),
	], fur_m, "Fur")
	var c_ear_l = Node3D.new(); c_ear_l.name = "EarL"; c_ear_l.position = Vector3(-0.14, 0.82, -0.02); body.add_child(c_ear_l)
	var c_ear_r = Node3D.new(); c_ear_r.name = "EarR"; c_ear_r.position = Vector3( 0.14, 0.82, -0.02); body.add_child(c_ear_r)
	for side_i in [0, 1]:
		var c_ear: Node3D = c_ear_l if side_i == 0 else c_ear_r
		var sx: float = -1.0 if side_i == 0 else 1.0
		_vmerge(c_ear, [
			_item(Vector3(0.18, 0.13, 0.11), Vector3(0, 0.055, 0)),
			_item(Vector3(0.11, 0.12, 0.09), Vector3(sx * 0.015, 0.15, 0)),
			_item(Vector3(0.055, 0.07, 0.07), Vector3(sx * 0.025, 0.23, 0)),
		], fur_m, "Ear")
		_vmerge(c_ear, [_item(Vector3(0.085, 0.055, 0.035), Vector3(0, 0.055, 0.06))], earin_m, "EarInner")

	# ── Pecho claro, hocico y copete ──
	_vmerge(body, [
		_item(Vector3(0.21, 0.32, 0.035), Vector3(0, 0.25, 0.112)),
		_item(Vector3(0.14, 0.10, 0.03), Vector3(0, 0.035, 0.113)),
		_item(Vector3(0.14, 0.085, 0.03), Vector3(0, 0.64, 0.205)),
	], chest_m, "Chest")

	# ── Bufanda roja al cuello + hombrera derecha de tela ──
	_vmerge(body, [
		_item(Vector3(0.44, 0.10, 0.30), Vector3(0, 0.45, 0)),
		_item(Vector3(0.20, 0.07, 0.21), Vector3(0.275, 0.475, 0.0), Vector3(0, 0, -6)),
	], scarf_m, "Scarf")

	# ── Hombrera izquierda de hierro (dos placas + reborde) ──
	_vmerge(body, [
		_item(Vector3(0.23, 0.17, 0.25), Vector3(-0.295, 0.46, 0.0), Vector3(0, 0, 6)),
		_item(Vector3(0.19, 0.06, 0.21), Vector3(-0.304, 0.565, 0.0), Vector3(0, 0, 6)),
		_item(Vector3(0.235, 0.04, 0.255), Vector3(-0.286, 0.365, 0.0), Vector3(0, 0, 6)),
	], iron_m, "Pauldron")

	# ── Ojos cyan con pupila vertical y brillo ──
	var eye_mi = _vmerge(body, [
		_item(Vector3(0.10, 0.075, 0.02), Vector3(-0.10, 0.745, 0.202)),
		_item(Vector3(0.10, 0.075, 0.02), Vector3( 0.10, 0.745, 0.202)),
	], eye_m, "Eyes")
	_vmerge(body, [
		_item(Vector3(0.03, 0.078, 0.014), Vector3(-0.10, 0.745, 0.213)),
		_item(Vector3(0.03, 0.078, 0.014), Vector3( 0.10, 0.745, 0.213)),
	], pupil_m, "Pupils")
	_vmerge(body, [
		_item(Vector3(0.024, 0.026, 0.012), Vector3(-0.128, 0.762, 0.219)),
		_item(Vector3(0.024, 0.026, 0.012), Vector3( 0.072, 0.762, 0.219)),
	], shine_m, "Shine")

	# ── Bigotes y nariz ──
	var whisk_items: Array = []
	for side in [-1.0, 1.0]:
		var rows = [[0.655, 7.0], [0.62, 0.0], [0.585, -6.0]]
		for r in rows:
			whisk_items.append(_item(Vector3(0.095, 0.014, 0.016), Vector3(side * 0.20, r[0], 0.207), Vector3(0, 0, side * r[1])))
	_vmerge(body, whisk_items, whisk_m, "Whiskers")
	_vbox(body, Vector3(0.045, 0.03, 0.02), Vector3(0, 0.662, 0.228), nose_m, Vector3.ZERO, "Nose")

	# ── Brazos (guantelete de hierro en el izquierdo) ──
	var arm_l = Node3D.new(); arm_l.name = "ArmL"; arm_l.position = Vector3(-0.275, 0.44, 0.0); body.add_child(arm_l)
	var arm_r = Node3D.new(); arm_r.name = "ArmR"; arm_r.position = Vector3( 0.275, 0.44, 0.0); body.add_child(arm_r)
	for arm in [arm_l, arm_r]:
		_vbox(arm, Vector3(0.16, 0.36, 0.17), Vector3(0, -0.18, 0), fur_arm, Vector3.ZERO, "Arm")
		_vbox(arm, Vector3(0.165, 0.17, 0.175), Vector3(0, -0.425, 0), fur_lt, Vector3.ZERO, "Forearm")
	_vbox(arm_l, Vector3(0.175, 0.09, 0.185), Vector3(0, -0.405, 0), iron_m, Vector3.ZERO, "Bracer")
	_vbox(arm_l, Vector3(0.18, 0.035, 0.19), Vector3(0, -0.455, 0), iron_m, Vector3.ZERO, "BracerTrim")

	# ── Piernas con botas de hierro ──
	var leg_l = Node3D.new(); leg_l.name = "LegL"; leg_l.position = Vector3(-0.105, 0.62, 0.0); root.add_child(leg_l)
	var leg_r = Node3D.new(); leg_r.name = "LegR"; leg_r.position = Vector3( 0.105, 0.62, 0.0); root.add_child(leg_r)
	for leg in [leg_l, leg_r]:
		_vbox(leg, Vector3(0.175, 0.56, 0.20), Vector3(0, -0.26, 0), fur_leg, Vector3.ZERO, "Leg")
		_vmerge(leg, [
			_item(Vector3(0.20, 0.18, 0.25), Vector3(0, -0.53, 0.02)),
			_item(Vector3(0.21, 0.045, 0.215), Vector3(0, -0.425, 0.0)),
			_item(Vector3(0.205, 0.035, 0.255), Vector3(0, -0.6025, 0.02)),
		], iron_m, "Boot")

	# ── Capa gótica rasgada de 3 segmentos ──
	var cape_p1 = Node3D.new(); cape_p1.name = "CapeSeg1"; cape_p1.position = Vector3(0, 0.36, -0.13); body.add_child(cape_p1)
	_vbox(cape_p1, Vector3(0.42, 0.34, 0.05), Vector3(0, -0.15, -0.02), cape_m, Vector3.ZERO, "Cape1")
	var cape_p2 = Node3D.new(); cape_p2.name = "CapeSeg2"; cape_p2.position = Vector3(0, -0.30, 0.0); cape_p1.add_child(cape_p2)
	_vbox(cape_p2, Vector3(0.40, 0.26, 0.045), Vector3(0, -0.12, 0), cape_m, Vector3.ZERO, "Cape2")
	var cape_p3 = Node3D.new(); cape_p3.name = "CapeSeg3"; cape_p3.position = Vector3(0, -0.24, 0.0); cape_p2.add_child(cape_p3)
	_vmerge(cape_p3, [
		_item(Vector3(0.17, 0.18, 0.04), Vector3(-0.115, -0.07, 0)),
		_item(Vector3(0.13, 0.26, 0.04), Vector3(0.0, -0.11, 0)),
		_item(Vector3(0.10, 0.14, 0.04), Vector3(0.115, -0.05, 0)),
	], cape_m, "CapeHem")

	# ── Cola larga con punta clara ──
	var tail_pivot = Node3D.new(); tail_pivot.name = "TailPivot"; tail_pivot.position = Vector3(0, -0.03, -0.135); body.add_child(tail_pivot)
	var tp = [Vector3(0.0, 0.0, 0.03), Vector3(0.02, -0.10, -0.14), Vector3(0.05, -0.16, -0.30), Vector3(0.09, -0.07, -0.44), Vector3(0.12, 0.11, -0.51), Vector3(0.12, 0.29, -0.47), Vector3(0.10, 0.42, -0.37)]
	var tw = [0.085, 0.082, 0.08, 0.076, 0.072, 0.066]
	var tail_fur: Array = []
	for i in range(4):
		tail_fur.append(_seg_item(tp[i], tp[i + 1], tw[i]))
	_vmerge(tail_pivot, tail_fur, fur_m, "Tail")
	var tail_tip: Array = []
	for i in range(4, 6):
		tail_tip.append(_seg_item(tp[i], tp[i + 1], tw[i]))
	tail_tip.append(_item(Vector3(0.07, 0.07, 0.07), tp[6] + Vector3(0, 0.015, 0.0), Vector3(30, 0, 0)))
	_vmerge(tail_pivot, tail_tip, chest_m, "TailTip")

	add_shadow_blob(root, 0.74)
	return {
		"root": root, "body": body, "arm_l": arm_l, "arm_r": arm_r,
		"cape": cape_p1, "cape_s2": cape_p2, "cape_s3": cape_p3,
		"leg_l": leg_l, "leg_r": leg_r, "tail": tail_pivot, "eyes": eye_mi,
		"ear_l": c_ear_l, "ear_r": c_ear_r, "ears": [c_ear_l, c_ear_r],
	}

# ==============================================================================
# PELU: Gata calico MUY FLAQUITA (crema con manchas naranja/negras, lazo rosa
# en la oreja y otro en la espalda, ojos ámbar grandes con pupila y brillo,
# bigotes, cola larga rizada con borla negra, dientecitos al morder)
# ==============================================================================
static func _build_pelu_rig() -> Dictionary:
	var calico  = _mat_pix("pelu_calico", "pix_pelu_calico", Color(0.20, 0.17, 0.14), 0.16, Vector2.ONE, 0.90)
	var torso_m = _mat_pix("pelu_torso", "pix_pelu_calico", Color(0.20, 0.17, 0.14), 0.16, Vector2(1.0, 1.5), 0.90)
	var limb_m  = _mat_pix("pelu_limb", "pix_pelu_calico", Color(0.20, 0.17, 0.14), 0.16, Vector2(1.0, 4.0), 0.90)
	var cream_m = _mat_pix("pelu_cream", "pix_pelu_cream", Color(0.24, 0.20, 0.16), 0.12, Vector2.ONE, 0.90)
	var pink_m  = _mat_pix("pelu_pink", "pix_pelu_pink", Color(0.30, 0.10, 0.18), 0.18, Vector2.ONE, 0.90)
	var pinkd_m = _mat_pix("pelu_pink_dark", "pix_pelu_pink_dark", Color(0.20, 0.06, 0.11), 0.16, Vector2.ONE, 0.90)
	var bow_m   = _mat_pix("pelu_bow", "pix_pelu_bow", Color(0.42, 0.10, 0.20), 0.38, Vector2.ONE, 0.80)
	var black_m = _mat_pix("pelu_black", "pix_pelu_black", Color(0.035, 0.03, 0.045), 0.22, Vector2.ONE, 0.90)
	var orange_m = _mat_pix("pelu_orange", "pix_pelu_orange", Color(0.24, 0.09, 0.02), 0.20, Vector2.ONE, 0.90)
	var eye_m   = PS2Materials.make_unshaded(Color(1.0, 0.72, 0.18))
	var sleep_m = PS2Materials.make_unshaded(Color(0.24, 0.11, 0.16))
	var pupil_m = PS2Materials.make_unshaded(Color(0.07, 0.035, 0.05))
	var shine_m = PS2Materials.make_unshaded(Color(1.0, 1.0, 1.0))
	var whisk_m = PS2Materials.make_unshaded(Color(1.0, 0.96, 0.90))
	var nose_m  = PS2Materials.make_unshaded(Color(0.95, 0.52, 0.62))
	var jaw_m   = PS2Materials.make_unshaded(Color(1.0, 0.96, 0.88))

	var root = Node3D.new(); root.name = "CatRig"
	var body = Node3D.new(); body.name = "BodyPivot"; body.position = Vector3(0, 0.68, 0); root.add_child(body)

	# ── Cuerpo delgadito: torso estrecho, cabeza y orejitas ──
	_vbox(body, Vector3(0.32, 0.50, 0.21), Vector3(0, 0.20, 0), torso_m, Vector3.ZERO, "Torso")
	_vmerge(body, [
		_item(Vector3(0.38, 0.38, 0.38), Vector3(0, 0.66, 0)),
	], calico, "CalicoHead")
	var p_ear_l = Node3D.new(); p_ear_l.name = "EarL"; p_ear_l.position = Vector3(-0.125, 0.845, -0.02); body.add_child(p_ear_l)
	var p_ear_r = Node3D.new(); p_ear_r.name = "EarR"; p_ear_r.position = Vector3( 0.125, 0.845, -0.02); body.add_child(p_ear_r)
	# Orejas: izquierda con punta negra, derecha con punta naranja (calico)
	_vmerge(p_ear_l, [_item(Vector3(0.11, 0.10, 0.085), Vector3(0, 0.05, 0))], calico, "Ear")
	_vmerge(p_ear_r, [_item(Vector3(0.11, 0.10, 0.085), Vector3(0, 0.05, 0))], calico, "Ear")
	_vbox(p_ear_l, Vector3(0.072, 0.095, 0.076), Vector3(-0.01, 0.13, 0), black_m, Vector3.ZERO, "EarTipBlack")
	_vbox(p_ear_r, Vector3(0.072, 0.095, 0.076), Vector3( 0.01, 0.13, 0), orange_m, Vector3.ZERO, "EarTipOrange")
	_vmerge(p_ear_l, [_item(Vector3(0.055, 0.045, 0.03), Vector3(0, 0.045, 0.05))], pink_m, "EarInner")
	_vmerge(p_ear_r, [_item(Vector3(0.055, 0.045, 0.03), Vector3(0, 0.045, 0.05))], pink_m, "EarInner")

	# ── Pecho y hocico crema ──
	_vmerge(body, [
		_item(Vector3(0.17, 0.28, 0.03), Vector3(0, 0.23, 0.10)),
		_item(Vector3(0.15, 0.09, 0.03), Vector3(0, 0.565, 0.20)),
	], cream_m, "Cream")

	# ── Parches calico en los costados + collar rosa ──
	_vbox(body, Vector3(0.045, 0.17, 0.19), Vector3(-0.168, 0.34, -0.01), black_m, Vector3.ZERO, "PatchBlack")
	_vbox(body, Vector3(0.045, 0.16, 0.18), Vector3( 0.168, 0.06, -0.01), orange_m, Vector3.ZERO, "PatchOrange")
	_vbox(body, Vector3(0.345, 0.05, 0.235), Vector3(0, 0.43, 0), pink_m, Vector3.ZERO, "Collar")

	# ── Lazo rosa en la oreja izquierda ──
	var bow_a = Vector3(-0.04, 0.11, 0.045)
	_vmerge(p_ear_l, [
		_item(Vector3(0.105, 0.075, 0.05), bow_a + Vector3(-0.062, 0.012, 0.0), Vector3(0, 0, 20)),
		_item(Vector3(0.105, 0.075, 0.05), bow_a + Vector3( 0.062, 0.012, 0.0), Vector3(0, 0, -20)),
		_item(Vector3(0.05, 0.055, 0.058), bow_a + Vector3(0, 0.0, 0.004)),
	], bow_m, "EarBow")
	_vmerge(p_ear_l, [
		_item(Vector3(0.035, 0.08, 0.03), bow_a + Vector3(-0.028, -0.055, -0.005), Vector3(0, 0, 15)),
		_item(Vector3(0.035, 0.08, 0.03), bow_a + Vector3( 0.028, -0.055, -0.005), Vector3(0, 0, -15)),
	], pinkd_m, "EarBowTails")

	# ── Lazo rosa en la espalda (cintura) ──
	_vmerge(body, [
		_item(Vector3(0.11, 0.075, 0.035), Vector3(-0.058, 0.02, -0.118), Vector3(0, 0, 16)),
		_item(Vector3(0.11, 0.075, 0.035), Vector3( 0.058, 0.02, -0.118), Vector3(0, 0, -16)),
		_item(Vector3(0.046, 0.05, 0.045), Vector3(0, 0.02, -0.128)),
	], bow_m, "BackBow")
	_vmerge(body, [
		_item(Vector3(0.038, 0.14, 0.03), Vector3(-0.032, -0.07, -0.112), Vector3(0, 0, 10)),
		_item(Vector3(0.038, 0.14, 0.03), Vector3( 0.032, -0.07, -0.112), Vector3(0, 0, -10)),
	], pinkd_m, "BackBowTails")

	# ── Ojos ámbar grandes con pupila vertical y brillo ──
	var eye_mi = _vmerge(body, [
		_item(Vector3(0.085, 0.10, 0.02), Vector3(-0.095, 0.69, 0.193)),
		_item(Vector3(0.085, 0.10, 0.02), Vector3( 0.095, 0.69, 0.193)),
	], eye_m, "Eyes")
	_vmerge(body, [
		_item(Vector3(0.032, 0.092, 0.014), Vector3(-0.095, 0.69, 0.204)),
		_item(Vector3(0.032, 0.092, 0.014), Vector3( 0.095, 0.69, 0.204)),
	], pupil_m, "Pupils")
	_vmerge(body, [
		_item(Vector3(0.026, 0.028, 0.012), Vector3(-0.117, 0.712, 0.212)),
		_item(Vector3(0.026, 0.028, 0.012), Vector3( 0.073, 0.712, 0.212)),
	], shine_m, "Shine")

	# ── Bigotes y naricita rosa ──
	var whisk_items: Array = []
	for side in [-1.0, 1.0]:
		var rows = [[0.628, 8.0], [0.598, 0.0], [0.568, -6.0]]
		for r in rows:
			whisk_items.append(_item(Vector3(0.085, 0.012, 0.014), Vector3(side * 0.19, r[0], 0.202), Vector3(0, 0, side * r[1])))
	_vmerge(body, whisk_items, whisk_m, "Whiskers")
	_vbox(body, Vector3(0.042, 0.028, 0.02), Vector3(0, 0.592, 0.222), nose_m, Vector3.ZERO, "Nose")

	# ── Brazos delgaditos con patitas crema ──
	var arm_l = Node3D.new(); arm_l.name = "ArmL"; arm_l.position = Vector3(-0.205, 0.40, 0.0); body.add_child(arm_l)
	var arm_r = Node3D.new(); arm_r.name = "ArmR"; arm_r.position = Vector3( 0.205, 0.40, 0.0); body.add_child(arm_r)
	for arm in [arm_l, arm_r]:
		_vbox(arm, Vector3(0.115, 0.44, 0.115), Vector3(0, -0.225, 0), limb_m, Vector3.ZERO, "Arm")
		_vbox(arm, Vector3(0.12, 0.10, 0.12), Vector3(0, -0.47, 0), cream_m, Vector3.ZERO, "Paw")

	# ── Piernitas finas con patitas crema ──
	var leg_l = Node3D.new(); leg_l.name = "LegL"; leg_l.position = Vector3(-0.075, 0.62, 0.0); root.add_child(leg_l)
	var leg_r = Node3D.new(); leg_r.name = "LegR"; leg_r.position = Vector3( 0.075, 0.62, 0.0); root.add_child(leg_r)
	for leg in [leg_l, leg_r]:
		_vbox(leg, Vector3(0.115, 0.50, 0.125), Vector3(0, -0.24, 0), limb_m, Vector3.ZERO, "Leg")
		_vbox(leg, Vector3(0.125, 0.115, 0.17), Vector3(0, -0.558, 0.02), cream_m, Vector3.ZERO, "Paw")

	# ── Cola larga rizada (calico) con borla negra en la punta ──
	var tail_pivot = Node3D.new(); tail_pivot.name = "TailPivot"; tail_pivot.position = Vector3(0, -0.04, -0.105); body.add_child(tail_pivot)
	var tp = [Vector3(0.0, 0.0, 0.02), Vector3(0.04, 0.0, -0.12), Vector3(0.13, 0.09, -0.22), Vector3(0.19, 0.25, -0.25), Vector3(0.20, 0.42, -0.20), Vector3(0.16, 0.56, -0.11), Vector3(0.10, 0.64, 0.0)]
	var tw = [0.07, 0.068, 0.066, 0.064, 0.062, 0.058]
	var tail_cal: Array = []
	for i in range(5):
		tail_cal.append(_seg_item(tp[i], tp[i + 1], tw[i]))
	_vmerge(tail_pivot, tail_cal, calico, "Tail")
	var tail_black: Array = [_seg_item(tp[5], tp[6], tw[5])]
	tail_black.append(_item(Vector3(0.105, 0.105, 0.105), tp[6] + Vector3(0.0, 0.045, 0.02), Vector3(20, 0, 10)))
	_vmerge(tail_pivot, tail_black, black_m, "TailTuft")

	# ── Mandíbula del mordisco (VFX 3D de Pelu) ──
	var jaw_node = Node3D.new(); jaw_node.name = "BiteJaw"; jaw_node.position = Vector3(0.0, 0.50, 0.19); jaw_node.visible = false; body.add_child(jaw_node)
	var st_jaw = SurfaceTool.new(); st_jaw.begin(Mesh.PRIMITIVE_TRIANGLES)
	var jaw_bm = BoxMesh.new(); jaw_bm.size = Vector3(0.26, 0.08, 0.17)
	st_jaw.append_from(jaw_bm, 0, Transform3D(Basis(), Vector3(0, -0.045, 0.085)))
	for fx in [-0.09, -0.03, 0.03, 0.09]:
		_append_cyl(st_jaw, 0.004, 0.025, 0.09, 4, Transform3D(Basis.from_euler(Vector3(PI, 0, 0)), Vector3(fx, 0.0, 0.14)))
	var jaw_mi = MeshInstance3D.new(); jaw_mi.name = "JawMesh"; jaw_mi.mesh = st_jaw.commit()
	jaw_mi.material_override = jaw_m; jaw_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	jaw_node.add_child(jaw_mi)

	# ── Pivotes de capa vacíos (compatibilidad) ──
	var cape_p1 = Node3D.new(); cape_p1.name = "CapeSeg1"; cape_p1.position = Vector3(0, 0.25, -0.11); body.add_child(cape_p1)
	var cape_p2 = Node3D.new(); cape_p2.name = "CapeSeg2"; cape_p2.position = Vector3(0, -0.09, 0); cape_p1.add_child(cape_p2)
	var cape_p3 = Node3D.new(); cape_p3.name = "CapeSeg3"; cape_p3.position = Vector3(0, -0.09, 0); cape_p2.add_child(cape_p3)

	add_shadow_blob(root, 0.60)
	return {
		"root": root, "body": body, "arm_l": arm_l, "arm_r": arm_r,
		"cape": cape_p1, "cape_s2": cape_p2, "cape_s3": cape_p3,
		"leg_l": leg_l, "leg_r": leg_r, "tail": tail_pivot, "eyes": eye_mi,
		"jaw": jaw_node, "eye_sleep": sleep_m,
		"ear_l": p_ear_l, "ear_r": p_ear_r, "ears": [p_ear_l, p_ear_r],
	}

# ==============================================================================
# NEGRO: Gato negro atlético (pelaje carbón, ojos verde eléctrico con pupila,
# cejas marcadas, bufanda verde larga y fluida, garras blancas, cola con punta
# verde brillante)
# ==============================================================================
static func _negro_claws() -> ArrayMesh:
	if _negro_claws_mesh == null:
		var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for ci in range(3):
			var cx = (ci - 1) * 0.052
			_append_cyl(st, 0.004, 0.022, 0.11, 4, Transform3D(Basis.from_euler(Vector3(PI * 0.5, 0, 0)), Vector3(cx, -0.50, 0.14)))
		_negro_claws_mesh = st.commit()
	return _negro_claws_mesh

static func _build_negro_rig() -> Dictionary:
	var fur_m   = _mat_pix("negro_fur", "pix_negro_fur", Color(0.028, 0.10, 0.045), 0.30, Vector2.ONE, 0.82)
	var torso_m = _mat_pix("negro_torso", "pix_negro_fur", Color(0.028, 0.10, 0.045), 0.30, Vector2(1.0, 1.5), 0.82)
	var arm_m   = _mat_pix("negro_arm", "pix_negro_fur", Color(0.028, 0.10, 0.045), 0.30, Vector2(1.0, 3.25), 0.82)
	var leg_m   = _mat_pix("negro_leg", "pix_negro_fur", Color(0.028, 0.10, 0.045), 0.30, Vector2(1.0, 3.0), 0.82)
	var fur_lt  = _mat_pix("negro_fur_lt", "pix_negro_fur_light", Color(0.035, 0.10, 0.05), 0.28, Vector2.ONE, 0.85)
	var _chest_m = _mat_pix("negro_chest", "pix_negro_chest", Color(0.03, 0.09, 0.045), 0.26, Vector2.ONE, 0.85)
	var scarf_m = _mat_pix("negro_scarf", "pix_negro_scarf", Color(0.05, 0.22, 0.06), 0.34, Vector2.ONE, 0.86)
	var scarfd_m = _mat_pix("negro_scarf_dark", "pix_negro_scarf_dark", Color(0.02, 0.12, 0.035), 0.30, Vector2.ONE, 0.86)
	var earin_m = _mat_pix("negro_earin", "pix_negro_ear", Color(0.34, 0.10, 0.15), 0.28, Vector2.ONE, 0.90)
	var eye_m   = PS2Materials.make_unshaded(Color(0.16, 1.0, 0.30))
	var pupil_m = PS2Materials.make_unshaded(Color(0.02, 0.05, 0.025))
	var shine_m = PS2Materials.make_unshaded(Color(0.85, 1.0, 0.88))
	var tip_m   = PS2Materials.make_unshaded(Color(0.14, 0.92, 0.26))
	var claw_m  = PS2Materials.make_unshaded(Color(0.90, 0.92, 0.84))
	var whisk_m = PS2Materials.make_unshaded(Color(0.40, 0.47, 0.42))
	var nose_m  = PS2Materials.make_unshaded(Color(0.16, 0.10, 0.14))

	var root = Node3D.new(); root.name = "CatRig"
	var body = Node3D.new(); body.name = "BodyPivot"; body.position = Vector3(0, 0.68, 0); root.add_child(body)

	# ── Pelaje: cabeza, orejas altas y torso ──
	_vbox(body, Vector3(0.37, 0.55, 0.23), Vector3(0, 0.205, 0), torso_m, Vector3.ZERO, "Torso")
	_vmerge(body, [
		_item(Vector3(0.40, 0.40, 0.40), Vector3(0, 0.72, 0)),
	], fur_m, "Fur")
	var n_ear_l = Node3D.new(); n_ear_l.name = "EarL"; n_ear_l.position = Vector3(-0.14, 0.83, -0.02); body.add_child(n_ear_l)
	var n_ear_r = Node3D.new(); n_ear_r.name = "EarR"; n_ear_r.position = Vector3( 0.14, 0.83, -0.02); body.add_child(n_ear_r)
	for side_i in [0, 1]:
		var n_ear: Node3D = n_ear_l if side_i == 0 else n_ear_r
		var nsx: float = -1.0 if side_i == 0 else 1.0
		_vmerge(n_ear, [
			_item(Vector3(0.18, 0.14, 0.11), Vector3(0, 0.055, 0)),
			_item(Vector3(0.11, 0.13, 0.09), Vector3(nsx * 0.015, 0.155, 0)),
			_item(Vector3(0.055, 0.07, 0.07), Vector3(nsx * 0.025, 0.24, 0)),
		], fur_m, "Ear")
		_vmerge(n_ear, [_item(Vector3(0.092, 0.066, 0.036), Vector3(0, 0.055, 0.066))], earin_m, "EarInner")

	# ── Pecho gris violáceo, hocico y cejas feroces ──
	_vmerge(body, [
		_item(Vector3(0.20, 0.30, 0.035), Vector3(0, 0.24, 0.108)),
		_item(Vector3(0.15, 0.085, 0.03), Vector3(0, 0.635, 0.205)),
		_item(Vector3(0.118, 0.026, 0.024), Vector3(-0.10, 0.802, 0.207), Vector3(0, 0, -8)),
		_item(Vector3(0.118, 0.026, 0.024), Vector3( 0.10, 0.802, 0.207), Vector3(0, 0, 8)),
	], fur_lt, "ChestMuzzle")

	# ── Bufanda verde al cuello ──
	_vbox(body, Vector3(0.43, 0.085, 0.29), Vector3(0, 0.455, 0), scarf_m, Vector3.ZERO, "ScarfCollar")

	# ── Ojos verde eléctrico con pupila rasgada y brillo ──
	var eye_mi = _vmerge(body, [
		_item(Vector3(0.095, 0.075, 0.02), Vector3(-0.10, 0.748, 0.202)),
		_item(Vector3(0.095, 0.075, 0.02), Vector3( 0.10, 0.748, 0.202)),
	], eye_m, "Eyes")
	_vmerge(body, [
		_item(Vector3(0.028, 0.078, 0.014), Vector3(-0.10, 0.748, 0.213)),
		_item(Vector3(0.028, 0.078, 0.014), Vector3( 0.10, 0.748, 0.213)),
	], pupil_m, "Pupils")
	_vmerge(body, [
		_item(Vector3(0.022, 0.024, 0.012), Vector3(-0.126, 0.766, 0.219)),
		_item(Vector3(0.022, 0.024, 0.012), Vector3( 0.074, 0.766, 0.219)),
	], shine_m, "Shine")

	# ── Bigotes y nariz ──
	var whisk_items: Array = []
	for side in [-1.0, 1.0]:
		var rows = [[0.655, 7.0], [0.62, 0.0], [0.585, -6.0]]
		for r in rows:
			whisk_items.append(_item(Vector3(0.09, 0.014, 0.016), Vector3(side * 0.195, r[0], 0.205), Vector3(0, 0, side * r[1])))
	_vmerge(body, whisk_items, whisk_m, "Whiskers")
	_vbox(body, Vector3(0.045, 0.028, 0.02), Vector3(0, 0.663, 0.228), nose_m, Vector3.ZERO, "Nose")

	# ── Brazos atléticos con garras blancas ──
	var arm_l = Node3D.new(); arm_l.name = "ArmL"; arm_l.position = Vector3(-0.255, 0.44, 0.0); body.add_child(arm_l)
	var arm_r = Node3D.new(); arm_r.name = "ArmR"; arm_r.position = Vector3( 0.255, 0.44, 0.0); body.add_child(arm_r)
	for arm in [arm_l, arm_r]:
		_vbox(arm, Vector3(0.17, 0.40, 0.17), Vector3(0, -0.20, 0), arm_m, Vector3.ZERO, "Arm")
		_vbox(arm, Vector3(0.178, 0.16, 0.18), Vector3(0, -0.46, 0), fur_lt, Vector3.ZERO, "Hand")
		var claws = MeshInstance3D.new(); claws.name = "Claws"; claws.mesh = _negro_claws()
		claws.material_override = claw_m; claws.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arm.add_child(claws)

	# ── Piernas con patas gris violáceo ──
	var leg_l = Node3D.new(); leg_l.name = "LegL"; leg_l.position = Vector3(-0.10, 0.62, 0.0); root.add_child(leg_l)
	var leg_r = Node3D.new(); leg_r.name = "LegR"; leg_r.position = Vector3( 0.10, 0.62, 0.0); root.add_child(leg_r)
	for leg in [leg_l, leg_r]:
		_vbox(leg, Vector3(0.17, 0.56, 0.20), Vector3(0, -0.26, 0), leg_m, Vector3.ZERO, "Leg")
		_vbox(leg, Vector3(0.18, 0.12, 0.25), Vector3(0, -0.56, 0.025), fur_lt, Vector3.ZERO, "Foot")

	# ── Cola con punta verde brillante ──
	var tail_pivot = Node3D.new(); tail_pivot.name = "TailPivot"; tail_pivot.position = Vector3(0, -0.03, -0.125); body.add_child(tail_pivot)
	var tp = [Vector3(0.0, 0.0, 0.02), Vector3(0.02, -0.08, -0.13), Vector3(0.06, -0.10, -0.28), Vector3(0.12, 0.0, -0.40), Vector3(0.16, 0.16, -0.44), Vector3(0.17, 0.32, -0.40)]
	var tw = [0.09, 0.086, 0.082, 0.08, 0.076]
	var tail_items: Array = []
	for i in range(5):
		tail_items.append(_seg_item(tp[i], tp[i + 1], tw[i]))
	_vmerge(tail_pivot, tail_items, fur_m, "Tail")
	_vbox(tail_pivot, Vector3(0.095, 0.095, 0.095), tp[5] + Vector3(0, 0.04, 0.015), tip_m, Vector3(25, 15, 0), "TailTip")

	# ── Bufanda larga y fluida (3 segmentos para la física de capa) ──
	var cape_p1 = Node3D.new(); cape_p1.name = "CapeSeg1"; cape_p1.position = Vector3(0, 0.43, -0.13); body.add_child(cape_p1)
	_vmerge(cape_p1, [
		_item(Vector3(0.24, 0.26, 0.055), Vector3(0, -0.12, -0.02), Vector3(8, 0, 0)),
	], scarf_m, "Scarf1")
	_vbox(cape_p1, Vector3(0.15, 0.20, 0.05), Vector3(-0.06, -0.11, -0.055), scarfd_m, Vector3(12, 0, 5), "ScarfUnder1")
	var cape_p2 = Node3D.new(); cape_p2.name = "CapeSeg2"; cape_p2.position = Vector3(0, -0.24, 0.0); cape_p1.add_child(cape_p2)
	_vbox(cape_p2, Vector3(0.21, 0.26, 0.05), Vector3(0, -0.12, -0.005), scarf_m, Vector3(4, 0, 3), "Scarf2")
	_vbox(cape_p2, Vector3(0.12, 0.16, 0.045), Vector3(0.05, -0.10, -0.04), scarfd_m, Vector3(6, 0, -6), "ScarfUnder2")
	var cape_p3 = Node3D.new(); cape_p3.name = "CapeSeg3"; cape_p3.position = Vector3(0, -0.24, 0.0); cape_p2.add_child(cape_p3)
	_vbox(cape_p3, Vector3(0.14, 0.24, 0.045), Vector3(-0.035, -0.11, 0.0), scarf_m, Vector3(4, 0, 8), "ScarfTailA")
	_vbox(cape_p3, Vector3(0.10, 0.17, 0.045), Vector3(0.055, -0.075, -0.01), scarfd_m, Vector3(2, 0, -7), "ScarfTailB")

	add_shadow_blob(root, 0.72)
	return {
		"root": root, "body": body, "arm_l": arm_l, "arm_r": arm_r,
		"cape": cape_p1, "cape_s2": cape_p2, "cape_s3": cape_p3,
		"leg_l": leg_l, "leg_r": leg_r, "tail": tail_pivot, "eyes": eye_mi,
		"ear_l": n_ear_l, "ear_r": n_ear_r, "ears": [n_ear_l, n_ear_r],
	}

# Construye el rig VISUAL de una raza y le aplica la apariencia + nodos de la clase.
# - race_id: cat / pelu / negro / diamond / mago / catknight
# - class_id: cat / catknight / pelu / negro / mago (o diamond heredado)
# - appearance: {eyes, fur, ears, outfit}; vacío = usar CatCreator.get_appearance()
static func build_cat_rig(race_id: String = "cat", class_id: String = "", appearance: Dictionary = {}) -> Dictionary:
	var rig: Dictionary
	match race_id:
		"diamond": rig = _build_diamond_rig()
		"catknight": rig = load("res://scripts/catknight.gd").build_rig()
		"mago": rig = load("res://scripts/mage_cat.gd").build_rig()
		"pelu": rig = _build_pelu_rig()
		"negro": rig = _build_negro_rig()
		_: rig = _build_cat_rig()
	if class_id == "":
		class_id = race_id
	CatCreator.ensure_class_nodes(rig, class_id)
	CatCreator.apply_to_rig(rig, race_id, appearance)
	return rig


# ==============================================================================
# ARMAS 3D JUGABLES (Guitarra, Ballesta, Báculo, Escopeta-Campana)
# ==============================================================================
static func build_weapon_rig(weapon_id: String) -> Dictionary:
	match weapon_id:
		"crossbow": return _build_crossbow_rig()
		"staff": return _build_staff_rig()
		"bell_shotgun": return _build_bell_shotgun_rig()
		_: return build_guitar_rig()

static func _build_crossbow_rig() -> Dictionary:
	var root = Node3D.new()
	root.name = "CrossbowRig"
	var wood = PS2Materials.get_mat("bark")
	var iron = PS2Materials.get_mat("iron")
	var gold = PS2Materials.get_mat("limbo_gold")
	var bone = PS2Materials.make_unshaded(Color(0.96, 0.92, 0.78))
	var vg = Node3D.new(); vg.name = "WeaponVisual"; root.add_child(vg)
	add_box(vg, Vector3(0.15, 0.14, 1.05), Vector3(0, 0, -0.45), wood, Vector3.ZERO, "", 0.04, 151)
	add_box(vg, Vector3(1.10, 0.10, 0.16), Vector3(0, 0.04, -0.78), iron, Vector3.ZERO, "", 0.05, 152)
	add_box(vg, Vector3(0.14, 0.10, 0.24), Vector3(0, 0.08, -0.96), gold, Vector3.ZERO, "", 0.04, 153)
	add_box(vg, Vector3(0.06, 0.06, 0.72), Vector3(0, 0.10, -0.66), bone, Vector3.ZERO, "", 0.0, 1)
	var muzzle = Marker3D.new(); muzzle.name = "Muzzle"; muzzle.position = Vector3(0, 0.04, -1.25); root.add_child(muzzle)
	return {"root": root, "visual": vg, "muzzle": muzzle}

static func _build_staff_rig() -> Dictionary:
	var root = Node3D.new()
	root.name = "StaffRig"
	var wood = PS2Materials.get_mat("bark")
	var gold = PS2Materials.get_mat("limbo_gold")
	var gem = PS2Materials.make_unshaded(Color(0.86, 0.34, 1.0))
	var vg = Node3D.new(); vg.name = "WeaponVisual"; root.add_child(vg)
	add_cyl(vg, 0.06, 0.08, 1.48, Vector3(0, 0.0, -0.62), wood, 5, Vector3(90, 0, 0))
	add_box(vg, Vector3(0.32, 0.22, 0.14), Vector3(0, 0.0, -1.22), gold, Vector3.ZERO, "", 0.05, 161)
	add_cyl(vg, 0.02, 0.16, 0.38, Vector3(0, 0.0, -1.44), gem, 5, Vector3(90, 0, 0))
	add_cyl(vg, 0.16, 0.02, 0.24, Vector3(0, 0.0, -1.22), gem, 5, Vector3(90, 0, 0))
	var muzzle = Marker3D.new(); muzzle.name = "Muzzle"; muzzle.position = Vector3(0, 0.02, -1.55); root.add_child(muzzle)
	return {"root": root, "visual": vg, "muzzle": muzzle}

static func _build_bell_shotgun_rig() -> Dictionary:
	var root = Node3D.new()
	root.name = "BellShotgunRig"
	var wood = PS2Materials.get_mat("bark")
	var gold = PS2Materials.get_mat("limbo_gold")
	var iron = PS2Materials.get_mat("iron")
	var core = PS2Materials.make_unshaded(Color(1.0, 0.28, 0.22))
	var vg = Node3D.new(); vg.name = "WeaponVisual"; root.add_child(vg)
	add_box(vg, Vector3(0.18, 0.20, 0.62), Vector3(0, -0.02, -0.22), wood, Vector3.ZERO, "", 0.05, 171)
	add_cyl(vg, 0.28, 0.12, 0.68, Vector3(0, 0.03, -0.78), gold, 7, Vector3(-90, 0, 0))
	add_cyl(vg, 0.18, 0.18, 0.10, Vector3(0, 0.03, -1.10), iron, 7, Vector3(-90, 0, 0))
	add_box(vg, Vector3(0.12, 0.12, 0.12), Vector3(0, 0.03, -1.08), core, Vector3.ZERO, "", 0.0, 1)
	var muzzle = Marker3D.new(); muzzle.name = "Muzzle"; muzzle.position = Vector3(0, 0.03, -1.30); root.add_child(muzzle)
	return {"root": root, "visual": vg, "muzzle": muzzle}

# ==============================================================================
# GUITARRA GÓTICA ELÉCTRICA (V-BLADE CON IMPERFECCIONES METÁLICAS)
# ==============================================================================
static func build_guitar_rig() -> Dictionary:
	var root = Node3D.new()
	root.name = "GuitarRig"
	var obsidian = PS2Materials.get_mat("iron")
	var blood_trim = PS2Materials.get_mat("scarf_cloth")
	var neon_cyan = PS2Materials.make_unshaded(Color(0.1, 0.96, 1.0))

	var mesh_group = Node3D.new()
	mesh_group.name = "GuitarVisual"
	root.add_child(mesh_group)

	add_box(mesh_group, Vector3(0.46, 0.12, 0.42), Vector3(0, 0, -0.18), obsidian, Vector3.ZERO, "", 0.06, 51)
	add_box(mesh_group, Vector3(0.16, 0.10, 0.48), Vector3(-0.24, 0, 0.08), blood_trim, Vector3(0, -24, 0), "", 0.06, 52)
	add_box(mesh_group, Vector3(0.16, 0.10, 0.48), Vector3(0.24, 0, 0.08), blood_trim, Vector3(0, 24, 0), "", 0.06, 53)
	add_box(mesh_group, Vector3(0.13, 0.09, 0.88), Vector3(0, 0.01, -0.78), obsidian, Vector3.ZERO, "", 0.04, 54)
	add_box(mesh_group, Vector3(0.05, 0.03, 0.82), Vector3(0, 0.06, -0.76), neon_cyan, Vector3.ZERO, "", 0.0, 1)
	add_box(mesh_group, Vector3(0.22, 0.08, 0.22), Vector3(0, 0.01, -1.28), blood_trim, Vector3(0, 45, 0), "", 0.06, 55)

	var muzzle = Marker3D.new()
	muzzle.name = "Muzzle"
	muzzle.position = Vector3(0, 0.02, -1.42)
	root.add_child(muzzle)

	return {"root": root, "visual": mesh_group, "muzzle": muzzle}

# ==============================================================================
# PERROS CORRUPTOS LOW-POLY PS2 (Batched: solo ~7 draw calls por perro!)
# ==============================================================================
static var _dog_body_cache: Dictionary = {}
static var _dog_snout_cache: Dictionary = {}
static var _dog_eye_cache: Dictionary = {}
static var _dog_snout_mat_cache: Dictionary = {}
static var _bow_wood_mesh: ArrayMesh = null
static var _bow_str_mesh: ArrayMesh = null
static var _sword_gold_mesh: ArrayMesh = null
static var _sword_blade_mesh: ArrayMesh = null
static var _hat_mesh: ArrayMesh = null
static var _bomb_sack_mesh: SphereMesh = null

static func warm_up_enemies() -> void:
	for s_id in ["dog_golden", "dog_dalmatian", "dog_boxer", "dog_husky"]:
		var rig = build_dog_rig(s_id)
		rig["root"].free()
	var bow = build_bow_mesh(); bow.free()
	var sw = build_sword_mesh(); sw.free()
	var stf = build_mage_staff_mesh(); stf.free()
	var hat = build_mage_hat_mesh(); hat.free()
	var arm = build_charger_armor_mesh(); arm.free()
	var bmb = build_bomber_sack_mesh(); bmb.free()

static func build_mage_staff_mesh() -> Node3D:
	var root = Node3D.new()
	add_cyl(root, 0.05, 0.07, 1.35, Vector3(0, 0.35, -0.15), PS2Materials.get_mat("bark"), 5)
	add_octa(root, 0.22, 0.44, Vector3(0, 1.12, -0.15), PS2Materials.make_unshaded(Color(0.84, 0.28, 1.0)))
	return root

static func build_mage_hat_mesh() -> Node3D:
	if _hat_mesh == null:
		var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_cyl(st, 0.46, 0.48, 0.08, 6, Transform3D(Basis(), Vector3(0, 0, 0)))
		_append_cyl(st, 0.03, 0.30, 0.65, 5, Transform3D(Basis.from_euler(Vector3(-0.18, 0, 0.1)), Vector3(0, 0.32, 0.04)))
		_hat_mesh = st.commit()
	var root = Node3D.new()
	var mi = MeshInstance3D.new(); mi.mesh = _hat_mesh
	mi.material_override = PS2Materials.make_flat_mat(Color(0.24, 0.10, 0.34), 0.85, 0.0, Color(0.18, 0.05, 0.25), 0.22)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return root

static func build_charger_armor_mesh() -> Node3D:
	var root = Node3D.new()
	var iron = PS2Materials.get_mat("iron")
	var gold = PS2Materials.get_mat("limbo_gold")
	add_box(root, Vector3(0.76, 0.34, 0.86), Vector3(0, 0.22, 0.04), iron, Vector3.ZERO, "", 0.06, 181)
	add_cyl(root, 0.02, 0.14, 0.56, Vector3(-0.26, 0.48, -0.68), gold, 4, Vector3(-76, 0, 12))
	add_cyl(root, 0.02, 0.14, 0.56, Vector3(0.26, 0.48, -0.68), gold, 4, Vector3(-76, 0, -12))
	return root

static func build_bomber_sack_mesh() -> Node3D:
	if _bomb_sack_mesh == null:
		_bomb_sack_mesh = SphereMesh.new()
		_bomb_sack_mesh.radius = 0.40; _bomb_sack_mesh.height = 0.72
		_bomb_sack_mesh.radial_segments = 7; _bomb_sack_mesh.rings = 4
	var root = Node3D.new()
	var mi = MeshInstance3D.new(); mi.mesh = _bomb_sack_mesh
	mi.material_override = PS2Materials.make_unshaded_unique(Color(0.55, 0.96, 0.18))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.name = "SackMesh"
	root.add_child(mi)
	return root

static func build_dog_rig(skin_id: String) -> Dictionary:
	# Intentar cargar malla bakeada del cuerpo si existe
	var baked_body_path = "res://assets/baked/meshes/dog_body_%s.res" % skin_id
	if ResourceLoader.exists(baked_body_path) and not _dog_body_cache.has(skin_id):
		_dog_body_cache[skin_id] = load(baked_body_path) as ArrayMesh

	var root = Node3D.new()
	root.name = "DogRig"

	var body_mat = PS2Materials.get_mat("fur_golden")
	var snout_col = Color(0.32, 0.20, 0.10)
	var eye_col = Color(1.0, 0.22, 0.22)
	var ear_floppy = true
	var seed_b = 100

	match skin_id:
		"dog_dalmatian":
			body_mat = PS2Materials.get_mat("fur_dalmatian")
			snout_col = Color(0.22, 0.20, 0.22)
			eye_col = Color(1.0, 0.16, 0.26)
			seed_b = 200
		"dog_boxer":
			body_mat = PS2Materials.get_mat("fur_boxer")
			snout_col = Color(0.18, 0.13, 0.12)
			eye_col = Color(1.0, 0.56, 0.14)
			seed_b = 300
		"dog_husky":
			body_mat = PS2Materials.get_mat("fur_husky")
			snout_col = Color(0.76, 0.78, 0.84)
			eye_col = Color(0.35, 0.94, 1.0)
			ear_floppy = false
			seed_b = 400

	if not _dog_snout_mat_cache.has(skin_id):
		_dog_snout_mat_cache[skin_id] = PS2Materials.make_flat_mat(snout_col, 0.9, 0.0, snout_col * 0.25, 0.12)
	var snout_mat = _dog_snout_mat_cache[skin_id]
	var eye_mat = PS2Materials.make_unshaded(eye_col)

	var body_pivot = Node3D.new()
	body_pivot.name = "BodyPivot"
	body_pivot.position = Vector3(0, 0.58, 0)
	root.add_child(body_pivot)

	# Cargar mallas bakeadas si existen
	var _snout_baked = "res://assets/baked/meshes/dog_snout_%s.res" % skin_id
	var _eye_baked   = "res://assets/baked/meshes/dog_eye.res"
	if ResourceLoader.exists(_snout_baked) and not _dog_snout_cache.has(skin_id):
		_dog_snout_cache[skin_id] = load(_snout_baked)
	if ResourceLoader.exists(_eye_baked) and not _dog_eye_cache.has("default"):
		_dog_eye_cache["default"] = load(_eye_baked)

	# Cachear geometría fusionada del cuerpo/cabeza del perro por raza (1 draw call!)
	if not _dog_body_cache.has(skin_id):
		var st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_rough_box(st, Vector3(0.64, 0.52, 0.96), Transform3D(Basis(), Vector3(0, 0.04, 0)), 0.065, seed_b + 1)
		_append_rough_box(st, Vector3(0.52, 0.44, 0.46), Transform3D(Basis(), Vector3(0, 0.34, -0.52)), 0.075, seed_b + 2)
		_dog_body_cache[skin_id] = st.commit()
	var torso = MeshInstance3D.new()
	torso.mesh = _dog_body_cache[skin_id]
	torso.material_override = body_mat
	torso.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body_pivot.add_child(torso)

	# Hocico + orejas + cola fusionados (1 draw call!)
	if not _dog_snout_cache.has(skin_id):
		var st2 = SurfaceTool.new()
		st2.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_rough_box(st2, Vector3(0.28, 0.22, 0.34), Transform3D(Basis(), Vector3(0, 0.27, -0.82)), 0.06, seed_b + 3)
		if ear_floppy:
			_append_rough_box(st2, Vector3(0.13, 0.30, 0.16), Transform3D(Basis.from_euler(Vector3(0, 0, 0.24)), Vector3(-0.30, 0.36, -0.50)), 0.08, seed_b + 4)
			_append_rough_box(st2, Vector3(0.13, 0.28, 0.16), Transform3D(Basis.from_euler(Vector3(0, 0, -0.22)), Vector3(0.30, 0.35, -0.50)), 0.08, seed_b + 5)
		else:
			_append_cyl(st2, 0.02, 0.12, 0.30, 4, Transform3D(Basis.from_euler(Vector3(0, 0, 0.16)), Vector3(-0.19, 0.65, -0.48)))
			_append_cyl(st2, 0.02, 0.12, 0.28, 4, Transform3D(Basis.from_euler(Vector3(0, 0, -0.18)), Vector3(0.19, 0.64, -0.48)))
		_append_rough_box(st2, Vector3(0.12, 0.12, 0.44), Transform3D(Basis.from_euler(Vector3(0.68, 0, 0)), Vector3(0, 0.22, 0.56)), 0.08, seed_b + 6)
		_dog_snout_cache[skin_id] = st2.commit()
	var snout_mi = MeshInstance3D.new()
	snout_mi.mesh = _dog_snout_cache[skin_id]
	snout_mi.material_override = snout_mat
	snout_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body_pivot.add_child(snout_mi)

	# Ojos brillantes fusionados (1 draw call!)
	if not _dog_eye_cache.has("default"):
		var se = SurfaceTool.new()
		se.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_rough_box(se, Vector3(0.11, 0.09, 0.04), Transform3D(Basis(), Vector3(-0.14, 0.41, -0.76)), 0.0, 1)
		_append_rough_box(se, Vector3(0.11, 0.09, 0.04), Transform3D(Basis(), Vector3(0.14, 0.41, -0.76)), 0.0, 1)
		_dog_eye_cache["default"] = se.commit()
	var eye_mi = MeshInstance3D.new()
	eye_mi.mesh = _dog_eye_cache["default"]
	eye_mi.material_override = eye_mat
	eye_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body_pivot.add_child(eye_mi)

	# Pares de patas animados (2 draw calls en vez de 4!)
	var leg_mesh = get_rough_box(Vector3(0.18, 0.42, 0.19), 0.07, 61)
	var leg_fl = MeshInstance3D.new(); leg_fl.mesh = leg_mesh; leg_fl.material_override = body_mat; leg_fl.position = Vector3(-0.21, 0.21, -0.30); leg_fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(leg_fl)
	var leg_fr = MeshInstance3D.new(); leg_fr.mesh = leg_mesh; leg_fr.material_override = body_mat; leg_fr.position = Vector3(0.21, 0.21, -0.30); leg_fr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(leg_fr)
	var leg_bl = MeshInstance3D.new(); leg_bl.mesh = leg_mesh; leg_bl.material_override = body_mat; leg_bl.position = Vector3(-0.21, 0.21, 0.32); leg_bl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(leg_bl)
	var leg_br = MeshInstance3D.new(); leg_br.mesh = leg_mesh; leg_br.material_override = body_mat; leg_br.position = Vector3(0.21, 0.21, 0.32); leg_br.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(leg_br)

	var weapon_mount = Node3D.new()
	weapon_mount.name = "WeaponMount"
	weapon_mount.position = Vector3(0.46, 0.72, -0.20)
	root.add_child(weapon_mount)

	add_shadow_blob(root, 0.80)

	return {
		"root": root,
		"body": body_pivot,
		"torso": torso,
		"leg_fl": leg_fl,
		"leg_fr": leg_fr,
		"leg_bl": leg_bl,
		"leg_br": leg_br,
		"tail": snout_mi, # micro-bob suave con el cuerpo
		"weapon_mount": weapon_mount,
		"body_mat": body_mat,
		"base_body_col": Color.WHITE
	}

static func build_bow_mesh() -> Node3D:
	if _bow_wood_mesh == null:
		var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_rough_box(st, Vector3(0.11, 0.12, 0.65), Transform3D(Basis(), Vector3(0, 0, -0.18)), 0.06, 71)
		_append_rough_box(st, Vector3(0.84, 0.10, 0.13), Transform3D(Basis(), Vector3(0, 0.02, -0.44)), 0.07, 72)
		_bow_wood_mesh = st.commit()
	if _bow_str_mesh == null:
		var sts = SurfaceTool.new(); sts.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_rough_box(sts, Vector3(0.76, 0.03, 0.03), Transform3D(Basis(), Vector3(0, 0.02, -0.26)), 0.0, 1)
		_bow_str_mesh = sts.commit()
	var root = Node3D.new()
	var mw = MeshInstance3D.new(); mw.mesh = _bow_wood_mesh; mw.material_override = PS2Materials.get_mat("bark"); mw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mw)
	var ms = MeshInstance3D.new(); ms.mesh = _bow_str_mesh; ms.material_override = PS2Materials.make_unshaded(Color(1.0, 0.80, 0.28)); ms.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ms)
	return root

static func build_sword_mesh() -> Node3D:
	if _sword_gold_mesh == null:
		var stg = SurfaceTool.new(); stg.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_rough_box(stg, Vector3(0.44, 0.10, 0.11), Transform3D(Basis(), Vector3(0, 0, -0.06)), 0.05, 81)
		_sword_gold_mesh = stg.commit()
	if _sword_blade_mesh == null:
		var stb = SurfaceTool.new(); stb.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_rough_box(stb, Vector3(0.19, 0.07, 1.36), Transform3D(Basis(), Vector3(0, 0, -0.78)), 0.06, 82)
		_sword_blade_mesh = stb.commit()
	var root = Node3D.new()
	var mg = MeshInstance3D.new(); mg.mesh = _sword_gold_mesh; mg.material_override = PS2Materials.get_mat("limbo_gold"); mg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mg)
	var mb = MeshInstance3D.new(); mb.mesh = _sword_blade_mesh; mb.material_override = PS2Materials.get_mat("boss_armor_tex"); mb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mb)
	return root

# ==============================================================================
# JEFE MONUMENTAL: "The Ar-CANgel" (ARMADURA AGRIETADA, PLUMAS SUCIAS, LOW-POLY)
# ==============================================================================
static func build_boss_angel_rig() -> Dictionary:
	var root = Node3D.new()
	root.name = "BossAngelRig"

	var armor_mat = PS2Materials.get_mat("boss_armor_tex").duplicate()
	var dark_iron = PS2Materials.get_mat("iron")
	var gold_mat = PS2Materials.get_mat("limbo_gold")
	var robe_mat = PS2Materials.get_mat("scarf_cloth")
	var wing_mat = PS2Materials.get_mat("boss_wing_tex").duplicate()
	var eye_mat = PS2Materials.make_unshaded_unique(Color(0.15, 0.96, 1.0))
	var eye_core_mat = PS2Materials.make_unshaded(Color.WHITE)

	var body = Node3D.new()
	body.name = "BodyPivot"
	body.position = Vector3(0, 1.85, 0)
	root.add_child(body)

	add_cyl(body, 0.68, 0.34, 1.55, Vector3(0, -1.05, 0), robe_mat, 6)
	add_box(body, Vector3(1.44, 1.30, 0.94), Vector3(0, 0.10, 0), armor_mat, Vector3.ZERO, "", 0.06, 91)
	add_box(body, Vector3(0.24, 0.96, 0.14), Vector3(0, 0.12, 0.49), gold_mat, Vector3.ZERO, "", 0.04, 92)
	add_box(body, Vector3(0.76, 0.22, 0.14), Vector3(0, 0.24, 0.49), gold_mat, Vector3.ZERO, "", 0.04, 93)

	add_box(body, Vector3(0.72, 0.56, 0.80), Vector3(-0.98, 0.54, 0), dark_iron, Vector3(0, 0, 18), "", 0.09, 94)
	add_box(body, Vector3(0.72, 0.56, 0.80), Vector3(0.98, 0.54, 0), dark_iron, Vector3(0, 0, -18), "", 0.09, 95)
	add_cyl(body, 0.02, 0.15, 0.66, Vector3(-1.12, 0.95, 0), gold_mat, 4, Vector3(0, 0, 22))
	add_cyl(body, 0.02, 0.15, 0.66, Vector3(1.12, 0.95, 0), gold_mat, 4, Vector3(0, 0, -22))

	var head = Node3D.new()
	head.name = "HeadPivot"
	head.position = Vector3(0, 1.18, 0.12)
	body.add_child(head)

	add_box(head, Vector3(1.08, 0.90, 0.98), Vector3.ZERO, armor_mat, Vector3.ZERO, "", 0.06, 96)
	add_box(head, Vector3(0.56, 0.44, 0.64), Vector3(0, -0.14, 0.62), dark_iron, Vector3.ZERO, "", 0.07, 97)
	add_box(head, Vector3(0.24, 0.14, 0.12), Vector3(0, 0.02, 0.95), gold_mat, Vector3.ZERO, "", 0.04, 98)
	add_cyl(head, 0.02, 0.22, 0.74, Vector3(-0.36, 0.72, -0.08), dark_iron, 4, Vector3(-8, 0, 15))
	add_cyl(head, 0.02, 0.22, 0.70, Vector3(0.36, 0.71, -0.08), dark_iron, 4, Vector3(-8, 0, -13))
	add_cyl(head, 0.48, 0.42, 0.18, Vector3(0, 0.50, 0.0), gold_mat, 6)

	add_box(head, Vector3(0.22, 0.16, 0.08), Vector3(-0.26, 0.12, 0.50), eye_mat, Vector3.ZERO, "EyeL", 0.0, 1)
	add_box(head, Vector3(0.22, 0.16, 0.08), Vector3(0.26, 0.12, 0.50), eye_mat, Vector3.ZERO, "EyeR", 0.0, 1)
	add_box(head, Vector3(0.10, 0.08, 0.05), Vector3(-0.26, 0.12, 0.53), eye_core_mat, Vector3.ZERO, "", 0.0, 1)
	add_box(head, Vector3(0.10, 0.08, 0.05), Vector3(0.26, 0.12, 0.53), eye_core_mat, Vector3.ZERO, "", 0.0, 1)

	var fury_group = Node3D.new()
	fury_group.name = "FuryTrails"
	fury_group.visible = false
	head.add_child(fury_group)
	var fury_mat = PS2Materials.make_unshaded(Color(1.0, 0.16, 0.28, 0.85), true)
	add_cyl(fury_group, 0.01, 0.14, 1.1, Vector3(-0.55, 0.30, 0.45), fury_mat, 4, Vector3(0, 0, 58))
	add_cyl(fury_group, 0.01, 0.14, 1.1, Vector3(0.55, 0.30, 0.45), fury_mat, 4, Vector3(0, 0, -58))

	# Alas texturizadas irregulares (fusionadas en 1 mesh por ala!)
	var wing_l = Node3D.new()
	wing_l.name = "WingL"
	wing_l.position = Vector3(-0.72, 0.55, -0.35)
	body.add_child(wing_l)
	var swl = SurfaceTool.new(); swl.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_rough_box(swl, Vector3(2.8, 0.44, 0.18), Transform3D(Basis.from_euler(Vector3(0, 0.21, 0.28)), Vector3(-1.35, 0.35, 0)), 0.08, 101)
	_append_rough_box(swl, Vector3(2.6, 0.94, 0.13), Transform3D(Basis.from_euler(Vector3(0, 0.21, 0.14)), Vector3(-1.40, -0.18, -0.05)), 0.09, 102)
	_append_rough_box(swl, Vector3(2.1, 0.74, 0.12), Transform3D(Basis.from_euler(Vector3(0, 0.21, -0.24)), Vector3(-1.85, -0.82, -0.08)), 0.10, 103)
	_append_rough_box(swl, Vector3(1.4, 0.58, 0.10), Transform3D(Basis.from_euler(Vector3(0, 0.21, -0.52)), Vector3(-2.35, -1.28, -0.10)), 0.10, 104)
	var wl_mi = MeshInstance3D.new(); wl_mi.mesh = swl.commit(); wl_mi.material_override = wing_mat; wl_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wing_l.add_child(wl_mi)

	var wing_r = Node3D.new()
	wing_r.name = "WingR"
	wing_r.position = Vector3(0.72, 0.55, -0.35)
	body.add_child(wing_r)
	var swr = SurfaceTool.new(); swr.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_rough_box(swr, Vector3(2.8, 0.44, 0.18), Transform3D(Basis.from_euler(Vector3(0, -0.21, -0.28)), Vector3(1.35, 0.35, 0)), 0.08, 105)
	_append_rough_box(swr, Vector3(2.6, 0.94, 0.13), Transform3D(Basis.from_euler(Vector3(0, -0.21, -0.14)), Vector3(1.40, -0.18, -0.05)), 0.09, 106)
	_append_rough_box(swr, Vector3(2.1, 0.74, 0.12), Transform3D(Basis.from_euler(Vector3(0, -0.21, 0.24)), Vector3(1.85, -0.82, -0.08)), 0.10, 107)
	_append_rough_box(swr, Vector3(1.4, 0.58, 0.10), Transform3D(Basis.from_euler(Vector3(0, -0.21, 0.52)), Vector3(2.35, -1.28, -0.10)), 0.10, 108)
	var wr_mi = MeshInstance3D.new(); wr_mi.mesh = swr.commit(); wr_mi.material_override = wing_mat; wr_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wing_r.add_child(wr_mi)

	var halo = Node3D.new()
	halo.name = "Halo"
	halo.position = Vector3(0, 2.38, -0.12)
	body.add_child(halo)
	var halo_mesh = MeshInstance3D.new()
	var torus = TorusMesh.new()
	torus.inner_radius = 0.85; torus.outer_radius = 1.05; torus.rings = 12; torus.ring_segments = 5
	halo_mesh.mesh = torus
	var halo_mat = PS2Materials.make_unshaded_unique(Color(1.0, 0.86, 0.28))
	halo_mesh.material_override = halo_mat
	halo_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.add_child(halo_mesh)
	for i in range(4):
		var a = i * PI * 0.5
		add_box(halo, Vector3(0.16, 0.16, 0.42), Vector3(cos(a) * 1.12, 0, sin(a) * 1.12), halo_mat, Vector3(0, rad_to_deg(-a) + 90.0, 0), "", 0.0, 1)

	var shield = MeshInstance3D.new()
	shield.name = "ShieldAura"
	var s_mesh = SphereMesh.new()
	s_mesh.radius = 2.05; s_mesh.height = 4.1; s_mesh.radial_segments = 10; s_mesh.rings = 5
	shield.mesh = s_mesh
	var shield_mat = PS2Materials.make_unshaded_unique(Color(1.0, 0.88, 0.30, 0.14), true)
	shield.material_override = shield_mat
	shield.position = Vector3(0, 0.2, 0)
	shield.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(shield)

	add_shadow_blob(root, 1.95)

	return {
		"root": root, "body": body, "head": head,
		"wing_l": wing_l, "wing_r": wing_r,
		"halo": halo, "shield": shield,
		"shield_mat": shield_mat, "wing_mat": wing_mat,
		"halo_mat": halo_mat, "eye_mat": eye_mat,
		"fury_group": fury_group, "armor_mat": armor_mat
	}
