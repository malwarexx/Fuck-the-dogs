extends Node3D
# Cielo de la sala de inicio: estrellas fugaces, nebulosas, montañas lejanas,
# una luna creciente sonriente con mariposas y su rayo de luz.

# hacia dónde está la luna (al frente al empezar y un poco arriba)
const MOON_DIR := Vector3(0.0, 0.29, -0.957)
const MOON_DIST := 120.0

static var _moon_tex: ImageTexture = null
static var _fly_tex: ImageTexture = null
static var _sky_shader: Shader = null

var _far: Node3D            # sigue a la cámara: así se ve infinitamente lejos
var _flies: Array[Sprite3D] = []
var _time := 0.0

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
// capa de estrellas alargadas, como trazos girando en el cielo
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
	// montañas, pinos y un castillo en el horizonte
	float a = az * 6.28318;
	float ridge = 0.075 + 0.035 * sin(a * 5.0) + 0.022 * sin(a * 13.0 + 1.7) + 0.012 * sin(a * 29.0);
	if (el < ridge) col = vec3(0.035, 0.055, 0.17);
	float tree = 0.045 + 0.012 * sin(a * 7.0) + abs(fract(az * 150.0) - 0.5) * -0.05 * (0.5 + h(vec2(floor(az * 150.0), 1.0))) + 0.025;
	if (el < tree) col = vec3(0.012, 0.02, 0.065);
	float cx = (az - 0.585) * 110.0;
	if (abs(cx) < 4.0) {
		float k = floor(cx + 4.0);
		float top = 0.13 + h(vec2(k, 5.0)) * 0.09 + step(0.5, fract(cx * 3.0)) * 0.006;
		if (el < top) {
			col = vec3(0.02, 0.028, 0.085);
			vec2 w = vec2(fract(cx * 2.0), fract(el * 90.0));
			if (el > 0.07 && h(floor(vec2(cx * 2.0, el * 90.0))) > 0.86 && w.x > 0.35 && w.x < 0.65 && w.y > 0.25 && w.y < 0.8)
				col = vec3(1.0, 0.72, 0.30);
		}
	}
	if (el < 0.0) col = vec3(0.012, 0.018, 0.05);
	ALBEDO = col;
}
"""

# Luna creciente con ojos ámbar y sonrisa de dientes brillantes
static func _moon() -> ImageTexture:
	if _moon_tex != null:
		return _moon_tex
	var n := 160
	var img := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	var rocks := FastNoiseLite.new()
	rocks.frequency = 0.045
	rocks.seed = 8
	for y in n:
		for x in n:
			var p := Vector2(x, y) / float(n) * 2.0 - Vector2.ONE
			var r := p.length()
			var bite := (p - Vector2(0.62, -0.58)).length()   # recorte del creciente
			if r > 0.96 or bite < 0.62:
				continue
			var v := rocks.get_noise_2d(x, y) * 0.5 + rng.randf_range(-0.10, 0.10)
			var c := Color(0.27, 0.22, 0.52).lerp(Color(0.55, 0.50, 0.95), clampf(0.45 + v * 1.6, 0.0, 1.0))
			c = c.darkened(clampf(r * r * 0.45 - 0.1, 0.0, 0.5))
			if r > 0.91 or bite < 0.66:
				c = Color(0.75, 0.78, 1.0)
			# ojos
			for side in [-1.0, 1.0]:
				var e: Vector2 = p - Vector2(-0.14 + side * 0.33, -0.17 + side * 0.02)
				e = e.rotated(-side * 0.22)
				var almond := Vector2(e.x / 0.21, e.y / 0.11).length()
				if almond < 1.35:
					c = Color(0.06, 0.03, 0.14)
				if almond < 1.0:
					c = Color(1.0, 0.62, 0.12).lerp(Color(1.0, 0.92, 0.45), 1.0 - almond)
					if absf(e.x) < 0.022 or (e - Vector2(-0.07, -0.04)).length() < 0.025:
						c = Color(0.12, 0.04, 0.02) if absf(e.x) < 0.022 else Color.WHITE
			# nariz
			if Vector2((p.x + 0.12) / 0.07, (p.y - 0.06) / 0.11).length() < 1.0:
				c = Color(0.12, 0.08, 0.26)
			# sonrisa: entre dos curvas
			var mx := (p.x + 0.12) / 0.62
			if absf(mx) < 1.0:
				var upper := 0.22 - mx * mx * 0.04 - pow(absf(mx), 4.0) * 0.06
				var lower := 0.52 - mx * mx * 0.40
				if p.y > upper - 0.03 and p.y < lower + 0.03:
					c = Color(0.05, 0.02, 0.12)
				if p.y > upper and p.y < lower:
					var mid := (upper + lower) * 0.5
					var gap := fposmod(p.x * 11.5, 1.0) < 0.14 or absf(p.y - mid) < 0.014
					c = Color(0.20, 0.16, 0.42) if gap else Color(0.82, 0.88, 1.0)
			img.set_pixel(x, y, c)
	_moon_tex = ImageTexture.create_from_image(img)
	return _moon_tex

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
	# los sprites usan niebla por defecto y se apagarían con la distancia
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.albedo_texture = tex
	m.disable_fog = true
	s.material_override = m
	return s

func _additive(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.disable_fog = true
	m.albedo_color = color
	return m

func _ready() -> void:
	_far = Node3D.new()
	add_child(_far)
	if _sky_shader == null:
		_sky_shader = Shader.new()
		_sky_shader.code = SKY
	var sphere := SphereMesh.new()
	sphere.radius = 150.0
	sphere.height = 300.0
	sphere.radial_segments = 24
	sphere.rings = 16
	var dome := MeshInstance3D.new()
	dome.mesh = sphere
	var sm := ShaderMaterial.new()
	sm.shader = _sky_shader
	dome.material_override = sm
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_far.add_child(dome)

	var at := MOON_DIR.normalized() * MOON_DIST
	_sprite(_moon(), 38.0, at, _far)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 26:
		var ang := rng.randf() * TAU
		var off := Vector3(cos(ang), sin(ang), 0) * rng.randf_range(15.0, 30.0)
		var fly := _sprite(_butterfly(), rng.randf_range(1.4, 3.2), at * 0.97 + off, _far)
		fly.set_meta("home", fly.position)
		_flies.append(fly)

	# rayo de luz que baja desde la luna hasta el patio
	var ground := Vector3(0, 0, -3.0)
	var top := ground + MOON_DIR.normalized() * 75.0
	for layer in [[2.6, 9.0, 0.085], [1.4, 4.5, 0.12]]:
		var cone := CylinderMesh.new()
		cone.bottom_radius = layer[0]
		cone.top_radius = layer[1]
		cone.height = ground.distance_to(top)
		cone.radial_segments = 14
		cone.rings = 1
		cone.cap_top = false
		cone.cap_bottom = false
		var beam := MeshInstance3D.new()
		beam.mesh = cone
		beam.material_override = _additive(Color(0.55, 0.65, 1.0, layer[2]))
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var y := (top - ground).normalized()
		beam.transform = Transform3D(Basis(Vector3.RIGHT, y, Vector3.RIGHT.cross(y)), (ground + top) * 0.5)
		add_child(beam)
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.60, 0.70, 1.0, 0.55), Color(0.60, 0.70, 1.0, 0.0)])
	var spot := GradientTexture2D.new()
	spot.gradient = grad
	spot.fill = GradientTexture2D.FILL_RADIAL
	spot.fill_from = Vector2(0.5, 0.5)
	spot.fill_to = Vector2(1.0, 0.5)
	var plane := PlaneMesh.new()
	plane.size = Vector2(11.0, 11.0)
	var pool := MeshInstance3D.new()
	pool.mesh = plane
	var pm := _additive(Color.WHITE)
	pm.albedo_texture = spot
	pool.material_override = pm
	pool.position = ground + Vector3(0, 0.08, 0)
	add_child(pool)
	_process(0.0)

func _process(delta: float) -> void:
	_time += delta
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		_far.global_position = cam.global_position
	for i in _flies.size():
		var home: Vector3 = _flies[i].get_meta("home")
		_flies[i].position = home + Vector3(sin(_time * 0.7 + i), cos(_time * 0.9 + i * 2.0), 0) * 1.6
		_flies[i].scale.x = 0.55 + 0.45 * absf(sin(_time * 6.0 + i))
