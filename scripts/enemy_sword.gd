extends DogBase
class_name EnemySword

@export var speed: float = 5.1
@export var attack_range: float = 3.1
@export var slash_radius: float = 3.4
@export var slash_angle_degrees: float = 75.0

enum State { CHASE, TELEGRAPH, DASH, SLASH, RECOVERY }
var state: State = State.CHASE

var timer_state: float = 0.0
var slash_visible_timer: float = 0.0
var slash_aim_dir: Vector3 = Vector3.FORWARD

var _dash_velocity: Vector3 = Vector3.ZERO
var _dash_timer: float = 0.0
const DASH_SPEED: float = 15.0
const DASH_DURATION: float = 0.16

@onready var attack_cooldown_timer: Timer = $AttackCooldownTimer
var sword_node: Node3D = null
var _telegraph_pivot: Node3D = null
var _telegraph_mat: StandardMaterial3D = null
var _slash_wave_pivot: Node3D = null
var _slash_wave_mat: StandardMaterial3D = null

func _ready() -> void:
	max_hp = 8
	super._ready()
	attack_cooldown_timer.wait_time = 1.0
	attack_cooldown_timer.one_shot = true

	if dog_rig.has("weapon_mount"):
		var mount: Node3D = dog_rig["weapon_mount"]
		sword_node = MeshFactory3D.build_sword_mesh()
		sword_node.rotation_degrees = Vector3(15, 0, 0)
		mount.add_child(sword_node)

	_build_slash_visuals()

static var _sector_cache: Dictionary = {}

static func warm_up() -> void:
	for k in [[3.4, 75.0], [3.6, 75.0]]:
		var key = "%.2f_%.1f" % [k[0], k[1]]
		if not _sector_cache.has(key):
			_sector_cache[key] = _make_sector_mesh_static(k[0], k[1], 10)

static func _make_sector_mesh_static(r: float, half_deg: float, steps: int) -> ArrayMesh:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rad = deg_to_rad(half_deg)
	for i in range(steps):
		var a1 = -rad + (float(i) / steps) * (rad * 2.0)
		var a2 = -rad + (float(i + 1) / steps) * (rad * 2.0)
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(Vector3(sin(a1) * r, 0.0, -cos(a1) * r))
		st.add_vertex(Vector3(sin(a2) * r, 0.0, -cos(a2) * r))
	return st.commit()

func _build_slash_visuals() -> void:
	_telegraph_pivot = Node3D.new()
	_telegraph_pivot.position = Vector3(0.0, 0.06, 0.0)
	_telegraph_pivot.visible = false
	add_child(_telegraph_pivot)

	var t_key = "%.2f_%.1f" % [slash_radius, slash_angle_degrees]
	if not _sector_cache.has(t_key):
		_sector_cache[t_key] = _make_sector_mesh(slash_radius, slash_angle_degrees, 10)
	_telegraph_mat = PS2Materials.make_unshaded_unique(Color(1.0, 0.14, 0.28, 0.42), true)
	var t_mesh = MeshInstance3D.new()
	t_mesh.mesh = _sector_cache[t_key]
	t_mesh.material_override = _telegraph_mat
	t_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_telegraph_pivot.add_child(t_mesh)

	_slash_wave_pivot = Node3D.new()
	_slash_wave_pivot.position = Vector3(0.0, 0.65, 0.0)
	_slash_wave_pivot.visible = false
	add_child(_slash_wave_pivot)

	var w_key = "%.2f_%.1f" % [slash_radius + 0.2, slash_angle_degrees]
	if not _sector_cache.has(w_key):
		_sector_cache[w_key] = _make_sector_mesh(slash_radius + 0.2, slash_angle_degrees, 10)
	_slash_wave_mat = PS2Materials.make_unshaded_unique(Color(1.0, 0.42, 0.18, 0.95), true)
	var w_mesh = MeshInstance3D.new()
	w_mesh.mesh = _sector_cache[w_key]
	w_mesh.material_override = _slash_wave_mat
	w_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_slash_wave_pivot.add_child(w_mesh)

func _make_sector_mesh(r: float, half_deg: float, steps: int) -> ArrayMesh:
	return _make_sector_mesh_static(r, half_deg, steps)

func _orient_pivot_to_dir(p: Node3D, dir_xz: Vector3) -> void:
	if dir_xz.length_squared() > 0.0001:
		p.rotation.y = atan2(-dir_xz.x, -dir_xz.z)

func _physics_process(delta: float) -> void:
	process_flash(delta)
	_tick_knockback(delta)
	update_target()
	if not is_instance_valid(target) or hp <= 0:
		velocity = Vector3.ZERO
		return
	if _is_knocked_back():
		velocity = Vector3.ZERO
		return

	var to_p = target.global_position - global_position
	to_p.y = 0.0
	var dist = to_p.length()

	match state:
		State.CHASE:
			update_facing(delta)
			var dir = to_p.normalized() if dist > 0.001 else Vector3.FORWARD
			velocity = dir * speed
			move_and_slide()
			global_position.y = 0.0
			animate_trot(delta, true)
			if is_instance_valid(sword_node):
				sword_node.rotation_degrees = Vector3(12, 0, 0)

			if dist <= attack_range and attack_cooldown_timer.is_stopped():
				state = State.TELEGRAPH
				timer_state = 0.38
				velocity = Vector3.ZERO
				slash_aim_dir = dir
				_orient_pivot_to_dir(_telegraph_pivot, slash_aim_dir)
				_telegraph_pivot.visible = true

		State.TELEGRAPH:
			velocity = Vector3.ZERO
			timer_state -= delta
			if _telegraph_mat:
				_telegraph_mat.albedo_color.a = 0.28 + absf(sin(timer_state * 24.0)) * 0.32
			if is_instance_valid(sword_node):
				sword_node.rotation_degrees = Vector3(68, 0, -25)
			if timer_state <= 0.0:
				_telegraph_pivot.visible = false
				_start_dash()

		State.DASH:
			_dash_timer -= delta
			velocity = _dash_velocity
			move_and_slide()
			global_position.y = 0.0
			if is_instance_valid(sword_node):
				sword_node.rotation_degrees = Vector3(-18, -75, 0)
			if _dash_timer <= 0.0:
				_execute_slash()

		State.SLASH:
			slash_visible_timer -= delta
			if _slash_wave_mat:
				_slash_wave_mat.albedo_color.a = clampf(slash_visible_timer / 0.20, 0.0, 1.0)
			if is_instance_valid(sword_node):
				sword_node.rotation_degrees = Vector3(-10, 75, 0)
			if slash_visible_timer <= 0.0:
				_slash_wave_pivot.visible = false
				state = State.RECOVERY
				timer_state = 0.32

		State.RECOVERY:
			velocity = Vector3.ZERO
			timer_state -= delta
			if is_instance_valid(sword_node):
				sword_node.rotation_degrees = Vector3(18, 0, 0)
			if timer_state <= 0.0:
				state = State.CHASE
				attack_cooldown_timer.start(randf_range(1.1, 1.5))

func _start_dash() -> void:
	if is_instance_valid(target):
		var d = target.global_position - global_position
		d.y = 0.0
		if d.length_squared() > 0.001:
			slash_aim_dir = d.normalized()
	_dash_velocity = slash_aim_dir * DASH_SPEED
	_dash_timer = DASH_DURATION
	state = State.DASH
	SoundManager.play_sword_slash()

func _execute_slash() -> void:
	state = State.SLASH
	slash_visible_timer = 0.20
	_orient_pivot_to_dir(_slash_wave_pivot, slash_aim_dir)
	_slash_wave_pivot.visible = true

	if is_instance_valid(target):
		var to_player = target.global_position - global_position
		to_player.y = 0.0
		var dist = to_player.length()
		if dist <= slash_radius and dist > 0.001:
			var angle_diff = acos(clampf(slash_aim_dir.dot(to_player.normalized()), -1.0, 1.0))
			if angle_diff <= deg_to_rad(slash_angle_degrees):
				target.take_damage(2, slash_aim_dir, self)
