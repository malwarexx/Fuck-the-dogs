extends RefCounted
# Aspecto dark fantasy de Diamond: acero obsidiana con vetas de diamante

static var _cache: Dictionary = {}

# textura de placa 16x16: borde remachado, grietas y vetas brillantes
static func _plate(kind: String) -> StandardMaterial3D:
	if _cache.has(kind):
		return _cache[kind]
	var albedo := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	var glow := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	glow.fill(Color.BLACK)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind)
	var base := Color(0.10, 0.12, 0.17) if kind != "trim" else Color(0.30, 0.24, 0.13)
	for y in 16:
		for x in 16:
			var c := base.lightened(rng.randf() * 0.10).darkened(y * 0.018)
			if x == 0 or y == 15 or x == 15:
				c = base.darkened(0.55)
			elif y == 0 or y == 1:
				c = base.lightened(0.30)
			albedo.set_pixel(x, y, c)
	for p in [Vector2i(2, 3), Vector2i(13, 3), Vector2i(2, 12), Vector2i(13, 12)]:
		albedo.set_pixelv(p, Color(0.62, 0.60, 0.66))
	if kind == "armor":
		var x := 8
		for y in range(3, 14):
			x = clampi(x + rng.randi_range(-1, 1), 4, 11)
			for px in [x, x + (1 if y % 4 == 0 else 0)]:
				albedo.set_pixel(px, y, Color(0.35, 0.95, 1.0))
				glow.set_pixel(px, y, Color(0.20, 0.85, 1.0))
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(albedo)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.metallic = 0.45
	m.roughness = 0.45
	m.emission_enabled = true
	m.emission = Color.WHITE
	m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	m.emission_texture = ImageTexture.create_from_image(glow)
	m.emission_energy_multiplier = 1.6
	_cache[kind] = m
	return m

static func _glow(c: Color) -> Material:
	return PS2Materials.make_unshaded(c)

static func _add(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

static func _box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m

static func _spike(radius: float, height: float) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.bottom_radius = radius
	m.top_radius = 0.0
	m.height = height
	m.radial_segments = 4
	m.rings = 1
	return m

static func apply(rig: Dictionary) -> void:
	var looks := {"Armor": "armor", "Helmet": "dark", "PauldronR": "armor", "Legging": "dark", "Boot": "armor", "ArmorDark": "dark", "BootTrim": "trim", "Belt": "trim"}
	for mi in rig["root"].find_children("*", "MeshInstance3D", true, false):
		for key in looks:
			if String(mi.name).begins_with(key) and (key != "Armor" or not String(mi.name).begins_with("ArmorDark")):
				mi.material_override = _plate(looks[key])
	var bone := _plate("trim")
	var cyan := _glow(Color(0.40, 0.95, 1.0))
	var eyes: MeshInstance3D = rig["eyes"]
	eyes.material_override = cyan
	var head: Node3D = rig["head"]
	for s in [-1.0, 1.0]:   # cuernos curvos y cresta
		_add(head, _spike(0.075, 0.24), bone, Vector3(s * 0.27, 0.40, 0.02), Vector3(0, 0, -s * 62))
		_add(head, _spike(0.048, 0.24), bone, Vector3(s * 0.38, 0.54, 0.02), Vector3(0, 0, -s * 14))
	for i in 3:
		_add(head, _spike(0.045, 0.17 - i * 0.03), cyan, Vector3(0, 0.45 - i * 0.02, 0.10 - i * 0.13), Vector3(-20 - i * 12, 0, 0))
	var body: Node3D = rig["body"]
	_add(body, _box(Vector3(0.11, 0.11, 0.05)), cyan, Vector3(0, 0.24, 0.135), Vector3(0, 0, 45))
	_add(body, _box(Vector3(0.17, 0.17, 0.03)), bone, Vector3(0, 0.24, 0.128), Vector3(0, 0, 45))
	for x in [-0.44, -0.33]:
		_add(body, _spike(0.05, 0.18), bone, Vector3(x, 0.68, 0.0), Vector3(0, 0, 18))
	_add(rig["arm_r"], _spike(0.055, 0.20), bone, Vector3(0.09, 0.27, 0.0), Vector3(0, 0, -25))
	# capa rasgada en los tres tramos que ya se animan
	var cloth := PS2Materials.make_flat_mat(Color(0.13, 0.04, 0.18), 0.95)
	var segs := [rig["cape"], rig["cape_s2"], rig["cape_s3"]]
	for i in 3:
		_add(segs[i], _box(Vector3(0.52 + i * 0.06, 0.20, 0.025)), cloth, Vector3(0, -0.08, -0.02 * i))
	for j in 5:
		_add(segs[2], _box(Vector3(0.09, 0.08 + (j % 2) * 0.09, 0.022)), cloth, Vector3(-0.26 + j * 0.13, -0.21 - (j % 2) * 0.04, -0.04))
	_add(rig["cape"], _box(Vector3(0.50, 0.05, 0.05)), bone, Vector3(0, 0.02, 0.0))

# Espada rúnica en píxeles: punta arriba. k filo oscuro, s acero, c runa, w filo brillante
const SWORD_ART := [
	"....w....", "...wsw...", "...kswk..", "...kcsw..", "...kssw..", "...kcsw..",
	"..wkssk..", "...kcsw..", "...kssw..", "...kcswk.", "...kcsk..", "v..kcsk..v",
	"vv.kssk.vv", ".vvvrrvvv", "..gvrrvg.", "....gg...", "....kv...", "....vk...",
	"....kv...", "...gggg..", "....rr...",
]
static var _sword_mesh: ArrayMesh = null

# una sola malla con color por vértice: superficie 0 metal, superficie 1 brillo
static func _build_sword_mesh() -> ArrayMesh:
	var colors := {"k": Color(0.05, 0.05, 0.09), "s": Color(0.22, 0.25, 0.34), "v": Color(0.24, 0.08, 0.36), "g": Color(0.62, 0.48, 0.20), "c": Color(0.20, 0.90, 1.0), "w": Color(0.85, 1.0, 1.0), "r": Color(1.0, 0.12, 0.30)}
	const PX := 0.048
	const GRIP_ROW := 17.0
	var tools := [SurfaceTool.new(), SurfaceTool.new()]
	for st in tools:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE
	var arrays := cube.get_mesh_arrays()
	for y in SWORD_ART.size():
		var row: String = SWORD_ART[y]
		for x in row.length():
			var ch: String = row[x]
			if ch == ".":
				continue
			var thick := 0.085 if y >= 11 and y <= 15 else (0.035 if ch == "w" else 0.055)
			var size := Vector3(PX, PX, thick)
			var at := Vector3((x - 4.5) * PX, (GRIP_ROW - y) * PX, 0)
			var st: SurfaceTool = tools[1 if ch in ["c", "w", "r"] else 0]
			for idx in arrays[Mesh.ARRAY_INDEX]:
				st.set_color(colors[ch])
				st.set_normal(arrays[Mesh.ARRAY_NORMAL][idx])
				st.add_vertex(arrays[Mesh.ARRAY_VERTEX][idx] * size + at)
	var mesh := ArrayMesh.new()
	for i in 2:
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.metallic = 0.4
		mat.roughness = 0.4
		if i == 1:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		tools[i].commit(mesh)
		mesh.surface_set_material(i, mat)
	return mesh

# reemplaza las cajas de la escena por la espada nueva, en la misma empuñadura
static func style_sword(sword: Node3D) -> void:
	for child in sword.get_children():
		sword.remove_child(child)
		child.queue_free()
	if _sword_mesh == null:
		_sword_mesh = _build_sword_mesh()
	var mi := MeshInstance3D.new()
	mi.mesh = _sword_mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# hoja en vertical: el filo mira arriba y abajo (según cómo se sostiene en la mano)
	var along := Vector3(-0.565, 0.803, -0.187).normalized()
	var held := Basis.from_euler(Vector3(deg_to_rad(7.0), deg_to_rad(90.0), deg_to_rad(45.0)))
	var up := held.inverse() * Vector3.UP
	var width := (up - along * up.dot(along)).normalized()
	mi.transform = Transform3D(Basis(width, along, width.cross(along)).scaled_local(Vector3.ONE * 1.3), Vector3(-0.093, -0.097, -0.011))
	sword.add_child(mi)

# Barrido estilo Minecraft (píxeles gruesos blancos y grises) con cola dark fantasy.
# El borde exterior queda a 0.49 del centro y abre 215 grados, igual que el golpe.
static func sweep_texture(cell: int, frames: int) -> ImageTexture:
	const HALF := 107.5
	var img := Image.create_empty(cell * frames, cell, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for f in frames:
		var t := float(f + 1) / frames
		var head := lerpf(-HALF * 0.3, HALF, minf(1.0, t * 2.0))
		var tail := lerpf(-HALF, HALF * 0.55, clampf(t * 1.4 - 0.55, 0.0, 1.0))
		var fade := 1.0 - maxf(0.0, t - 0.7) * 2.2
		for y in cell:
			for x in cell:
				var v := Vector2(x + 0.5 - cell * 0.5, y + 0.5 - cell * 0.5) / cell
				var deg := wrapf(rad_to_deg(v.angle()) + 90.0, -180.0, 180.0)   # 0 = al frente
				if deg < tail or deg > head:
					continue
				var k := clampf((deg - tail) / maxf(1.0, head - tail), 0.0, 1.0)
				var d := v.length()
				var thick := 0.045 + 0.13 * sin(k * PI * 0.9)
				if d > 0.49:
					continue
				var col: Color
				if d >= 0.49 - thick:
					var e := (d - (0.49 - thick)) / thick
					if e > 0.62: col = Color(1.0, 1.0, 1.0)
					elif e > 0.36: col = Color(0.80, 0.84, 0.88)
					elif e > 0.16: col = Color(0.35, 0.85, 0.95)
					else: col = Color(0.36, 0.12, 0.52)
					if k < 0.3 and (x + y) % 2 == 0:   # cola entramada
						continue
				elif d > 0.49 - thick - 0.07 and rng.randf() < 0.09 * k:
					col = Color(0.90, 0.92, 0.95)   # pixeles sueltos, como en Minecraft
				else:
					continue
				col.a = clampf(ceilf((0.35 + k) * 4.0) / 4.0, 0.0, 1.0) * clampf(fade, 0.0, 1.0)
				img.set_pixel(f * cell + x, y, col)
	return ImageTexture.create_from_image(img)
