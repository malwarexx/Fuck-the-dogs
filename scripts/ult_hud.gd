extends Control
# Retrato animado del gato + barra del especial, con estilo propio por personaje.

var player: Node = null

const STYLES := {
	"catknight": {"name": "RÁFAGA", "a": Color(0.20, 0.45, 0.95), "b": Color(0.75, 0.92, 1.0)},
	"cat": {"name": "LASER", "a": Color(0.05, 0.65, 0.95), "b": Color(0.55, 1.0, 1.0)},
	"pelu": {"name": "SIESTA", "a": Color(0.95, 0.35, 0.65), "b": Color(1.0, 0.80, 0.90)},
	"negro": {"name": "HAKAI", "a": Color(0.08, 0.60, 0.20), "b": Color(0.55, 1.0, 0.45)},
	"diamond": {"name": "MANZANAS", "a": Color(0.15, 0.70, 0.75), "b": Color(0.75, 1.0, 1.0)},
}

var _t: float = 0.0
var _shown: float = 0.0
var _ratio: float = 0.0
var _active: bool = false
var _model: Node3D = null
var _view: SubViewport = null
var _redraw_time: float = 0.0
var _eyes: Array = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = 16.0
	offset_right = 440.0
	offset_top = -212.0
	offset_bottom = -112.0
	_build_portrait()

# Foto 3D: una copia del modelo del gato elegido en su propio mundo
func _build_portrait() -> void:
	for i in 3:
		await get_tree().process_frame
	if not is_instance_valid(player) or player.visuals == null:
		return
	_view = SubViewport.new()
	_view.size = Vector2i(46, 46)
	_view.own_world_3d = true
	_view.transparent_bg = true
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_view)

	var pivot = Node3D.new()
	_view.add_child(pivot)
	_model = player.visuals.duplicate(0)
	_model.transform = Transform3D.IDENTITY
	_model.visible = true
	pivot.add_child(_model)

	var cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_view.add_child(cam)
	# encuadrar la cabeza: se mide el modelo y se enfoca la parte de arriba
	var top := 0.0
	for mesh in _model.find_children("*", "MeshInstance3D", true, false):
		if mesh.is_visible_in_tree() and mesh.mesh != null:
			var rel: Transform3D = _model.global_transform.affine_inverse() * mesh.global_transform
			var box: AABB = rel * mesh.get_aabb()
			if box.size.y < 1.2 and absf(box.get_center().x) < 0.25:   # ignora armas
				top = maxf(top, box.end.y)
	if top <= 0.0:
		top = 1.6
	cam.size = top * 0.62
	var face = Vector3(0, top - cam.size * 0.48, 0)
	cam.look_at_from_position(face + Vector3(0, 0.4, 4), face)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.9
	_view.add_child(env)
	cam.current = true
	var light = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-30, 20, 0)
	_view.add_child(light)

	var picture = TextureRect.new()
	picture.texture = _view.get_texture()
	picture.position = Vector2(4, 4)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# estilo pixel art: dibujo chico ampliado, con contorno y sombra
	picture.scale = Vector2(2, 2)
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.material = ShaderMaterial.new()
	picture.material.shader = preload("res://scripts/pixel_cat.gdshader")
	_eyes = preload("res://scripts/cat_eyes.gd").find(_model)
	add_child(picture)

func _read_charge() -> void:
	_active = false
	match player.character_id:
		"cat":
			_ratio = float(player.cat_laser_charge) / player.CAT_LASER_CHARGE_MAX
			_active = player._cat_laser_active
		"pelu":
			_ratio = float(player.pelu_charge) / player.PELU_CHARGE_MAX
			_active = player._pelu_sleeping
		"negro":
			_ratio = float(player.negro_hakai_charge) / player.NEGRO_HAKAI_CHARGE_MAX
			_active = player._negro_hakai_active
		"mago":
			_ratio = 0.0
		"catknight":
			if is_instance_valid(player._knight):
				_ratio = 1.0 - player._knight.cooldown / player._knight.FLURRY_COOLDOWN
		"diamond":
			_ratio = float(player.dia_hits) / player.dia_ult_need()
			_active = player.dia_apples > 0

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	_t += delta
	_read_charge()
	_ratio = clampf(_ratio, 0.0, 1.0)
	_shown = move_toward(_shown, 1.0 if _active else _ratio, delta * 1.5)
	if is_instance_valid(_model):
		var ready = _ratio >= 1.0
		# gestos: parpadea (a veces doble) y mira a los lados
		var b := fmod(_t, 3.1)
		var cerrado := b > 2.95 or (b > 2.65 and b < 2.75)
		preload("res://scripts/cat_eyes.gd").set_open(_eyes, 0.0 if cerrado else 1.0)
		var g := fmod(_t, 8.0)
		var mira := 0.45 if g > 4.0 and g < 5.2 else (-0.45 if g > 5.6 and g < 6.8 else 0.0)
		_model.rotation.y = lerpf(_model.rotation.y, mira, minf(1.0, delta * 10.0))
		_model.rotation.z = sin(_t * 2.0) * 0.05
		_model.position.y = absf(sin(_t * (7.0 if ready or _active else 2.5))) * (0.09 if ready or _active else 0.03)
		# el retrato se redibuja a ~20 fps, no en cada frame
		_redraw_time += delta
		if _redraw_time >= 0.04:
			_redraw_time = 0.0
			_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	queue_redraw()

func _draw() -> void:
	if not is_instance_valid(player):
		return
	var id: String = player.character_id
	var s: Dictionary = STYLES.get(id, STYLES["cat"])
	if id == "mago":   # el mago usa el libro, aquí solo su retrato
		draw_rect(Rect2(0, 0, 100, 100), Color(0.06, 0.04, 0.10, 0.92))
		draw_rect(Rect2(0, 0, 100, 100), Color(0.72, 0.48, 1.0), false, 4.0)
		return
	var a: Color = s["a"]
	var b: Color = s["b"]
	var full = _ratio >= 1.0 or _active
	var pulse = 0.5 + 0.5 * sin(_t * 8.0)

	# marco del retrato
	var frame = Rect2(0, 0, 100, 100)
	draw_rect(frame, Color(0.06, 0.04, 0.10, 0.92))
	draw_rect(frame, a.lerp(b, pulse) if full else a.darkened(0.35), false, 4.0)

	# barra
	var bar = Rect2(112, 56, 170, 18)
	draw_rect(bar.grow(4), Color(0.02, 0.01, 0.04, 0.95))
	draw_rect(bar, a.darkened(0.8))
	var w = bar.size.x * _shown
	draw_rect(Rect2(bar.position, Vector2(w, bar.size.y)), a.lerp(b, pulse * 0.45) if full else a)

	var x = 0.0
	var i = 0
	while x < w - (14.0 if id == "diamond" else 4.0):
		var p = bar.position + Vector2(x, 0)
		match id:
			"cat":   # ecualizador de guitarra
				var h = 6.0 + absf(sin(_t * 9.0 + i * 0.9)) * 18.0
				draw_rect(Rect2(p + Vector2(1, bar.size.y - h), Vector2(5, h)), b)
				x += 9.0
			"pelu":   # bolas de pelo rodando
				var c = p + Vector2(9, 13 + sin(_t * 4.0 + i) * 3.0)
				draw_circle(c, 9.0, b)
				draw_arc(c, 5.0, _t * 5.0 + i, _t * 5.0 + i + 4.0, 8, a, 2.0)
				x += 17.0
			"negro":   # llamas de energía
				var top = -4.0 - absf(sin(_t * 11.0 + i * 1.7)) * 14.0
				draw_colored_polygon(PackedVector2Array([p + Vector2(0, 26), p + Vector2(7, top + 8), p + Vector2(14, 26)]), b)
				x += 11.0
			_:   # rombos brillantes
				var c = p + Vector2(11, 13)
				var glow = 0.35 + 0.65 * maxf(0.0, sin(_t * 3.0 - i * 0.6))
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -11), c + Vector2(9, 0), c + Vector2(0, 11), c + Vector2(-9, 0)]), a.lerp(b, glow))
				x += 22.0
		i += 1

	var font = ThemeDB.fallback_font
	var title: String = s["name"]
	var info = ""
	if _active:
		info = "Zzz..." if id == "pelu" else ("x%d  [%s]" % [player.dia_apples, Controls.binding_name("special")] if id == "diamond" else "ACTIVO")
	elif full:
		info = "¡LISTO! [%s]" % Controls.binding_name("special") if id == "diamond" else "¡LISTO!"
	elif id == "diamond":
		info = "%d / %d golpes" % [player.dia_hits, player.dia_ult_need()]
	draw_string_outline(font, Vector2(112, 40), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 7, Color.BLACK)
	draw_string(font, Vector2(112, 40), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, b)
	draw_string_outline(font, Vector2(112, 98), info, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 5, Color.BLACK)
	draw_string(font, Vector2(112, 98), info, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
