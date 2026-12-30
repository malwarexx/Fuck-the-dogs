extends Node3D
# Orbe de runa y efectos compartidos (mallas y materiales reutilizados)

var dir := Vector3.FORWARD
var damage := 2
var pierce := 0
var slows := false
var color := Color.WHITE
var big := false
var _life := 0.0
var _hit: Array = []
var _core: MeshInstance3D

static var _meshes: Dictionary = {}
static var _mats: Dictionary = {}

static func mat(c: Color) -> Material:
	if not _mats.has(c):
		_mats[c] = PS2Materials.make_unshaded(c)
	return _mats[c]

static func part(parent: Node3D, size: float, c: Color) -> MeshInstance3D:
	if not _meshes.has(size):
		var m := SphereMesh.new()
		m.radius = size
		m.height = size * 2.6
		m.radial_segments = 4
		m.rings = 1
		_meshes[size] = m
	var mi := MeshInstance3D.new()
	mi.mesh = _meshes[size]
	mi.material_override = mat(c)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func burst(parent: Node, pos: Vector3, c: Color, amount: int = 8, reach: float = 1.2) -> void:
	for i in amount:
		var holder := Node3D.new()
		parent.add_child(holder)
		holder.global_position = pos
		part(holder, 0.09, c)
		var to := pos + Vector3(cos(i * TAU / amount), randf_range(0.0, 0.9), sin(i * TAU / amount)) * reach
		var tw := holder.create_tween().set_parallel(true)
		tw.tween_property(holder, "global_position", to, 0.3).set_ease(Tween.EASE_OUT)
		tw.tween_property(holder, "scale", Vector3.ONE * 0.05, 0.3)
		tw.chain().tween_callback(holder.queue_free)

static func slow(enemy: Node) -> void:
	if not "speed" in enemy or enemy.has_meta("rune_slow"):
		return
	var old: float = enemy.speed
	enemy.set_meta("rune_slow", true)
	enemy.speed = old * 0.45
	var ref: WeakRef = weakref(enemy)   # el enemigo puede morir antes de descongelarse
	enemy.get_tree().create_timer(2.0, false).timeout.connect(func():
		var target = ref.get_ref()
		if target != null:
			target.speed = old
			target.remove_meta("rune_slow"))

func _ready() -> void:
	var s := 0.34 if big else 0.18
	_core = part(self, s, color)
	part(_core, s * 0.55, Color.WHITE).position.x = s * 0.7
	for i in 3:   # estela
		var t := part(self, s * (0.6 - i * 0.14), color.darkened(0.25))
		t.position = -dir * (s * 1.6 + i * s * 1.3)

func _physics_process(delta: float) -> void:
	_life += delta
	_core.rotation.y += delta * 12.0
	var prev := global_position
	# busca un poco al enemigo más cercano
	var target: Node3D = null
	var near := 6.0
	for e in get_tree().get_nodes_in_group("enemies"):
		if e in _hit or ("is_dead" in e and e.is_dead) or ("is_dying" in e and e.is_dying):
			continue
		var p: Vector3 = e.global_position
		p.y = prev.y
		var radius := (1.8 if e is BossAngel else 0.8) + (0.3 if big else 0.0)
		if Geometry3D.get_closest_point_to_segment(p, prev, prev + dir * 13.0 * delta).distance_to(p) < radius:
			_hit.append(e)
			e.take_damage(damage)
			if slows:
				slow(e)
			burst(get_parent(), prev, color, 7)
			SoundManager.play_hit()
			if pierce <= 0:
				queue_free()
				return
			pierce -= 1
		elif p.distance_to(prev) < near:
			near = p.distance_to(prev)
			target = e
	if target != null:
		var want := target.global_position - prev
		want.y = 0.0
		if dir.dot(want.normalized()) > 0.5:
			dir = dir.lerp(want.normalized(), delta * 4.0).normalized()
	global_position += dir * 13.0 * delta
	for m in get_tree().get_nodes_in_group("box_manager"):
		if m.has_method("arrow_hit") and m.arrow_hit(prev, global_position):
			burst(get_parent(), prev, color, 7)
			queue_free()
			return
	var ray := PhysicsRayQueryParameters3D.create(prev, global_position, 1)
	if _life > 1.6 or not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
		burst(get_parent(), prev, color, 5, 0.7)
		queue_free()
