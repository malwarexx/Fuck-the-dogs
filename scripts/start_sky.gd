extends Node3D
# Cielo nocturno: estrellas alargadas, nebulosas, montañas, castillo sombrío,
# luna creciente 3D gigante con cráteres y expresiones vivas, mariposas y rayo lunar alineado.

const MOON_DIR := Vector3(-0.10, 0.44, -0.892)
const MOON_DIST := 186.0
const MOON_RADIUS := 38.0   # luna 3D gigante, completamente por encima de muros y separada del castillo
const BEAM_GROUND := Vector3(0.0, 0.0, -1.5)
const BITE_CENTER := Vector2(0.76, -0.72)
const BITE_RADIUS := 0.56

const EXPRESSIONS: Array[String] = ["grin", "blink", "wink", "glare", "laugh", "look_left", "look_right"]

static var _moon_albedo_tex: ImageTexture = null
static var _moon_rim_tex: ImageTexture = null
static var _moon_face_tex: Dictionary = {}
static var _moon_mesh: ArrayMesh = null
static var _moon_face_mesh: ArrayMesh = null
static var _fly_tex: ImageTexture = null
static var _beam_tex: GradientTexture2D = null
static var _sky_shader: Shader = null

var show_beam: bool = true
var _far: Node3D = null
var _moon_node: Node3D = null
var _face_mat: StandardMaterial3D = null
var _beams: Array[Dictionary] = []
var _flies: Array[Sprite3D] = []
var _time: float = 0.0
var _expr_timer: float = 3.2
var _current_expr: String = "grin"
var _is_blinking: bool = false

const SKY := """
shader_type spatial;
render_mode unshaded, cull_front, fog_disabled, depth_draw_never;
varying vec3 dir;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + 1.0), f.x), f.y);
}
float fbm(vec2 p) {
	float v = 0.0, a = 0.5;
	for (int i = 0; i < 4; i++) { v += a * noise(p); p *= 2.1; a *= 0.5; }
	return v;
}
float streaks(vec2 uv, vec2 cells, float amount, float len) {
	vec2 g = uv * cells;
	vec2 id = floor(g), f = fract(g) - 0.5;
	id.x = mod(id.x, cells.x);
	if (h(id) > amount) return 0.0;
	f -= vec2(h(id + 3.1) - 0.5, h(id + 7.7) - 0.5) * 0.5;
	float d = length(vec2(f.x / len, f.y * 3.2));
	float tw = 0.7 + 0.3 * sin(TIME * (1.0 + h(id) * 30.0) + h(id + 1.0) * 6.28);
	return smoothstep(0.30, 0.02, d) * tw;
}
void vertex() { dir = VERTEX; }
void fragment() {
	vec3 d = normalize(dir);
	float az = atan(d.x, -d.z) / 6.28318 + 0.5;
	float el = asin(clamp(d.y, -1.0, 1.0));
	vec3 col = mix(vec3(0.10, 0.17, 0.46), vec3(0.015, 0.02, 0.11), smoothstep(0.0, 0.9, el));
	vec2 p = d.xz / (d.y + 0.35) * 2.2;
	float c = fbm(p + vec2(TIME * 0.012, 0.0));
	col += vec3(0.16, 0.30, 0.80) * smoothstep(0.42, 0.80, c);
	col += vec3(0.55, 0.62, 1.00) * smoothstep(0.62, 0.92, fbm(p * 2.3 - c));
	float slant = sin(az * 6.28318) * 0.05;
	vec2 uv = vec2(az + TIME * 0.0025, el + slant);
	float s = streaks(uv, vec2(70.0, 34.0), 0.22, 1.5) + streaks(uv * vec2(1.0, 1.03), vec2(190.0, 90.0), 0.16, 1.1) * 0.7;
	s += streaks(uv + 0.37, vec2(34.0, 17.0), 0.13, 1.3) * 1.3;
	col += vec3(0.86, 0.92, 1.0) * s * smoothstep(0.0, 0.08, el);
	float a = az * 6.28318;
	float ridge = 0.075 + 0.035 * sin(a * 5.0) + 0.022 * sin(a * 13.0 + 1.7) + 0.012 * sin(a * 29.0);
	if (el < ridge) col = vec3(0.035, 0.055, 0.17);
	float tree = 0.045 + 0.012 * sin(a * 7.0) + abs(fract(az * 150.0) - 0.5) * -0.05 * (0.5 + h(vec2(floor(az * 150.0), 1.0))) + 0.025;
	if (el < tree) col = vec3(0.012, 0.02, 0.065);
	if (el < 0.0) col = vec3(0.012, 0.018, 0.05);
	ALBEDO = col;
}
"""

# Textura lunar mejorada 320x320: mares, cráteres con borde iluminado, polvo cósmico y halo
static func _build_moon_texture() -> ImageTexture:
	if _moon_albedo_tex != null:
		return _moon_albedo_tex
	var n := 320
	var img := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	var n_big := FastNoiseLite.new(); n_big.seed = 8; n_big.frequency = 0.018; n_big.fractal_octaves = 4
	var n_fine := FastNoiseLite.new(); n_fine.seed = 21; n_fine.frequency = 0.085; n_fine.fractal_octaves = 3

	var craters: Array = []
	for i in 26:
		craters.append({
			"c": Vector2(rng.randf_range(-0.82, 0.72), rng.randf_range(-0.82, 0.82)),
			"r": rng.randf_range(0.06, 0.22),
			"d": rng.randf_range(0.28, 0.58),
		})

	for y in n:
		for x in n:
			var p := Vector2(x, y) / float(n) * 2.0 - Vector2.ONE
			var r := p.length()
			var base := Color(0.30, 0.25, 0.56)
			var light_c := Color(0.70, 0.66, 0.98)
			var maria_c := Color(0.16, 0.13, 0.34)
			var f := clampf(0.48 + n_big.get_noise_2d(x, y) * 0.85, 0.0, 1.0)
			var grain := n_fine.get_noise_2d(x, y) * 0.12
			var col := base.lerp(light_c, f)
			# Mares oscuros
			if f < 0.36:
				col = col.lerp(maria_c, (0.36 - f) * 2.1)
			# Cráteres reales con cavidad oscura y borde iluminado arriba-izquierda
			for cr in craters:
				var diff: Vector2 = p - cr["c"]
				var dist := diff.length()
				var rad: float = cr["r"]
				if dist < rad * 1.25:
					var u := dist / rad
					if u < 0.82:
						var depth := (1.0 - u / 0.82) * float(cr["d"])
						col = col.darkened(depth * 0.52)
					elif u < 1.15:
						var rim := sin((u - 0.82) / 0.33 * PI)
						var lit := clampf(0.45 + diff.normalized().dot(Vector2(-0.6, -0.7)) * 0.55, 0.0, 1.0)
						col = col.lerp(Color(0.88, 0.90, 1.0), rim * lit * 0.42)
			# Sombreado esférico + borde plateado luminoso
			col = col.darkened(clampf(r * r * 0.42 - 0.08, 0.0, 0.48))
			if r > 0.88:
				col = col.lerp(Color(0.82, 0.86, 1.0), clampf((r - 0.88) / 0.12, 0.0, 1.0))
			col = Color(clampf(col.r + grain, 0.0, 1.0), clampf(col.g + grain, 0.0, 1.0), clampf(col.b + grain, 0.0, 1.0), 1.0)
			img.set_pixel(x, y, col)
	_moon_albedo_tex = ImageTexture.create_from_image(img)
	return _moon_albedo_tex

# Pre-hornea las expresiones de la cara de la luna (0 coste de CPU durante la partida)
static func _build_face_texture(expr: String) -> ImageTexture:
	if _moon_face_tex.has(expr):
		return _moon_face_tex[expr]
	var n := 256
	var img := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var look_off := Vector2.ZERO
	if expr == "look_left":
		look_off = Vector2(-0.08, 0.0)
	elif expr == "look_right":
		look_off = Vector2(0.08, 0.0)

	for y in n:
		for x in n:
			var p := Vector2(x, y) / float(n) * 2.0 - Vector2.ONE
			if p.length() > 0.95 or (p - BITE_CENTER).length() < BITE_RADIUS + 0.02:
				continue
			var alpha := 0.0
			var c := Color(0, 0, 0, 0)

			# Ojos felinos ámbar centrados en la zona llena para que NUNCA se corten
			for side in [-1.0, 1.0]:
				var e: Vector2 = p - Vector2(-0.22 + side * 0.24, -0.06 + side * 0.04)
				e = e.rotated(-side * 0.18)
				var is_closed: bool = (expr == "blink") or (expr == "wink" and side > 0.0)
				if is_closed:
					var curve := -0.02 + e.x * e.x * 1.6
					if absf(e.x) < 0.175 and absf(e.y - curve) < 0.032:
						c = Color(0.05, 0.02, 0.12)
						alpha = 1.0
				elif expr == "laugh":
					var curve := -0.045 + e.x * e.x * 2.3
					if absf(e.x) < 0.17 and absf(e.y + curve) < 0.038:
						c = Color(1.0, 0.82, 0.28)
						alpha = 1.0
				else:
					var h_rad := 0.060 if expr == "glare" else 0.098
					var almond := Vector2(e.x / 0.172, e.y / h_rad).length()
					if almond < 1.36:
						c = Color(0.05, 0.02, 0.13)
						alpha = 1.0
					if almond < 1.0:
						c = Color(1.0, 0.58, 0.10).lerp(Color(1.0, 0.95, 0.48), 1.0 - almond)
						var ep := e - look_off * 0.75
						var slit_w := 0.014 if expr == "glare" else 0.022
						if absf(ep.x) < slit_w:
							c = Color(0.10, 0.03, 0.02)
						elif (ep - Vector2(-0.052, -0.028)).length() < 0.024:
							c = Color(1.0, 1.0, 0.95)
						alpha = 1.0

			# Nariz oscura pequeña
			if Vector2((p.x + 0.18) / 0.062, (p.y - 0.12) / 0.092).length() < 1.0:
				c = Color(0.08, 0.05, 0.20)
				alpha = 1.0

			# Sonrisa dinámica según expresión
			var m_scale := 0.62 if expr == "laugh" else (0.58 if expr == "wink" else 0.54)
			var mx := (p.x + 0.16) / m_scale
			if absf(mx) < 1.0:
				var upper := 0.28 if expr == "laugh" else (0.32 if expr == "glare" else 0.30)
				upper -= mx * mx * 0.04 + pow(absf(mx), 4.0) * 0.05
				var lower := (0.64 if expr == "laugh" else (0.49 if expr == "glare" else 0.58)) - mx * mx * 0.36
				if expr == "wink":
					lower += mx * 0.035
				if p.y > upper - 0.030 and p.y < lower + 0.030:
					c = Color(0.04, 0.02, 0.11)
					alpha = 1.0
				if p.y > upper and p.y < lower:
					var mid := (upper + lower) * 0.5
					var gap := fposmod(p.x * 12.0, 1.0) < 0.14 or absf(p.y - mid) < 0.015
					c = Color(0.18, 0.14, 0.38) if gap else Color(0.86, 0.91, 1.0)
					alpha = 1.0

			if alpha > 0.0:
				img.set_pixel(x, y, Color(c.r, c.g, c.b, alpha))
	var tex := ImageTexture.create_from_image(img)
	_moon_face_tex[expr] = tex
	return tex

# Genera la malla 3D real de la luna creciente (esfera gruesa biselada con cara frontal curvada)
static func _build_moon_3d_meshes() -> void:
	if _moon_mesh != null:
		return
	var st_body := SurfaceTool.new()
	st_body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_face := SurfaceTool.new()
	st_face.begin(Mesh.PRIMITIVE_TRIANGLES)

	var grid := 24
	var depth := 0.36
	var pts: Array = []
	var inside: Array = []

	for j in range(grid + 1):
		var row_p: Array = []
		var row_in: Array = []
		var v := lerpf(-1.0, 1.0, float(j) / float(grid))
		for i in range(grid + 1):
			var u := lerpf(-1.0, 1.0, float(i) / float(grid))
			var p := Vector2(u, v)
			var r := p.length()
			var bite := (p - BITE_CENTER).length()
			var ok := r <= 0.96 and bite >= BITE_RADIUS
			# Abombamiento 3D suave hacia el frente y atrás
			var edge_r := clampf(1.0 - r * r, 0.0, 1.0)
			var edge_b := clampf((bite - BITE_RADIUS) / 0.38, 0.0, 1.0)
			var bulge := sqrt(edge_r) * (0.28 + 0.72 * sqrt(edge_b)) * depth
			row_p.append(Vector3(u, -v, bulge))
			row_in.append(ok)
		pts.append(row_p)
		inside.append(row_in)

	var add_quad := func(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, ud: Vector2, n: Vector3):
		st.set_normal(n); st.set_uv(ua); st.add_vertex(a)
		st.set_normal(n); st.set_uv(ub); st.add_vertex(b)
		st.set_normal(n); st.set_uv(uc); st.add_vertex(c)
		st.set_normal(n); st.set_uv(ua); st.add_vertex(a)
		st.set_normal(n); st.set_uv(uc); st.add_vertex(c)
		st.set_normal(n); st.set_uv(ud); st.add_vertex(d)

	for j in range(grid):
		for i in range(grid):
			var ok00: bool = inside[j][i]
			var ok10: bool = inside[j][i + 1]
			var ok11: bool = inside[j + 1][i + 1]
			var ok01: bool = inside[j + 1][i]
			if not (ok00 and ok10 and ok11 and ok01):
				continue
			var p00: Vector3 = pts[j][i]
			var p10: Vector3 = pts[j][i + 1]
			var p11: Vector3 = pts[j + 1][i + 1]
			var p01: Vector3 = pts[j + 1][i]
			var uv00 := Vector2(float(i) / grid, float(j) / grid)
			var uv10 := Vector2(float(i + 1) / grid, float(j) / grid)
			var uv11 := Vector2(float(i + 1) / grid, float(j + 1) / grid)
			var uv01 := Vector2(float(i) / grid, float(j + 1) / grid)
			var n_f := ((p10 - p00).cross(p01 - p00)).normalized()
			if n_f.z < 0.0: n_f = -n_f
			# Cara frontal 3D de la luna
			add_quad.call(st_body, p00, p01, p11, p10, uv00, uv01, uv11, uv10, n_f)
			# Capa facial ligeramente adelantada para evitar z-fighting
			var zf := Vector3(0, 0, 0.015)
			add_quad.call(st_face, p00 + zf, p01 + zf, p11 + zf, p10 + zf, uv00, uv01, uv11, uv10, n_f)
			# Espalda 3D (más profunda)
			var b00 := Vector3(p00.x, p00.y, -p00.z * 0.9)
			var b10 := Vector3(p10.x, p10.y, -p10.z * 0.9)
			var b11 := Vector3(p11.x, p11.y, -p11.z * 0.9)
			var b01 := Vector3(p01.x, p01.y, -p01.z * 0.9)
			add_quad.call(st_body, b00, b10, b11, b01, uv00, uv10, uv11, uv01, -n_f)

			# Paredes laterales de espesor cuando limita con el borde del creciente
			if i == 0 or not inside[j][i - 1]:
				add_quad.call(st_body, p00, b00, b01, p01, uv00, uv00, uv01, uv01, Vector3.LEFT)
			if i == grid - 1 or not inside[j][i + 1]:
				add_quad.call(st_body, p10, p11, b11, b10, uv10, uv11, uv11, uv10, Vector3.RIGHT)
			if j == 0 or not inside[j - 1][i]:
				add_quad.call(st_body, p00, p10, b10, b00, uv00, uv10, uv10, uv00, Vector3.UP)
			if j == grid - 1 or not inside[j + 1][i]:
				add_quad.call(st_body, p01, b01, b11, p11, uv01, uv01, uv11, uv11, Vector3.DOWN)

	_moon_mesh = st_body.commit()
	_moon_face_mesh = st_face.commit()

static func _butterfly() -> ImageTexture:
	if _fly_tex == null:
		var art := [
			"##.....##", "###...###", "####.####", ".###o###.", "..##o##..", ".###o###.", ".##.o.##.", ".#.....#.",
		]
		var img := Image.create_empty(9, art.size(), false, Image.FORMAT_RGBA8)
		for y in art.size():
			for x in 9:
				if art[y][x] != ".":
					img.set_pixel(x, y, Color.WHITE if art[y][x] == "o" else Color(0.62, 0.70, 1.0))
		_fly_tex = ImageTexture.create_from_image(img)
	return _fly_tex

static func _get_beam_tex() -> GradientTexture2D:
	if _beam_tex == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(0.66, 0.76, 1.0, 0.95), Color(0.54, 0.66, 1.0, 0.55), Color(0.45, 0.55, 1.0, 0.18)])
		g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		_beam_tex = GradientTexture2D.new()
		_beam_tex.gradient = g
		_beam_tex.fill_from = Vector2(0.5, 0.0)
		_beam_tex.fill_to = Vector2(0.5, 1.0)
		_beam_tex.width = 16
		_beam_tex.height = 64
	return _beam_tex

func _sprite(tex: Texture2D, size: float, pos: Vector3, parent: Node3D) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = tex
	s.pixel_size = size / tex.get_width()
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.position = pos
	parent.add_child(s)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.albedo_texture = tex
	m.disable_fog = true
	s.material_override = m
	return s

func _additive(color: Color, tex: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.disable_fog = true
	m.albedo_color = color
	if tex != null:
		m.albedo_texture = tex
	return m

func _ready() -> void:
	_far = Node3D.new()
	add_child(_far)
	if _sky_shader == null:
		_sky_shader = Shader.new()
		_sky_shader.code = SKY
	var sphere := SphereMesh.new()
	sphere.radius = 230.0
	sphere.height = 460.0
	sphere.radial_segments = 24
	sphere.rings = 16
	var dome := MeshInstance3D.new()
	dome.mesh = sphere
	var sm := ShaderMaterial.new()
	sm.shader = _sky_shader
	dome.material_override = sm
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_far.add_child(dome)

	# Castillo colosal en sombra más a la derecha para no rozar la luna
	_far.add_child(preload("res://scripts/castle.gd").make(Vector3(106.0, -14.0, -154.0), 2.35))

	# Luna creciente 3D gigante con textura de cráteres y rostro expresivo
	_build_moon_3d_meshes()
	for expr in EXPRESSIONS:
		_build_face_texture(expr)
	var at := MOON_DIR.normalized() * MOON_DIST
	_moon_node = Node3D.new()
	_moon_node.name = "Moon3D"
	_moon_node.position = at
	_moon_node.scale = Vector3.ONE * MOON_RADIUS
	_far.add_child(_moon_node)
	_moon_node.look_at_from_position(at, Vector3.ZERO, Vector3.UP)
	# Al usar look_at el frente -Z apunta al centro: giramos 180° para que la cara +Z mire al jugador
	_moon_node.rotate_y(PI)

	var body_mi := MeshInstance3D.new()
	body_mi.mesh = _moon_mesh
	var body_mat := StandardMaterial3D.new()
	body_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	body_mat.albedo_texture = _build_moon_texture()
	body_mat.disable_fog = true
	body_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	body_mi.material_override = body_mat
	body_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_moon_node.add_child(body_mi)

	var face_mi := MeshInstance3D.new()
	face_mi.mesh = _moon_face_mesh
	_face_mat = StandardMaterial3D.new()
	_face_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_face_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_face_mat.albedo_texture = _build_face_texture("grin")
	_face_mat.disable_fog = true
	_face_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	face_mi.material_override = _face_mat
	face_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_moon_node.add_child(face_mi)

	# Halo suave detrás de la luna 3D
	var halo_grad := Gradient.new()
	halo_grad.colors = PackedColorArray([Color(0.55, 0.58, 1.0, 0.34), Color(0.35, 0.42, 0.95, 0.0)])
	var halo_tex := GradientTexture2D.new()
	halo_tex.gradient = halo_grad
	halo_tex.fill = GradientTexture2D.FILL_RADIAL
	halo_tex.fill_from = Vector2(0.5, 0.5)
	halo_tex.fill_to = Vector2(1.0, 0.5)
	var halo_sp := Sprite3D.new()
	halo_sp.texture = halo_tex
	halo_sp.pixel_size = (MOON_RADIUS * 3.1) / 64.0
	halo_sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	halo_sp.material_override = _additive(Color.WHITE, halo_tex)
	halo_sp.position = at * 1.02
	_far.add_child(halo_sp)

	# Mariposas lunares orbitando
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 26:
		var ang := rng.randf() * TAU
		var off := Vector3(cos(ang), sin(ang), 0) * rng.randf_range(MOON_RADIUS * 0.85, MOON_RADIUS * 1.48)
		var fly := _sprite(_butterfly(), rng.randf_range(2.2, 4.8), at * 0.96 + off, _far)
		fly.set_meta("home", fly.position)
		_flies.append(fly)

	# Rayo de luz que nace DIRECTAMENTE de la luna 3D hacia el patio
	if not show_beam:
		_process(0.0)
		return
	var b_tex := _get_beam_tex()
	for layer in [[2.8, 19.0, 0.10], [1.4, 9.5, 0.15]]:
		var cone := CylinderMesh.new()
		cone.bottom_radius = layer[0]
		cone.top_radius = layer[1]
		cone.height = 1.0
		cone.radial_segments = 16
		cone.rings = 1
		cone.cap_top = false
		cone.cap_bottom = false
		var beam := MeshInstance3D.new()
		beam.mesh = cone
		var bm := _additive(Color(0.62, 0.72, 1.0, layer[2]), b_tex)
		beam.material_override = bm
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(beam)
		_beams.append({"node": beam, "mat": bm, "base_a": float(layer[2])})

	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.64, 0.74, 1.0, 0.58), Color(0.60, 0.70, 1.0, 0.0)])
	var spot := GradientTexture2D.new()
	spot.gradient = grad
	spot.fill = GradientTexture2D.FILL_RADIAL
	spot.fill_from = Vector2(0.5, 0.5)
	spot.fill_to = Vector2(1.0, 0.5)
	var plane := PlaneMesh.new()
	plane.size = Vector2(12.5, 12.5)
	var pool := MeshInstance3D.new()
	pool.mesh = plane
	var pm := _additive(Color.WHITE, spot)
	pool.material_override = pm
	pool.position = BEAM_GROUND + Vector3(0, 0.08, 0)
	add_child(pool)
	_process(0.0)

func set_expression(expr: String) -> void:
	if _face_mat != null and expr in EXPRESSIONS:
		_current_expr = expr
		_face_mat.albedo_texture = _build_face_texture(expr)

func _process(delta: float) -> void:
	_time += delta
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		_far.global_position = cam.global_position

	# Balanceo sutil de la luna 3D para sentir su volumen vivo
	if is_instance_valid(_moon_node):
		_moon_node.rotation.z = sin(_time * 0.45) * 0.055
		# Expresiones periódicas (parpadeos rápidos + gestos)
		_expr_timer -= delta
		if _expr_timer <= 0.0:
			if _is_blinking:
				_is_blinking = false
				set_expression("grin" if randf() < 0.45 else ["wink", "glare", "laugh", "look_left", "look_right"].pick_random())
				_expr_timer = randf_range(3.2, 5.8)
			elif _current_expr == "grin" and randf() < 0.45:
				_is_blinking = true
				set_expression("blink")
				_expr_timer = 0.22
			else:
				var pool := ["grin", "wink", "glare", "laugh", "look_left", "look_right"]
				pool.erase(_current_expr)
				set_expression(pool.pick_random())
				_expr_timer = randf_range(2.6, 5.2)

	# Alinear siempre el rayo lunar desde la posición real de la luna 3D hasta el suelo del patio
	if not _beams.is_empty() and is_instance_valid(_moon_node):
		var top: Vector3 = _moon_node.global_position
		var axis: Vector3 = top - BEAM_GROUND
		var dist: float = maxf(1.0, axis.length())
		var y: Vector3 = axis / dist
		var ref := Vector3.RIGHT if absf(y.dot(Vector3.RIGHT)) < 0.9 else Vector3.FORWARD
		var x: Vector3 = y.cross(ref).normalized()
		var z: Vector3 = x.cross(y).normalized()
		var mid: Vector3 = (BEAM_GROUND + top) * 0.5
		for bi in _beams.size():
			var b: Dictionary = _beams[bi]
			var node: MeshInstance3D = b["node"]
			node.global_transform = Transform3D(Basis(x, y * dist, z), mid)
			var mat: StandardMaterial3D = b["mat"]
			mat.albedo_color.a = float(b["base_a"]) * (0.90 + sin(_time * 1.9 + bi) * 0.14)

	for i in _flies.size():
		var home: Vector3 = _flies[i].get_meta("home")
		_flies[i].position = home + Vector3(sin(_time * 0.7 + i), cos(_time * 0.9 + i * 2.0), 0) * 2.4
		_flies[i].scale.x = 0.55 + 0.45 * absf(sin(_time * 6.0 + i))
