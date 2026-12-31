extends Node3D
# Orbe de runa y efectos compartidos (mallas y materiales reutilizados)

var dir := Vector3.FORWARD
var damage := 2
var pierce := 0
var bounces := 0
var slows := false
var color := Color.WHITE
var big := false
var speed := 13.0
var homing_extra := 0.0
var size_mult := 1.0
var is_crit := false
var can_split := false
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
	var s := (0.34 if big else 0.18) * size_mult
	var core_col := Color(1.0, 0.90, 0.25) if is_crit else color
	_core = part(self, s, core_col)
	part(_core, s * 0.55, Color.WHITE).position.x = s * 0.7
	for i in 3:   # estela
		var t := part(self, s * (0.6 - i * 0.14), core_col.darkened(0.25))
		t.position = -dir * (s * 1.6 + i * s * 1.3)

func _physics_process(delta: float) -> void:
	_life += delta
	_core.rotation.y += delta * 12.0
	var prev := global_position
	var step := speed * delta
	# busca al enemigo más cercano (reforzado con homing_extra)
	var target: Node3D = null
	var near := 6.0 + homing_extra * 14.0
	for e in get_tree().get_nodes_in_group("enemies"):
		if e in _hit or ("is_dead" in e and e.is_dead) or ("is_dying" in e and e.is_dying):
			continue
		var p: Vector3 = e.global_position
		p.y = prev.y
		var radius := (1.8 if e is BossAngel else 0.8) + (0.3 if big else 0.0) + maxf(0.0, size_mult - 1.0) * 0.35
		if Geometry3D.get_closest_point_to_segment(p, prev, prev + dir * step).distance_to(p) < radius:
			_hit.append(e)
			e.take_damage(damage)
			if slows:
				slow(e)
			if can_split and randf() < 0.30:
				_spawn_shards(p, e)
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
		var dot_lim := 0.5 - minf(0.45, homing_extra * 0.9)
		if dir.dot(want.normalized()) > dot_lim:
			dir = dir.lerp(want.normalized(), delta * (4.0 + homing_extra * 6.0)).normalized()
	global_position += dir * step
	for m in get_tree().get_nodes_in_group("box_manager"):
		if m.has_method("arrow_hit") and m.arrow_hit(prev, global_position):
			burst(get_parent(), prev, color, 7)
			queue_free()
			return
	var ray := PhysicsRayQueryParameters3D.create(prev, global_position, 1)
	var hit_wall := get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit_wall.is_empty():
		if bounces > 0:
			bounces -= 1
			var n: Vector3 = hit_wall["normal"]
			n.y = 0.0
			if n.length_squared() > 0.001:
				dir = dir.bounce(n.normalized()).normalized()
			global_position = prev + dir * 0.25
			burst(get_parent(), hit_wall["position"], color, 5, 0.55)
			return
		burst(get_parent(), prev, color, 5, 0.7)
		queue_free()
		return
	if _life > 1.8:
		burst(get_parent(), prev, color, 5, 0.7)
		queue_free()

func _spawn_shards(at: Vector3, skip_enemy: Node) -> void:
	var p_node = get_parent()
	if not is_instance_valid(p_node):
		return
	for side in [-1.0, 1.0]:
		var s = get_script().new()
		s.dir = dir.rotated(Vector3.UP, side * 0.55)
		s.damage = maxi(1, int(floor(float(damage) * 0.45)))
		s.pierce = 0
		s.bounces = 0
		s.slows = slows
		s.color = color.lightened(0.2)
		s.size_mult = 0.65
		s.speed = speed * 1.1
		s.can_split = false
		s._hit = [skip_enemy]
		p_node.add_child(s)
		s.global_position = at
