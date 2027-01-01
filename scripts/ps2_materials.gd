extends Node
class_name PS2Materials

# ==============================================================================
# FÁBRICA DE TEXTURAS PIXELADAS Y MATERIALES ESTILO PS2 (DARK FANTASY)
# Todo cacheado en memoria una sola vez con TEXTURE_FILTER_NEAREST
# ==============================================================================

static var _tex_cache: Dictionary = {}
static var _mat_cache: Dictionary = {}
static var _flat_cache: Dictionary = {}
static var _unshaded_cache: Dictionary = {}
static var _flash_mat: StandardMaterial3D = null

static func get_flash_mat() -> StandardMaterial3D:
	if _flash_mat == null:
		_flash_mat = StandardMaterial3D.new()
		_flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_flash_mat.albedo_color = Color.WHITE
	return _flash_mat

const PREFER_PROCEDURAL_ENV: Array[String] = ["cobble", "dead_grass", "stone_wall", "limbo_marble", "bark", "wood_sign"]

static func get_texture(id: String) -> ImageTexture:
	if _tex_cache.has(id):
		return _tex_cache[id]
	# Intentar cargar desde disco (excepto texturas de entorno mejoradas proceduralmente)
	if not (id in PREFER_PROCEDURAL_ENV):
		var baked_path = "res://assets/baked/textures/%s.png" % id
		if ResourceLoader.exists(baked_path):
			var t = load(baked_path) as ImageTexture
			if t != null:
				_tex_cache[id] = t
				return t
	# Generar proceduralmente si no existe en disco
	var img: Image
	match id:
		"cobble": img = _make_cobble_img(128, 128)
		"dead_grass": img = _make_dead_grass_img(128, 128)
		"stone_wall": img = _make_stone_wall_img(128, 128)
		"limbo_marble": img = _make_limbo_marble_img(128, 128)
		"mandala": img = _make_mandala_img(128, 128)
		"shadow_blob": img = _make_shadow_blob_img(32, 32)
		"glow_blob": img = _make_glow_blob_img(32, 32)
		"bark": img = _make_bark_img(64, 64)
		"wood_sign": img = _make_wood_sign_img(128, 64)
		"fur_cat": img = _make_gritty_fur_img(32, 32, Color(0.24, 0.21, 0.30), Color(0.11, 0.09, 0.16), 101)
		"fur_golden": img = _make_gritty_fur_img(32, 32, Color(0.68, 0.49, 0.24), Color(0.36, 0.23, 0.10), 202)
		"fur_dalmatian": img = _make_spotted_fur_img(32, 32, Color(0.84, 0.81, 0.75), Color(0.14, 0.12, 0.15), 303)
		"fur_calico": img = _make_calico_fur_img(64, 64, 1212)
		"fur_boxer": img = _make_gritty_fur_img(32, 32, Color(0.50, 0.27, 0.19), Color(0.24, 0.12, 0.09), 404)
		"fur_husky": img = _make_gritty_fur_img(32, 32, Color(0.46, 0.50, 0.59), Color(0.20, 0.23, 0.30), 505)
		"scarf_cloth": img = _make_cloth_img(32, 32, Color(0.76, 0.11, 0.19), 606)
		"boss_armor": img = _make_cracked_plate_img(32, 32, Color(0.86, 0.81, 0.74), Color(0.42, 0.36, 0.30), 707)
		"boss_wing": img = _make_feathers_img(32, 32, 808)
		"rust_iron": img = _make_rust_iron_img(32, 32, 909)
		"ps2_vignette": img = _make_ps2_vignette_img(256, 192)
		# ── TEXTURAS PIXEL ART (estilo Minecraft dark fantasy) ──
		"pix_diamond_armor": img = _make_pixel_diamond_img(16, 16, 4101, false)
		"pix_diamond_boots": img = _make_pixel_diamond_img(16, 16, 4105, true)
		"pix_diamond_armor_light": img = _make_pixel_diamond_variant(16, 16, 4107, 0.22, 0.16)
		"pix_diamond_armor_dark": img = _make_pixel_diamond_variant(16, 16, 4109, -0.28, -0.20)
		"pix_diamond_fur": img = _make_pixel_noise_img(16, 16, Color(0.135, 0.13, 0.16), Color(0.075, 0.07, 0.095), Color(0.205, 0.19, 0.245), 4111, 0.34, 0.22, 0.05)
		"pix_diamond_fur_light": img = _make_pixel_noise_img(16, 16, Color(0.21, 0.195, 0.25), Color(0.115, 0.105, 0.14), Color(0.30, 0.28, 0.35), 4115, 0.34, 0.22, 0.05)
		"pix_diamond_ear": img = _make_pixel_noise_img(16, 16, Color(0.62, 0.42, 0.55), Color(0.40, 0.25, 0.36), Color(0.80, 0.60, 0.72), 4113, 0.28, 0.20, 0.04)
		"pix_diamond_glint": img = _make_pixel_diamond_variant(16, 16, 4121, 0.30, 0.26)
		"pix_cat_fur": img = _make_pixel_noise_img(16, 16, Color(0.145, 0.125, 0.205), Color(0.075, 0.065, 0.115), Color(0.23, 0.20, 0.31), 4201, 0.34, 0.22, 0.045)
		"pix_cat_fur_light": img = _make_pixel_noise_img(16, 16, Color(0.225, 0.195, 0.305), Color(0.12, 0.10, 0.175), Color(0.34, 0.30, 0.45), 4211, 0.34, 0.22, 0.045)
		"pix_cat_ear": img = _make_pixel_noise_img(16, 16, Color(0.52, 0.12, 0.22), Color(0.30, 0.06, 0.12), Color(0.70, 0.22, 0.34), 4213, 0.28, 0.20, 0.04)
		"pix_cat_chest": img = _make_pixel_noise_img(16, 16, Color(0.66, 0.62, 0.73), Color(0.45, 0.42, 0.54), Color(0.83, 0.80, 0.89), 4203, 0.28, 0.22, 0.03)
		"pix_cat_scarf": img = _make_pixel_noise_img(16, 16, Color(0.62, 0.085, 0.16), Color(0.36, 0.045, 0.09), Color(0.86, 0.17, 0.26), 4205, 0.26, 0.20, 0.04, true)
		"pix_cat_cape_dark": img = _make_pixel_noise_img(16, 16, Color(0.31, 0.05, 0.095), Color(0.16, 0.025, 0.05), Color(0.47, 0.10, 0.16), 4207, 0.28, 0.18, 0.03, true)
		"pix_cat_iron": img = _make_pixel_noise_img(16, 16, Color(0.34, 0.35, 0.42), Color(0.17, 0.17, 0.23), Color(0.53, 0.55, 0.64), 4209, 0.26, 0.18, 0.045)
		"pix_pelu_calico": img = _make_pixel_calico_img(16, 16, 4301)
		"pix_pelu_cream": img = _make_pixel_noise_img(16, 16, Color(0.94, 0.89, 0.81), Color(0.79, 0.71, 0.62), Color(1.0, 0.96, 0.90), 4303, 0.26, 0.22, 0.03)
		"pix_pelu_pink": img = _make_pixel_noise_img(16, 16, Color(0.88, 0.36, 0.58), Color(0.60, 0.20, 0.38), Color(1.0, 0.56, 0.74), 4305, 0.25, 0.20, 0.04, true)
		"pix_pelu_pink_dark": img = _make_pixel_noise_img(16, 16, Color(0.61, 0.22, 0.40), Color(0.37, 0.115, 0.24), Color(0.82, 0.36, 0.56), 4307, 0.28, 0.18, 0.03, true)
		"pix_pelu_bow": img = _make_pixel_noise_img(16, 16, Color(1.0, 0.48, 0.72), Color(0.80, 0.28, 0.52), Color(1.0, 0.74, 0.87), 4309, 0.24, 0.22, 0.05)
		"pix_pelu_black": img = _make_pixel_noise_img(16, 16, Color(0.105, 0.095, 0.125), Color(0.045, 0.04, 0.06), Color(0.20, 0.18, 0.24), 4311, 0.28, 0.17, 0.035)
		"pix_pelu_orange": img = _make_pixel_noise_img(16, 16, Color(0.93, 0.48, 0.14), Color(0.66, 0.29, 0.06), Color(1.0, 0.66, 0.27), 4313, 0.30, 0.20, 0.045)
		"pix_negro_fur": img = _make_pixel_noise_img(16, 16, Color(0.08, 0.075, 0.10), Color(0.035, 0.03, 0.05), Color(0.145, 0.135, 0.19), 4401, 0.30, 0.17, 0.04)
		"pix_negro_chest": img = _make_pixel_noise_img(16, 16, Color(0.135, 0.125, 0.175), Color(0.07, 0.06, 0.10), Color(0.22, 0.20, 0.28), 4403, 0.28, 0.18, 0.035)
		"pix_negro_scarf": img = _make_pixel_noise_img(16, 16, Color(0.07, 0.44, 0.15), Color(0.03, 0.25, 0.08), Color(0.15, 0.70, 0.25), 4405, 0.25, 0.20, 0.06, true)
		"pix_negro_scarf_dark": img = _make_pixel_noise_img(16, 16, Color(0.035, 0.24, 0.085), Color(0.015, 0.13, 0.045), Color(0.08, 0.40, 0.14), 4407, 0.28, 0.18, 0.04, true)
		"pix_negro_green": img = _make_pixel_noise_img(16, 16, Color(0.16, 0.85, 0.28), Color(0.08, 0.55, 0.16), Color(0.40, 1.0, 0.48), 4409, 0.22, 0.25, 0.08)
		"pix_negro_fur_light": img = _make_pixel_noise_img(16, 16, Color(0.125, 0.12, 0.165), Color(0.06, 0.055, 0.09), Color(0.21, 0.20, 0.27), 4413, 0.32, 0.20, 0.045)
		"pix_negro_ear": img = _make_pixel_noise_img(16, 16, Color(0.30, 0.07, 0.13), Color(0.16, 0.035, 0.07), Color(0.46, 0.13, 0.21), 4411, 0.28, 0.20, 0.035)
		"pix_negro_green_dark": img = _make_pixel_noise_img(16, 16, Color(0.10, 0.55, 0.20), Color(0.05, 0.32, 0.11), Color(0.25, 0.80, 0.34), 4415, 0.26, 0.22, 0.06)
		"pix_dog_golden": img = _make_pixel_noise_img(16, 16, Color(0.62, 0.42, 0.16), Color(0.36, 0.22, 0.075), Color(0.82, 0.61, 0.28), 4501, 0.30, 0.18, 0.04)
		"pix_dog_dalmatian": img = _make_pixel_spotted_img(16, 16, Color(0.84, 0.81, 0.75), Color(0.58, 0.55, 0.50), Color(0.95, 0.93, 0.88), Color(0.10, 0.09, 0.12), 4503)
		"pix_dog_boxer": img = _make_pixel_noise_img(16, 16, Color(0.42, 0.22, 0.11), Color(0.23, 0.105, 0.05), Color(0.61, 0.36, 0.20), 4505, 0.30, 0.18, 0.035)
		"pix_dog_husky": img = _make_pixel_noise_img(16, 16, Color(0.35, 0.39, 0.47), Color(0.17, 0.195, 0.26), Color(0.64, 0.68, 0.77), 4507, 0.28, 0.20, 0.04)
		"pix_dog_elite": img = _make_pixel_noise_img(16, 16, Color(0.74, 0.53, 0.13), Color(0.45, 0.28, 0.05), Color(0.94, 0.76, 0.32), 4509, 0.27, 0.22, 0.06)
		"pix_boss_armor": img = _make_pixel_boss_armor_img(16, 16, 4601)
		"pix_boss_wing": img = _make_pixel_boss_wing_img(16, 16, 4603)
		"pix_boss_robe": img = _make_pixel_noise_img(16, 16, Color(0.36, 0.06, 0.11), Color(0.19, 0.03, 0.06), Color(0.53, 0.11, 0.18), 4605, 0.27, 0.19, 0.035, true)
		_:
			img = Image.create(8, 8, false, Image.FORMAT_RGBA8)
			img.fill(Color.WHITE)
	var tex = ImageTexture.create_from_image(img)
	_tex_cache[id] = tex
	return tex

static func get_mat(key: String) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m = StandardMaterial3D.new()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	match key:
		"cobble":
			m.albedo_texture = get_texture("cobble")
			m.uv1_scale = Vector3(16.5, 11.0, 1.0)
			m.roughness = 0.94
		"dead_grass":
			m.albedo_texture = get_texture("dead_grass")
			m.uv1_scale = Vector3(16.0, 16.0, 1.0)
			m.roughness = 0.98
		"stone_wall":
			m.albedo_texture = get_texture("stone_wall")
			m.uv1_scale = Vector3(6.0, 1.8, 1.0)
			m.roughness = 0.92
		"stone_pillar":
			m.albedo_texture = get_texture("stone_wall")
			m.albedo_color = Color(0.86, 0.84, 0.92)
			m.uv1_scale = Vector3(1.5, 3.0, 1.0)
			m.roughness = 0.88
		"iron":
			m.albedo_texture = get_texture("rust_iron")
			m.albedo_color = Color(0.82, 0.84, 0.90)
			m.roughness = 0.72
		"bark":
			m.albedo_texture = get_texture("bark")
			m.roughness = 0.98
		"limbo_floor":
			m.albedo_texture = get_texture("limbo_marble")
			m.uv1_scale = Vector3(12.0, 9.0, 1.0)
			m.roughness = 0.75
		"limbo_pillar":
			m.albedo_texture = get_texture("limbo_marble")
			m.albedo_color = Color(1.0, 0.95, 0.88)
			m.uv1_scale = Vector3(1.5, 4.0, 1.0)
			m.roughness = 0.65
		"limbo_gold":
			m.albedo_texture = get_texture("boss_armor")
			m.albedo_color = Color(0.95, 0.76, 0.28)
			m.roughness = 0.45
			m.emission_enabled = true
			m.emission = Color(0.45, 0.32, 0.05)
			m.emission_energy_multiplier = 0.38
		"mandala_dec":
			m.albedo_texture = get_texture("mandala")
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(1.0, 0.85, 0.42, 0.52)
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"courtyard_rune":
			m.albedo_texture = get_texture("mandala")
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(0.68, 0.18, 0.22, 0.32)
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"shadow_blob":
			m.albedo_texture = get_texture("shadow_blob")
			m.render_priority = 1   # siempre encima de las otras manchas transparentes
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"flame":
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(1.0, 0.58, 0.14)
		"flame_core":
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(1.0, 0.94, 0.62)
		"wood_sign":
			m.albedo_texture = get_texture("wood_sign")
			m.roughness = 0.95
		"shaft_gold":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			m.albedo_color = Color(1.0, 0.85, 0.42, 0.08)
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		"torch_pool":
			m.albedo_texture = get_texture("shadow_blob")
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			m.albedo_color = Color(1.0, 0.58, 0.20, 0.56)
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		"cat_fur":
			m.albedo_texture = get_texture("fur_cat")
			m.emission_enabled = true
			m.emission = Color(0.14, 0.12, 0.22)
			m.emission_energy_multiplier = 0.22
		"scarf_cloth":
			m.albedo_texture = get_texture("scarf_cloth")
			m.emission_enabled = true
			m.emission = Color(0.30, 0.04, 0.08)
			m.emission_energy_multiplier = 0.18
		"fur_golden":
			m.albedo_texture = get_texture("fur_golden")
			m.emission_enabled = true
			m.emission = Color(0.28, 0.18, 0.08)
			m.emission_energy_multiplier = 0.16
		"fur_dalmatian":
			m.albedo_texture = get_texture("fur_dalmatian")
			m.emission_enabled = true
			m.emission = Color(0.24, 0.22, 0.22)
			m.emission_energy_multiplier = 0.14
		"fur_calico":
			m.albedo_texture = get_texture("fur_calico")
			m.emission_enabled = true
			m.emission = Color(0.26, 0.20, 0.16)
			m.emission_energy_multiplier = 0.16
		"fur_boxer":
			m.albedo_texture = get_texture("fur_boxer")
			m.emission_enabled = true
			m.emission = Color(0.22, 0.10, 0.07)
			m.emission_energy_multiplier = 0.18
		"fur_husky":
			m.albedo_texture = get_texture("fur_husky")
			m.emission_enabled = true
			m.emission = Color(0.18, 0.21, 0.28)
			m.emission_energy_multiplier = 0.18
		"boss_armor_tex":
			m.albedo_texture = get_texture("boss_armor")
			m.emission_enabled = true
			m.emission = Color(0.26, 0.22, 0.18)
			m.emission_energy_multiplier = 0.18
		"boss_wing_tex":
			m.albedo_texture = get_texture("boss_wing")
			m.emission_enabled = true
			m.emission = Color(0.34, 0.30, 0.24)
			m.emission_energy_multiplier = 0.26
	_mat_cache[key] = m
	return m

static func make_flat_mat(col: Color, roughness: float = 0.85, metallic: float = 0.0, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var key = "%s_%.2f_%.2f_%s_%.2f" % [col.to_html(), roughness, metallic, emission.to_html(), emission_energy]
	if _flat_cache.has(key):
		return _flat_cache[key]
	var m = StandardMaterial3D.new()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.albedo_color = col
	m.roughness = roughness
	m.metallic = metallic
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = emission_energy
	_flat_cache[key] = m
	return m

static func make_pixel_mat(key: String, tex_id: String, emission: Color = Color.BLACK, emission_energy: float = 0.0, uv_scale: Vector2 = Vector2.ONE, roughness: float = 0.86, metallic: float = 0.0) -> StandardMaterial3D:
	# Material con textura pixel art 16x16 (filtro NEAREST) cacheado por key
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m = StandardMaterial3D.new()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.albedo_texture = get_texture(tex_id)
	m.uv1_scale = Vector3(uv_scale.x, uv_scale.y, 1.0)
	m.roughness = roughness
	m.metallic = metallic
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = emission_energy
	_mat_cache[key] = m
	return m

static func make_unshaded(col: Color, additive: bool = false) -> StandardMaterial3D:
	var key = "%s_%s" % [col.to_html(), "1" if additive else "0"]
	if _unshaded_cache.has(key):
		return _unshaded_cache[key]
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col
	if col.a < 0.999 or additive:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_unshaded_cache[key] = m
	return m

static func make_unshaded_unique(col: Color, additive: bool = false) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col
	if col.a < 0.999 or additive:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

# ==============================================================================
# GENERADORES DE TEXTURAS PIXEL ART (ESTILO PS2 SUCIO / GÓTICO)
# ==============================================================================

static func _make_cobble_img(w: int, h: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = 1337
	var n_macro = FastNoiseLite.new(); n_macro.seed = 133; n_macro.frequency = 0.045; n_macro.fractal_octaves = 3
	# Mortero oscuro profundo con variación de humedad
	for iy in range(h):
		for ix in range(w):
			var mo := 0.065 + n_macro.get_noise_2d(ix, iy) * 0.025
			img.set_pixel(ix, iy, Color(mo * 0.9, mo * 0.95, mo * 1.15))

	var rows = 6
	var rh: int = int(ceil(float(h) / float(rows)))
	for r in range(rows):
		var cols = 4 if r % 2 == 0 else 5
		var cw: int = int(ceil(float(w) / float(cols)))
		var offset = (cw / 2) if (r % 2 == 1) else 0
		for c in range(-1, cols + 1):
			var x0 = c * cw + offset + 2
			var y0 = r * rh + 2
			var bw = cw - 3
			var bh = rh - 3
			var base = rng.randf_range(0.20, 0.34)
			var cool = rng.randf_range(-0.02, 0.06)
			var moss_amt = rng.randf_range(0.25, 0.65) if rng.randf() < 0.42 else 0.0
			var crack_hit = rng.randf() < 0.38
			var crack_x = rng.randi_range(3, maxi(4, bw - 4))
			var stone_col = Color(base * 0.93, base * 0.94, base + cool)
			if moss_amt > 0.0:
				stone_col = stone_col.lerp(Color(0.11, 0.25, 0.14), moss_amt)
			for dy in range(bh):
				for dx in range(bw):
					var px = posmod(x0 + dx, w)
					var py = posmod(y0 + dy, h)
					# Esquinas sutilmente gastadas
					if (dx == 0 or dx == bw - 1) and (dy == 0 or dy == bh - 1):
						continue
					var macro = n_macro.get_noise_2d(px, py) * 0.06
					var grain = rng.randf_range(-0.028, 0.028)
					var out = stone_col
					# Bisel superior-izquierdo iluminado / inferior-derecho sombreado
					if dy <= 1 or dx == 0:
						out = out.lightened(0.14)
					elif dy >= bh - 2 or dx == bw - 1:
						out = out.darkened(0.28)
					# Grieta orgánica dentro del adoquín
					if crack_hit and absi(dx - (crack_x + int(sin(dy * 0.7) * 2.0))) == 0 and dy > 1 and dy < bh - 2:
						out = out.darkened(0.45)
					# Musgo pegado a las juntas
					if (dy == 0 or dy == bh - 1) and rng.randf() < 0.24:
						out = out.lerp(Color(0.12, 0.28, 0.13), 0.62)
					out = Color(clampf(out.r + macro + grain, 0, 1), clampf(out.g + macro + grain, 0, 1), clampf(out.b + macro + grain, 0, 1))
					img.set_pixel(px, py, out)
	return img

static func _make_dead_grass_img(w: int, h: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = 4201
	var n_patch = FastNoiseLite.new(); n_patch.seed = 420; n_patch.frequency = 0.055; n_patch.fractal_octaves = 3
	for iy in range(h):
		for ix in range(w):
			var p = n_patch.get_noise_2d(ix, iy)
			var c = Color(0.08, 0.13, 0.09)
			if p > 0.18:
				c = Color(0.12, 0.21, 0.11)
			elif p < -0.18:
				c = Color(0.06, 0.07, 0.06)   # parches de tierra húmeda
			var g = rng.randf_range(-0.025, 0.025)
			img.set_pixel(ix, iy, Color(clampf(c.r + g, 0, 1), clampf(c.g + g, 0, 1), clampf(c.b + g, 0, 1)))
	# Briznas verticales/inclinadas + pequeñas piedras y hojas secas
	for i in range(420):
		var bx = rng.randi_range(0, w - 1)
		var by = rng.randi_range(0, h - 1)
		var bh = rng.randi_range(2, 5)
		var blade_c = Color(0.14, 0.24, 0.12) if rng.randf() < 0.7 else Color(0.22, 0.20, 0.11)
		for k in range(bh):
			img.set_pixel(posmod(bx + (1 if k > 2 and i % 2 == 0 else 0), w), posmod(by - k, h), blade_c.lightened(k * 0.06))
	for i in range(28):
		var px = rng.randi_range(0, w - 1)
		var py = rng.randi_range(0, h - 1)
		var col = Color(0.22, 0.22, 0.26) if rng.randf() < 0.65 else Color(0.28, 0.19, 0.11)
		img.set_pixel(px, py, col)
		img.set_pixel(posmod(px + 1, w), py, col.darkened(0.2))
	return img

static func _make_stone_wall_img(w: int, h: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = 9001
	var n_weath = FastNoiseLite.new(); n_weath.seed = 901; n_weath.frequency = 0.05; n_weath.fractal_octaves = 3
	# Fondo de mortero oscuro
	img.fill(Color(0.05, 0.045, 0.07))
	var rows = 6
	var rh: int = int(ceil(float(h) / float(rows)))
	for r in range(rows):
		var cols = 3 if r % 2 == 0 else 4
		var cw: int = int(ceil(float(w) / float(cols)))
		var offset = (cw / 2) if (r % 2 == 1) else 0
		for c in range(-1, cols + 1):
			var x0 = c * cw + offset + 2
			var y0 = r * rh + 2
			var bw = cw - 3
			var bh = rh - 3
			var b = rng.randf_range(0.16, 0.28)
			var col = Color(b * 0.94, b * 0.91, b * 1.10)
			var cracked = rng.randf() < 0.45
			var cx = rng.randi_range(4, maxi(5, bw - 5))
			for dy in range(bh):
				for dx in range(bw):
					var px = posmod(x0 + dx, w)
					var py = posmod(y0 + dy, h)
					var g = rng.randf_range(-0.025, 0.025) + n_weath.get_noise_2d(px, py) * 0.05
					var out = col
					if dy <= 1 or dx == 0:
						out = col.lightened(0.14)
					elif dy >= bh - 2 or dx == bw - 1:
						out = col.darkened(0.32)
					if cracked and absi(dx - (cx + int(cos(dy * 0.8) * 2.0))) == 0 and dy > 1 and dy < bh - 2:
						out = out.darkened(0.45)
					# Oscurecimiento por humedad cerca de la base
					var damp = clampf(float(py) / float(h) - 0.55, 0.0, 0.45)
					out = out.darkened(damp * 0.42)
					img.set_pixel(px, py, Color(clampf(out.r + g, 0, 1), clampf(out.g + g, 0, 1), clampf(out.b + g, 0, 1)))
	# Hiedra y musgo trepando desde la base y goteando desde arriba
	for ix in range(w):
		var mh = rng.randi_range(6, 22)
		for iy in range(h - mh, h):
			var k = float(iy - (h - mh)) / maxf(1.0, float(mh))
			img.set_pixel(ix, iy, img.get_pixel(ix, iy).lerp(Color(0.08, 0.19, 0.10), clampf(k * 0.72, 0.0, 0.72)))
		if rng.randf() < 0.28:
			var top_d = rng.randi_range(4, 16)
			for iy in range(top_d):
				img.set_pixel(ix, iy, img.get_pixel(ix, iy).lerp(Color(0.07, 0.16, 0.09), 0.52))
	return img

static func _make_limbo_marble_img(w: int, h: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = 7777
	var n_vein = FastNoiseLite.new(); n_vein.seed = 777; n_vein.frequency = 0.04; n_vein.fractal_octaves = 4
	img.fill(Color(0.14, 0.10, 0.12))
	var tile: int = w / 2
	for ty in range(2):
		for tx in range(2):
			var shade = rng.randf_range(0.19, 0.29)
			var base = Color(shade * 1.12, shade * 0.96, shade * 0.90)
			for iy in range(ty * tile + 2, (ty + 1) * tile - 2):
				for ix in range(tx * tile + 2, (tx + 1) * tile - 2):
					var v_raw = n_vein.get_noise_2d(ix, iy)
					var vein_line = 1.0 - clampf(absf(sin((ix + iy) * 0.09 + v_raw * 5.0)), 0.0, 1.0)
					var c = base.darkened(v_raw * 0.18).lerp(Color(0.46, 0.36, 0.24), pow(vein_line, 8.0) * 0.55)
					if iy == ty * tile + 2 or ix == tx * tile + 2:
						c = c.lightened(0.14)
					elif iy == (ty + 1) * tile - 3 or ix == (tx + 1) * tile - 3:
						c = c.darkened(0.28)
					img.set_pixel(ix, iy, c)
	# Filigranas doradas en las juntas de mármol
	for i in range(w):
		var gold_main = Color(0.72, 0.54, 0.20)
		var gold_dim = Color(0.48, 0.36, 0.14)
		for off in [0, 1]:
			img.set_pixel(i, off, gold_main if off == 0 else gold_dim)
			img.set_pixel(off, i, gold_main if off == 0 else gold_dim)
			img.set_pixel(i, tile + off - 1, gold_main if off == 0 else gold_dim)
			img.set_pixel(tile + off - 1, i, gold_main if off == 0 else gold_dim)
	return img

static func _make_mandala_img(w: int, h: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cx = w * 0.5
	var cy = h * 0.5
	for iy in range(h):
		for ix in range(w):
			var dx = ix - cx
			var dy = iy - cy
			var r = sqrt(dx * dx + dy * dy)
			var a = atan2(dy, dx)
			var on_ring = absf(r - 58.0) < 2.2 or absf(r - 48.0) < 1.5 or absf(r - 22.0) < 1.5
			var on_star = false
			if r > 22.0 and r < 48.0:
				var spoke = absf(sin(a * 4.0))
				if spoke < 0.08:
					on_star = true
			# Octagrama (2 cuadrados rotados)
			var c1 = maxf(absf(dx), absf(dy))
			var rx = dx * 0.7071 - dy * 0.7071
			var ry = dx * 0.7071 + dy * 0.7071
			var c2 = maxf(absf(rx), absf(ry))
			var on_sq = (absf(c1 - 36.0) < 1.4 and r < 54.0) or (absf(c2 - 36.0) < 1.4 and r < 54.0)
			if on_ring or on_star or on_sq:
				img.set_pixel(ix, iy, Color(1, 1, 1, 1))
	return img

static func _make_shadow_blob_img(w: int, h: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var cx = w * 0.5
	var cy = h * 0.5
	for iy in range(h):
		for ix in range(w):
			var d = Vector2(ix - cx, iy - cy).length() / (w * 0.5)
			var a = clampf((1.0 - d * d) * 0.65, 0.0, 0.65)
			img.set_pixel(ix, iy, Color(0.0, 0.0, 0.0, a))
	return img

# Blob radial blanco (RGB blanco, alfa radial): sirve para charcos de luz aditivos
# y para zonas oscuras multiplicadas por un color casi negro.
static func _make_glow_blob_img(w: int, h: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var cx = w * 0.5
	var cy = h * 0.5
	for iy in range(h):
		for ix in range(w):
			var d = Vector2(ix - cx, iy - cy).length() / (w * 0.5)
			var a = clampf(1.0 - d, 0.0, 1.0)
			a = a * a * (3.0 - 2.0 * a)
			img.set_pixel(ix, iy, Color(1.0, 1.0, 1.0, a))
	return img

static func _make_bark_img(w: int, h: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = 2024
	var n_ridge = FastNoiseLite.new(); n_ridge.seed = 202; n_ridge.frequency = 0.12; n_ridge.fractal_octaves = 3
	for iy in range(h):
		for ix in range(w):
			var ridge = sin(ix * 0.55 + n_ridge.get_noise_2d(ix, iy) * 4.5) * 0.055
			var g = rng.randf_range(-0.02, 0.02)
			var c = Color(clampf(0.16 + ridge + g, 0, 1), clampf(0.11 + ridge * 0.8 + g, 0, 1), clampf(0.09 + ridge * 0.6 + g, 0, 1))
			if ridge < -0.032:
				c = c.darkened(0.35)
			elif rng.randf() < 0.04 and iy > h / 2:
				c = c.lerp(Color(0.10, 0.22, 0.11), 0.55)
			img.set_pixel(ix, iy, c)
	return img

static func _make_wood_sign_img(w: int, h: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = 8080
	var plank_h: int = maxi(4, h / 4)
	for iy in range(h):
		var seam = ((iy % plank_h) == 0)
		var shade = -0.02 if ((iy / plank_h) % 2 == 0) else 0.025
		for ix in range(w):
			var grain = sin(ix * 0.16 + sin(iy * 0.4) * 2.0) * 0.028 + rng.randf_range(-0.018, 0.018)
			var c = Color(0.11, 0.065, 0.04) if seam else Color(clampf(0.28 + shade + grain, 0, 1), clampf(0.17 + shade * 0.6 + grain * 0.7, 0, 1), clampf(0.10 + grain * 0.4, 0, 1))
			img.set_pixel(ix, iy, c)
	# Marco metálico remachado y borde carmesí envejecido
	for iy in range(4, h - 4):
		for ix in range(6, w - 6):
			var on_border = (iy <= 6 or iy >= h - 7 or ix <= 8 or ix >= w - 9)
			if on_border:
				img.set_pixel(ix, iy, Color(0.72, 0.12, 0.16) if (ix + iy) % 3 != 0 else Color(0.50, 0.08, 0.11))
	return img

# ==============================================================================
# TEXTURAS GRITTY PS2 PARA PERSONAJES (PELAJE SUCIO, ARMADURA AGRIETADA, ÓXIDO)
# ==============================================================================

static func _make_gritty_fur_img(w: int, h: int, base_col: Color, dark_col: Color, seed_val: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_val
	for iy in range(h):
		# Sombra AO horneada arriba/abajo para relieve PS2 sin luces extra
		var v_ao = 1.0 - (float(iy) / float(h)) * 0.28
		for ix in range(w):
			var streak = sin(float(ix) * 1.9 + float(iy) * 0.45) * 0.5 + 0.5
			var n = rng.randf()
			var t = clampf(streak * 0.45 + n * 0.55, 0.0, 1.0)
			var c = base_col.lerp(dark_col, t * 0.72)
			# Cicatriz o suciedad puntual
			if n > 0.94:
				c = c.lightened(0.16)
			elif n < 0.07:
				c = c.darkened(0.32)
			img.set_pixel(ix, iy, Color(c.r * v_ao, c.g * v_ao, c.b * v_ao))
	return img

static func _make_spotted_fur_img(w: int, h: int, base_col: Color, spot_col: Color, seed_val: int) -> Image:
	var img = _make_gritty_fur_img(w, h, base_col, base_col.darkened(0.28), seed_val)
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_val + 17
	for _s in range(11):
		var cx = rng.randi_range(2, w - 3)
		var cy = rng.randi_range(2, h - 3)
		var r = rng.randi_range(2, 4)
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if dx * dx + dy * dy <= r * r + rng.randi_range(-1, 1):
					var px = posmod(cx + dx, w)
					var py = posmod(cy + dy, h)
					img.set_pixel(px, py, spot_col.lerp(Color(0.22, 0.19, 0.22), rng.randf() * 0.2))
	return img

# Pelaje calico ORDENADO: crema limpio con dos bloques de color simétricos (naranja / negro)
# en las franjas laterales, dejando el centro blanco para el blaze de la cara.
# Sin manchas al azar: el grano PS2 y el AO horneado siguen dando relieve.
static func _make_calico_fur_img(w: int, h: int, seed_val: int) -> Image:
	var img = _make_gritty_fur_img(w, h, Color(0.99, 0.96, 0.91), Color(0.91, 0.86, 0.80), seed_val)
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_val + 31
	var orange = Color(0.95, 0.50, 0.16)
	var black = Color(0.14, 0.12, 0.15)
	for iy in range(h):
		var v = float(iy) / float(h)
		for ix in range(w):
			var u = float(ix) / float(w)
			var col := Color.TRANSPARENT
			if u < 0.20 and v < 0.54:
				col = orange
			elif u > 0.80 and v < 0.54:
				col = black
			if col.a > 0.0:
				var ao = 1.0 - v * 0.20
				var grain = rng.randf_range(0.94, 1.06)
				var c = col * (ao * grain)
				img.set_pixel(ix, iy, Color(clampf(c.r, 0, 1), clampf(c.g, 0, 1), clampf(c.b, 0, 1)))
	return img

static func _make_cloth_img(w: int, h: int, base_col: Color, seed_val: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_val
	for iy in range(h):
		for ix in range(w):
			var weave = 0.92 if ((ix + iy) % 2 == 0) else 1.06
			var grime = 0.78 if iy > h - 6 else 1.0
			var n = rng.randf_range(0.86, 1.12)
			var f = weave * grime * n
			img.set_pixel(ix, iy, Color(clampf(base_col.r * f, 0, 1), clampf(base_col.g * f, 0, 1), clampf(base_col.b * f, 0, 1)))
	return img

static func _make_cracked_plate_img(w: int, h: int, base_col: Color, crack_col: Color, seed_val: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_val
	for iy in range(h):
		for ix in range(w):
			var n = rng.randf_range(-0.07, 0.06)
			var edge = (ix <= 1 or iy <= 1 or ix >= w - 2 or iy >= h - 2)
			var c = crack_col if edge else Color(clampf(base_col.r + n, 0, 1), clampf(base_col.g + n, 0, 1), clampf(base_col.b + n, 0, 1))
			img.set_pixel(ix, iy, c)
	# Grietas y rayones de batalla
	for _k in range(5):
		var px = rng.randi_range(3, w - 4)
		var py = rng.randi_range(3, h - 4)
		for _step in range(rng.randi_range(6, 13)):
			if px >= 0 and px < w and py >= 0 and py < h:
				img.set_pixel(px, py, crack_col)
			px += rng.randi_range(-1, 1)
			py += rng.randi_range(0, 1)
	return img

static func _make_feathers_img(w: int, h: int, seed_val: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_val
	for iy in range(h):
		for ix in range(w):
			var rib = ((ix % 6) == 0)
			var tip_darken = float(iy) / float(h)
			var n = rng.randf_range(-0.05, 0.04)
			var base = Color(0.94, 0.90, 0.82).lerp(Color(0.56, 0.48, 0.40), tip_darken * 0.55)
			if rib:
				base = base.darkened(0.28)
			img.set_pixel(ix, iy, Color(clampf(base.r + n, 0, 1), clampf(base.g + n, 0, 1), clampf(base.b + n, 0, 1)))
	return img

static func _make_rust_iron_img(w: int, h: int, seed_val: int) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_val
	for iy in range(h):
		for ix in range(w):
			var n = rng.randf()
			var c = Color(0.24, 0.25, 0.30).lerp(Color(0.14, 0.14, 0.18), n * 0.6)
			if n > 0.82:
				c = c.lerp(Color(0.42, 0.22, 0.12), 0.62) # manchas de óxido
			img.set_pixel(ix, iy, c)
	return img

static func _make_ps2_vignette_img(w: int, h: int) -> Image:
	# Textura pre-horneada de viñeta + dithering Bayer 4x4 (0 coste de shader!)
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var m = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
	for iy in range(h):
		for ix in range(w):
			var u = (float(ix) / float(w)) - 0.5
			var v = (float(iy) / float(h)) - 0.5
			var dist = Vector2(u * 1.12, v * 1.06).length()
			var vig = clampf((dist - 0.30) / 0.58, 0.0, 1.0)
			vig = vig * vig * 0.42
			var b = float(m[(ix % 4) + (iy % 4) * 4]) / 16.0
			var grain = 0.028 if (b > 0.68 and vig > 0.04) else 0.0
			img.set_pixel(ix, iy, Color(0.03, 0.02, 0.06, clampf(vig + grain, 0.0, 0.65)))
	return img

# ==============================================================================
# TEXTURAS PIXEL ART 16×16 (ESTILO MINECRAFT DARK FANTASY)
# Ruido por bloques de 4×4 / 2×2 px + detalle fino: paletas de 4-6 tonos.
# ==============================================================================

static func _pixel_hash(ix: int, iy: int, seed_val: int) -> float:
	var h: int = int(ix) * 374761393 + int(iy) * 668265263 + int(seed_val) * 1274126177
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFF) / 65535.0

static func _make_pixel_noise_img(w: int, h: int, base_col: Color, dark_col: Color, light_col: Color, seed_val: int, dark_amt: float, light_amt: float, hi_amt: float, vertical_fade: bool = false) -> Image:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for iy in range(h):
		var vfade = 1.0
		if vertical_fade:
			vfade = 0.86 + 0.14 * (1.0 - float(iy) / float(maxi(1, h - 1)))
		for ix in range(w):
			var c4 = _pixel_hash(ix >> 2, iy >> 2, seed_val + 7)
			var c2 = _pixel_hash(ix >> 1, iy >> 1, seed_val + 23)
			var fine = _pixel_hash(ix, iy, seed_val)
			var t = c4 * 0.50 + c2 * 0.28 + fine * 0.22
			var col: Color
			if t < 0.5:
				col = base_col.lerp(dark_col, clampf((0.5 - t) * 2.0 * dark_amt * 1.7, 0.0, 1.0))
			else:
				col = base_col.lerp(light_col, clampf((t - 0.5) * 2.0 * light_amt * 1.7, 0.0, 1.0))
			if hi_amt > 0.0 and c2 > 1.0 - hi_amt:
				col = col.lerp(light_col, 0.80).lightened(0.10)
			img.set_pixel(ix, iy, Color(clampf(col.r * vfade, 0.0, 1.0), clampf(col.g * vfade, 0.0, 1.0), clampf(col.b * vfade, 0.0, 1.0), 1.0))
	return img

static func _make_pixel_calico_img(w: int, h: int, seed_val: int) -> Image:
	# Gata calico: crema con bloque naranja arriba-izquierda y bloque negro arriba-derecha
	var img = _make_pixel_noise_img(w, h, Color(0.96, 0.92, 0.85), Color(0.80, 0.73, 0.64), Color(1.0, 0.98, 0.94), seed_val, 0.26, 0.22, 0.035)
	var orange = Color(0.93, 0.50, 0.16)
	var orange_d = Color(0.66, 0.30, 0.07)
	var orange_l = Color(1.0, 0.68, 0.30)
	var black = Color(0.11, 0.10, 0.13)
	var black_d = Color(0.045, 0.04, 0.06)
	var black_l = Color(0.20, 0.18, 0.24)
	for iy in range(h):
		var v = float(iy) / float(h)
		for ix in range(w):
			var u = float(ix) / float(w)
			var c2 = _pixel_hash(ix >> 1, iy >> 1, seed_val + 53)
			var c4 = _pixel_hash(ix >> 2, iy >> 2, seed_val + 61)
			var fine = _pixel_hash(ix, iy, seed_val + 41)
			var wob = (c4 - 0.5) * 0.14 + (fine - 0.5) * 0.06
			if u + wob < 0.36 and v + wob * 0.8 < 0.64:
				var o = orange.lerp(orange_d if c2 < 0.48 else orange_l, 0.25 + 0.5 * absf(c2 - 0.5) * 2.0)
				img.set_pixel(ix, iy, o)
			elif u - wob > 0.66 and v + wob * 0.8 < 0.54:
				var k = black.lerp(black_l if c2 > 0.42 else black_d, 0.45 + 0.35 * absf(c2 - 0.5) * 2.0)
				img.set_pixel(ix, iy, k)
	return img

static func _pixel_diamond_tone(t: float, hi: float, bright: float) -> Color:
	var deep  = Color(0.070, 0.275, 0.320)
	var dark  = Color(0.115, 0.415, 0.450)
	var base  = Color(0.165, 0.560, 0.575)
	var light = Color(0.330, 0.735, 0.725)
	var glint = Color(0.560, 0.900, 0.880)
	var white = Color(0.870, 0.985, 0.965)
	var c: Color
	if t < 0.26:
		c = deep.lerp(dark, t / 0.26)
	elif t < 0.56:
		c = dark.lerp(base, (t - 0.26) / 0.30)
	elif t < 0.84:
		c = base.lerp(light, (t - 0.56) / 0.28)
	else:
		c = light.lerp(glint, (t - 0.84) / 0.16)
	if hi > 0.935:
		c = glint.lerp(white, clampf((hi - 0.935) / 0.065, 0.0, 1.0))
	return Color(clampf(c.r * bright, 0.0, 1.0), clampf(c.g * bright, 0.0, 1.0), clampf(c.b * bright, 0.0, 1.0), 1.0)

static func _make_pixel_diamond_base(w: int, h: int, seed_val: int) -> Image:
	# Mosaico pixelado tipo diamante de Minecraft: celdas 2x2 de tono variado,
	# grupos de cristales claros con nucleo brillante y vetas oscuras.
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for iy in range(h):
		for ix in range(w):
			var c2 = _pixel_hash(ix >> 1, iy >> 1, seed_val + 19)
			var fine = _pixel_hash(ix, iy, seed_val)
			var t = 0.24 + 0.34 * c2 + 0.10 * (fine - 0.5)
			img.set_pixel(ix, iy, _pixel_diamond_tone(clampf(t, 0.0, 1.0), 0.30, 1.0))
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_val * 7 + 13
	# Cristales claros
	for _k in range(5):
		var cx = rng.randi_range(0, 6) * 2
		var cy = rng.randi_range(0, 6) * 2
		var cw = rng.randi_range(1, 2) * 2
		var tone = rng.randf_range(0.68, 0.82)
		for dy in range(2):
			for dx in range(cw):
				var px = posmod(cx + dx, w)
				var py = posmod(cy + dy, h)
				var edge = (dx == 0 or dy == 0 or dx == cw - 1)
				var tt = clampf(tone - (0.11 if edge else 0.0) + 0.05 * (_pixel_hash(px, py, seed_val + 5) - 0.5), 0.0, 1.0)
				img.set_pixel(px, py, _pixel_diamond_tone(tt, 0.40, 1.0))
		var gx = posmod(cx + rng.randi_range(0, maxi(0, cw - 2)), w)
		var gy = posmod(cy + rng.randi_range(0, 1), h)
		img.set_pixel(gx, gy, _pixel_diamond_tone(0.92, 0.97, 1.0))
		if cw >= 4:
			img.set_pixel(posmod(gx + 1, w), gy, _pixel_diamond_tone(0.86, 0.93, 1.0))
	# Vetas oscuras
	for _k in range(4):
		var dx0 = rng.randi_range(0, 7) * 2
		var dy0 = rng.randi_range(0, 7) * 2 + 1
		var horiz = rng.randf() < 0.5
		var seg_len = rng.randi_range(1, 2)
		for s in range(seg_len):
			var px = posmod(dx0 + (s * 2 if horiz else 0), w)
			var py = posmod(dy0 + (0 if horiz else s * 2), h)
			img.set_pixel(px, py, _pixel_diamond_tone(0.13, 0.20, 1.0))
			img.set_pixel(posmod(px + 1, w), py, _pixel_diamond_tone(0.17, 0.20, 1.0))
	# Sombreado vertical suave (arriba mas claro)
	for iy in range(h):
		var f = 1.05 - 0.14 * (float(iy) / float(maxi(1, h - 1)))
		for ix in range(w):
			var c = img.get_pixel(ix, iy)
			img.set_pixel(ix, iy, Color(clampf(c.r * f, 0.0, 1.0), clampf(c.g * f, 0.0, 1.0), clampf(c.b * f, 0.0, 1.0), 1.0))
	return img

static func _make_pixel_diamond_img(w: int, h: int, seed_val: int, boots: bool) -> Image:
	var img = _make_pixel_diamond_base(w, h, seed_val)
	if boots:
		# Suela oscura (2 filas inferiores)
		for ix in range(w):
			for iy in range(h - 2, h):
				var f = 0.85 + 0.3 * _pixel_hash(ix, iy, seed_val + 71)
				img.set_pixel(ix, iy, Color(0.050 * f, 0.205 * f, 0.235 * f, 1.0))
		# Borde superior ligeramente mas claro (sin banda blanca)
		for ix in range(w):
			for iy in range(0, 2):
				var c = img.get_pixel(ix, iy)
				img.set_pixel(ix, iy, c.lerp(Color(0.62, 0.90, 0.87), 0.16))
	return img

static func _make_pixel_diamond_variant(w: int, h: int, seed_val: int, t_bias: float, hi_bias: float) -> Image:
	# Variante clara (t_bias>0) u oscura (t_bias<0) del mosaico de diamante
	var img = _make_pixel_diamond_base(w, h, seed_val)
	for iy in range(h):
		for ix in range(w):
			var c = img.get_pixel(ix, iy)
			if t_bias >= 0.0:
				var k = clampf((t_bias + hi_bias * 0.35) * c.g * 2.4, 0.0, 0.62)
				c = c.lerp(Color(0.58, 0.93, 0.90), k)
			else:
				c = Color(c.r * (1.0 + t_bias * 1.5), c.g * (1.0 + t_bias * 1.1), c.b * (1.0 + t_bias * 1.05), 1.0)
			img.set_pixel(ix, iy, Color(clampf(c.r, 0.0, 1.0), clampf(c.g, 0.0, 1.0), clampf(c.b, 0.0, 1.0), 1.0))
	return img

static func _make_pixel_spotted_img(w: int, h: int, base_col: Color, dark_col: Color, light_col: Color, spot_col: Color, seed_val: int) -> Image:
	var img = _make_pixel_noise_img(w, h, base_col, dark_col, light_col, seed_val, 0.30, 0.20, 0.035)
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_val + 17
	for _s in range(5):
		var cx = rng.randi_range(0, (w >> 1) - 1) * 2
		var cy = rng.randi_range(0, (h >> 1) - 1) * 2
		var sw = rng.randi_range(2, 3) * 2
		var sh = rng.randi_range(2, 3) * 2
		var notch_x = rng.randi_range(0, 1) * 2
		var notch_y = rng.randi_range(0, 1) * 2
		for dy in range(sh):
			for dx in range(sw):
				if dx >= notch_x and dy >= notch_y and (dx - notch_x) < 2 and (dy - notch_y) < 2 and rng.randf() < 0.75:
					continue
				var px = posmod(cx + dx, w)
				var py = posmod(cy + dy, h)
				var f = rng.randf_range(0.85, 1.15)
				img.set_pixel(px, py, Color(clampf(spot_col.r * f, 0, 1), clampf(spot_col.g * f, 0, 1), clampf(spot_col.b * f, 0, 1), 1.0))
	return img

static func _make_pixel_boss_armor_img(w: int, h: int, seed_val: int) -> Image:
	# Armadura sagrada del jefe: marfil/oro con remaches y grietas pixeladas
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var ivory = Color(0.88, 0.83, 0.73)
	var ivory_d = Color(0.60, 0.53, 0.43)
	var ivory_l = Color(0.98, 0.95, 0.86)
	var gold = Color(0.90, 0.72, 0.32)
	var gold_d = Color(0.56, 0.40, 0.14)
	var crack = Color(0.24, 0.17, 0.12)
	for iy in range(h):
		var v = float(iy) / float(h)
		for ix in range(w):
			var c4 = _pixel_hash(ix >> 2, iy >> 2, seed_val + 3)
			var c2 = _pixel_hash(ix >> 1, iy >> 1, seed_val + 11)
			var fine = _pixel_hash(ix, iy, seed_val)
			var col = ivory.lerp(ivory_d, clampf((c4 - 0.45) * 1.6, 0.0, 1.0)).lerp(ivory_l, clampf((c2 - 0.62) * 2.0, 0.0, 1.0))
			# Cenefa dorada arriba y abajo
			if iy < 2 or iy >= h - 2:
				col = gold.lerp(gold_d, 0.25 + 0.5 * c2 if c2 < 0.5 else 0.0)
			# Remaches
			if (ix == 2 or ix == w - 3) and (iy == 4 or iy == h - 5):
				col = gold
			col = col.lerp(ivory_d, clampf((v - 0.7) * 0.5, 0.0, 0.2))
			if fine > 0.96:
				col = col.darkened(0.10)
			img.set_pixel(ix, iy, col)
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_val + 29
	for _k in range(3):
		var px = rng.randi_range(3, w - 4)
		var py = rng.randi_range(3, h - 5)
		for _step in range(rng.randi_range(5, 9)):
			if px >= 0 and px < w and py >= 0 and py < h:
				img.set_pixel(px, py, crack)
			px += rng.randi_range(-1, 1)
			py += 1
	return img

static func _make_pixel_boss_wing_img(w: int, h: int, seed_val: int) -> Image:
	# Plumas pixeladas: filas de 4 px con raquis y puntas oscuras
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var base = Color(0.95, 0.92, 0.85)
	var shade = Color(0.64, 0.57, 0.48)
	var tip = Color(0.38, 0.32, 0.28)
	var gold = Color(0.86, 0.68, 0.30)
	for iy in range(h):
		for ix in range(w):
			var row = iy >> 2
			var _col_in_row = ix >> 2
			var seam = (iy & 3) == 3
			var rib = ((ix + (row & 1) * 2) & 3) == 0
			var c2 = _pixel_hash(ix >> 1, iy >> 1, seed_val + 17)
			var fine = _pixel_hash(ix, iy, seed_val)
			var t = float(iy) / float(h)
			var col = base.lerp(shade, clampf(t * 0.9 + (c2 - 0.5) * 0.5, 0.0, 1.0))
			if seam or rib:
				col = col.lerp(tip, 0.42)
			if fine > 0.95:
				col = col.lightened(0.12)
			if iy >= h - 2:
				col = gold.lerp(tip, 0.25 + 0.3 * c2)
			if iy < 2:
				col = gold.lerp(base, 0.35)
			img.set_pixel(ix, iy, col)
	return img
