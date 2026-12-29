extends DogBase
class_name EnemyCharger

# ==============================================================================
# MASTÍN DE ASEDIOS (CARGADOR): Telegrafía una franja roja y embiste con fuerza
# ==============================================================================

@export var speed: float = 3.2
enum State { STALK, TELEGRAPH, CHARGE, STUNNED }
var state: State = State.STALK
var _timer: float = 1.4
var _charge_dir: Vector3 = Vector3.FORWARD
var _lane: MeshInstance3D = null
var _lane_mat: StandardMaterial3D = null
var _has_hit_player: bool = false

func _ready() -> void:
	max_hp = 11
	super._ready()
	if is_instance_valid(visuals):
		visuals.scale = Vector3.ONE * 1.18
	if is_instance_valid(_hp_bar_root):
		_hp_bar_root.position.y = 1.92
	if dog_rig.has("body"):
		var armor = MeshFactory3D.build_charger_armor_mesh()
		dog_rig["body"].add_child(armor)

	_lane = MeshInstance3D.new()
	var pm = PlaneMesh.new(); pm.size = Vector2(1.4, 9.5)
	_lane.mesh = pm
	_lane_mat = PS2Materials.make_unshaded_unique(Color(1.0, 0.16, 0.24, 0.38), true)
	_lane.material_override = _lane_mat
	_lane.position = Vector3(0, 0.05, -4.75)
	_lane.visible = false
	add_child(_lane)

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
	var dir = to_p.normalized() if dist > 0.001 else Vector3.FORWARD

	match state:
		State.STALK:
			update_facing(delta)
			velocity = dir * speed
			move_and_slide()
			global_position.y = 0.0
			animate_trot(delta, true)
			_timer -= delta
			if _timer <= 0.0 and dist < 13.5:
				state = State.TELEGRAPH
				_timer = 0.65
				_charge_dir = dir
				_has_hit_player = false
				var yaw = atan2(-_charge_dir.x, -_charge_dir.z)
				visuals.rotation.y = yaw
				_lane.visible = true
				_lane.rotation.y = yaw
				_lane.position = _charge_dir * 4.75 + Vector3(0, 0.05, 0)

		State.TELEGRAPH:
			velocity = Vector3.ZERO
			_timer -= delta
			_lane_mat.albedo_color.a = 0.28 + absf(sin(_timer * 24.0)) * 0.36
			if _timer <= 0.0:
				_lane.visible = false
				state = State.CHARGE
				_timer = 0.72
				SoundManager.play_sword_slash()

		State.CHARGE:
			velocity = _charge_dir * 16.5
			move_and_slide()
			global_position.y = 0.0
			animate_trot(delta * 2.0, true)
			if not _has_hit_player and dist < 1.55:
				_has_hit_player = true
				target.take_damage(2, _charge_dir, self)
			_timer -= delta
			if _timer <= 0.0 or is_on_wall():
				state = State.STUNNED
				_timer = 0.55

		State.STUNNED:
			velocity = Vector3.ZERO
			_timer -= delta
			if _timer <= 0.0:
				state = State.STALK
				_timer = randf_range(1.6, 2.4)
