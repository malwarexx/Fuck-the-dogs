extends RefCounted
# Partículas pixel por personaje. Emisores reciclados: nada se crea en pleno combate.

const PER_THEME := 8
const THEMES := {
	"cat": {"rows": ["...XXXX", "...X..X", "...X..X", ".XXX..X", "XXXX.XX", ".XX.XXX"], "a": Color(1.0, 0.30, 0.35), "b": Color(0.45, 0.95, 1.0), "gravity": 1.5},
	"pelu": {"rows": [".X...X.", "XXX.XXX", ".X...X.", "..XXX..", ".XXXXX.", ".XX.XX."], "a": Color(1.0, 0.50, 0.75), "b": Color(1.0, 0.88, 0.60), "gravity": -2.0},
	"negro": {"rows": ["...X...", "..XX...", ".XXXX..", ".XXXXX.", "XXX.XXX", ".XXXXX."], "a": Color(0.20, 1.0, 0.40), "b": Color(0.75, 1.0, 0.50), "gravity": 2.5},
	"diamond": {"rows": ["...X...", "..XXX..", ".XX.XX.", "XX...XX", ".XX.XX.", "..XXX..", "...X..."], "a": Color(0.35, 1.0, 0.95), "b": Color(0.90, 1.0, 1.0), "gravity": -7.0},
	"mago": {"rows": ["...X...", "...X...", "..XXX..", "XXXXXXX", "..XXX..", "...X...", "...X..."], "a": Color(0.75, 0.45, 1.0), "b": Color(1.0, 0.85, 0.35), "gravity": 1.0},
	"catknight": {"rows": ["......X", ".....XX", "....XX.", "...XX..", "..XX...", ".XX....", "XX....."], "a": Color(0.50, 0.75, 1.0), "b": Color(1.0, 0.95, 0.75), "gravity": -3.0},
}

static var _pools: Dictionary = {}
static var _next: Dictionary = {}

static func _texture(rows: Array) -> ImageTexture:
	var img := Image.create(7, 7, false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == "X":
				img.set_pixel(x, y, Color.WHITE)
	return ImageTexture.create_from_image(img)

static func _build(host: Node, theme: String) -> Array:
	var info: Dictionary = THEMES[theme]
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.billboard_keep_scale = true
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = _texture(info["rows"])
	var quad := QuadMesh.new()
	quad.size = Vector2(0.32, 0.32)
	quad.material = mat
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color.WHITE, info["a"], info["b"]])
	ramp.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 1))
	shrink.add_point(Vector2(0.7, 0.85))
	shrink.add_point(Vector2(1, 0))
	var list: Array = []
	for i in PER_THEME:
		var p := CPUParticles3D.new()
		p.mesh = quad
		p.emitting = false
		p.one_shot = true
		p.explosiveness = 0.95
		p.local_coords = false
		p.lifetime = 0.5
		p.amount = 14
		p.direction = Vector3.UP
		p.spread = 80.0
		p.initial_velocity_min = 2.0
		p.initial_velocity_max = 5.0
		p.gravity = Vector3(0, info["gravity"], 0)
		p.damping_min = 2.0
		p.damping_max = 4.0
		p.scale_amount_min = 0.6
		p.scale_amount_max = 1.3
		p.scale_amount_curve = shrink
		p.color_ramp = ramp
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		host.add_child(p)
		list.append(p)
	return list

# size: 1.0 = golpe normal, 1.8 = muerte o habilidad
static func burst(tree: SceneTree, theme: String, pos: Vector3, size: float = 1.0) -> void:
	var scene := tree.current_scene
	if Ajustes.particulas == 0 or scene == null or not THEMES.has(theme):
		return
	var pool: Array = _pools.get(theme, [])
	if pool.is_empty() or not is_instance_valid(pool[0]) or pool[0].get_parent() != scene:
		pool = _build(scene, theme)
		_pools[theme] = pool
		_next[theme] = 0
	var p: CPUParticles3D = pool[_next[theme]]
	_next[theme] = (_next[theme] + 1) % pool.size()
	var cantidad := 14 if Ajustes.particulas == 2 else 5
	if p.amount != cantidad:
		p.amount = cantidad
	p.global_position = pos
	p.scale_amount_min = 0.6 * size
	p.scale_amount_max = 1.3 * size
	p.initial_velocity_max = 5.0 * size
	p.restart()
	p.emitting = true
