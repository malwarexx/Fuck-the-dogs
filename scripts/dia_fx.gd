extends Node3D
# Flecha, arco, partículas de crítico y hotbar de Diamond (estilo Minecraft)

const ARROW_DMG := 10
const ARROW_SPEED := 26.0

var shooter: Node3D = null
var dir := Vector3.FORWARD
var parts: Array = []   # partículas: [nodo, velocidad]
var life := 0.0
var is_arrow := false

static var _mats: Dictionary = {}

static func _mat(c: Color) -> StandardMaterial3D:
	return PS2Materials.make_flat_mat(c, 0.8, 0.0, c, 0.45)

static func _box(parent: Node3D, size: Vector3, pos: Vector3, c: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(c)
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

# Arco de píxeles: B = madera, S = cuerda
static func make_bow() -> Node3D:
	var bow := Node3D.new()
	var art := ["SBB.....", "S..BB...", "S....B..", "S.....B.", "S.....B.", "S....B..", "S..BB...", "SBB....."]
	for y in 8:
		for x in 8:
			var ch: String = art[y][x]
			if ch != ".":
				_box(bow, Vector3(0.07, 0.12, 0.12), Vector3(0, (3.5 - y) * 0.12, (x - 3.5) * 0.12), Color(0.55, 0.35, 0.14) if ch == "B" else Color(0.92, 0.92, 0.92))
	return bow

# Flecha grande que apunta hacia +Z
static func make_arrow() -> Node3D:
	var a := Node3D.new()
	_box(a, Vector3(0.10, 0.10, 1.10), Vector3.ZERO, Color(0.55, 0.38, 0.18))
	for i in 3:
		var w := 0.34 - i * 0.11
		_box(a, Vector3(w, 0.11, 0.13), Vector3(0, 0, 0.55 + i * 0.12), Color(0.72, 0.74, 0.78))
	for i in 3:
		_box(a, Vector3(0.34, 0.06, 0.11), Vector3(0, 0, -0.36 - i * 0.11), Color(0.95, 0.95, 0.95))
	return a

static func shoot(parent: Node, from: Vector3, aim: Vector3, who: Node3D) -> void:
	var n = load("res://scripts/dia_fx.gd").new()
	n.is_arrow = true
	n.shooter = who
	n.dir = aim
	parent.add_child(n)
	n.add_child(make_arrow())
	n.global_position = from
	n.rotation.y = atan2(aim.x, aim.z)

static func _star(c: Color) -> StandardMaterial3D:
	if not _mats.has(c):
		var img := Image.create_empty(7, 7, false, Image.FORMAT_RGBA8)
		for i in range(1, 6):
			img.set_pixel(3, i, c)
			img.set_pixel(i, 3, c)
		for p in [Vector2i(2, 2), Vector2i(4, 4), Vector2i(2, 4), Vector2i(4, 2)]:
			img.set_pixelv(p, c.darkened(0.3))
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
		m.albedo_texture = ImageTexture.create_from_image(img)
		_mats[c] = m
	return _mats[c]

static func crit(parent: Node, pos: Vector3) -> void:
	var n = load("res://scripts/dia_fx.gd").new()
	parent.add_child(n)
	n.global_position = pos
	var quad := QuadMesh.new()
	quad.size = Vector2(0.3, 0.3)
	for i in 18:
		var mi := MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = _star(Color(1.0, 0.95, 0.75) if i % 3 else Color(0.72, 0.55, 0.30))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
		var v := Vector3(randf_range(-1, 1), randf_range(-0.2, 1), randf_range(-1, 1)).normalized() * randf_range(2.0, 5.0)
		n.parts.append([mi, v])

func _physics_process(delta: float) -> void:
	life += delta
	if not is_arrow:
		for p in parts:
			p[1] = p[1] * pow(0.04, delta) + Vector3.DOWN * 7.0 * delta
			p[0].position += p[1] * delta
			p[0].scale = Vector3.ONE * clampf(2.0 - life * 4.0, 0.05, 1.0)
		if life > 0.5:
			queue_free()
		return
	var prev := global_position
	global_position += dir * ARROW_SPEED * delta
	# cajas, TNT y pilares, como los demás proyectiles
	for m in get_tree().get_nodes_in_group("box_manager"):
		if m.has_method("arrow_hit") and m.arrow_hit(prev, global_position):
			queue_free()
			return
	var ray := PhysicsRayQueryParameters3D.create(prev, global_position, 1)
	if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
		queue_free()
		return
	if is_instance_valid(shooter):
		for e in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(e) or not e.has_method("take_damage"): continue
			if ("is_dead" in e and e.is_dead) or ("is_dying" in e and e.is_dying): continue
			var target: Vector3 = e.global_position
			target.y = prev.y
			var near := Geometry3D.get_closest_point_to_segment(target, prev, global_position)
			if near.distance_to(target) < (1.8 if e is BossAngel else 1.0):
				e.take_damage(ARROW_DMG)
				SoundManager.play_hit()
				crit(get_parent(), near)
				queue_free()
				return
	if life > 1.5 or absf(global_position.x) > 19.6 or absf(global_position.z) > 12.6:
		queue_free()

class Hotbar extends CanvasLayer:
	var sel := 0
	var box := Control.new()

	func _ready() -> void:
		layer = 5
		add_child(box)
		box.set_anchors_preset(Control.PRESET_FULL_RECT)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.draw.connect(_paint)
		box.visible = false

	func show_slot(i: int) -> void:
		sel = i
		box.visible = true
		box.queue_redraw()

	func _paint() -> void:
		var origin := Vector2(box.size.x * 0.5 - 52.0, box.size.y - 118.0)
		for i in 2:
			var r := Rect2(origin + Vector2(i * 52, 0), Vector2(52, 52))
			box.draw_rect(r, Color(0.1, 0.1, 0.1, 0.75))
			box.draw_rect(r, Color(0.55, 0.55, 0.55), false, 3.0)
		var a := origin + Vector2(12, 40)
		box.draw_line(a, a + Vector2(28, -28), Color(0.35, 0.9, 0.95), 7.0)   # espada
		box.draw_line(a + Vector2(0, -12), a + Vector2(12, 0), Color(0.2, 0.5, 0.6), 5.0)
		var b := origin + Vector2(78, 26)
		box.draw_arc(b, 17.0, -2.4, 0.8, 10, Color(0.6, 0.4, 0.18), 5.0)   # arco
		box.draw_line(b + Vector2.from_angle(-2.4) * 17.0, b + Vector2.from_angle(0.8) * 17.0, Color.WHITE, 2.0)
		box.draw_rect(Rect2(origin + Vector2(sel * 52, 0), Vector2(52, 52)).grow(3), Color.WHITE, false, 4.0)
