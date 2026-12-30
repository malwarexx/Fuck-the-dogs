extends RefCounted
# Sensación de golpe: micro pausa, sacudón de cámara, aplastón y chispazo.

static var _stopped: bool = false
static var _last_stop_ms: int = 0
static var _spike: BoxMesh = null
static var _mat_white: StandardMaterial3D = null
static var _mat_gold: StandardMaterial3D = null

static func hit(target: Node3D, squash_node: Node3D, strong: bool) -> void:
	if not is_instance_valid(target) or not target.is_inside_tree():
		return
	var tree = target.get_tree()
	var now = Time.get_ticks_msec()
	# no repetir todo en cada tic de los rayos
	if not strong and now - int(target.get_meta("juice_ms", 0)) < 110:
		return
	target.set_meta("juice_ms", now)
	_squash(squash_node, strong)
	_burst(target.get_parent(), target.global_position + Vector3(0, 0.75, 0), strong)
	_shake(tree, 0.20 if strong else 0.07)
	_hitstop(tree, 0.085 if strong else 0.035)

static func _squash(node: Node3D, strong: bool) -> void:
	if not is_instance_valid(node):
		return
	if not node.has_meta("juice_base"):
		node.set_meta("juice_base", node.scale)
	var base: Vector3 = node.get_meta("juice_base")
	var k = 1.5 if strong else 1.3
	node.scale = base * Vector3(k, 2.0 - k, k)
	var tw = node.create_tween()
	tw.tween_property(node, "scale", base, 0.28).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

static func _hitstop(tree: SceneTree, time: float) -> void:
	var now = Time.get_ticks_msec()
	if _stopped or tree.paused or Engine.time_scale != 1.0 or now - _last_stop_ms < 140:
		return
	_stopped = true
	_last_stop_ms = now
	Engine.time_scale = 0.05
	await tree.create_timer(time, true, false, true).timeout
	Engine.time_scale = 1.0
	_stopped = false

static func _shake(tree: SceneTree, power: float) -> void:
	var player = tree.get_first_node_in_group("player")
	if player == null or not is_instance_valid(player.camera):
		return
	var cam: Camera3D = player.camera
	var tw = cam.create_tween().set_ignore_time_scale(true)
	for i in 4:
		var r = power * (1.0 - i / 4.0)
		tw.tween_property(cam, "h_offset", r if i % 2 == 0 else -r, 0.025)
		tw.parallel().tween_property(cam, "v_offset", randf_range(-r, r), 0.025)
	tw.tween_property(cam, "h_offset", 0.0, 0.03)
	tw.parallel().tween_property(cam, "v_offset", 0.0, 0.03)

static func _burst(parent: Node, pos: Vector3, strong: bool) -> void:
	if _spike == null:
		_spike = BoxMesh.new()
		_spike.size = Vector3(0.09, 0.09, 0.55)
		_mat_white = PS2Materials.make_unshaded(Color(1.0, 1.0, 0.92))
		_mat_gold = PS2Materials.make_unshaded(Color(1.0, 0.70, 0.15))
	var root = Node3D.new()
	parent.add_child(root)
	root.global_position = pos
	var count = 9 if strong else 5
	var turn = randf() * TAU
	for i in count:
		var ang = turn + i * TAU / count
		var dir = Vector3(cos(ang), randf_range(-0.15, 0.35), sin(ang)).normalized()
		var mi = MeshInstance3D.new()
		mi.mesh = _spike
		mi.material_override = _mat_white if i % 2 == 0 else _mat_gold
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		mi.look_at_from_position(pos + dir * 0.3, pos + dir * 2.0, Vector3.UP)
		var tw = mi.create_tween().set_parallel(true)
		tw.tween_property(mi, "position", dir * (1.5 if strong else 0.95), 0.16).set_ease(Tween.EASE_OUT)
		tw.tween_property(mi, "scale", Vector3(0.1, 0.1, 1.6), 0.16)
	root.create_tween().tween_callback(root.queue_free).set_delay(0.18)
