extends DogBase
class_name EnemyArcher

@export var speed: float = 4.0
@onready var bullet_scene: PackedScene = load("res://scenes/bullet.tscn")   # load, no preload: evita el ciclo que la dejaba vacía

var is_aiming: bool = false
var aim_timer: float = 0.0
var max_aim_time: float = 0.45

@onready var shoot_cooldown_timer: Timer = $ShootCooldownTimer
var bow_node: Node3D = null
var _bullets_node: Node3D = null

func _ready() -> void:
	max_hp = 7
	super._ready()
	shoot_cooldown_timer.wait_time = randf_range(1.6, 2.3)
	shoot_cooldown_timer.timeout.connect(_on_shoot_cooldown_timeout)
	shoot_cooldown_timer.start()

	if dog_rig.has("weapon_mount"):
		var mount: Node3D = dog_rig["weapon_mount"]
		bow_node = MeshFactory3D.build_bow_mesh()
		mount.add_child(bow_node)

func _get_bullets_node() -> Node3D:
	if not is_instance_valid(_bullets_node):
		if has_meta("bullets_node"):
			_bullets_node = get_meta("bullets_node")
		else:
			_bullets_node = get_parent()
	return _bullets_node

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

	update_facing(delta)
	var to_p = target.global_position - global_position
	to_p.y = 0.0
	var dist = to_p.length()
	var dir = to_p.normalized() if dist > 0.001 else Vector3.FORWARD

	if is_aiming:
		velocity = Vector3.ZERO
		aim_timer -= delta
		if is_instance_valid(bow_node):
			bow_node.position.z = -0.18 + sin(aim_timer * 42.0) * 0.06
		if aim_timer <= 0.0:
			_release_arrow()
		return
	else:
		if is_instance_valid(bow_node):
			bow_node.position.z = 0.0

	if dist < 6.8:
		velocity = -dir * (speed * 0.85)
	elif dist > 11.8:
		velocity = dir * speed
	else:
		var lateral = Vector3(-dir.z, 0.0, dir.x)
		velocity = lateral * (speed * 0.45)

	velocity.y = 0.0
	move_and_slide()
	global_position.y = 0.0
	animate_trot(delta, velocity.length() > 0.25)

func _on_shoot_cooldown_timeout() -> void:
	if not is_instance_valid(target) or hp <= 0:
		return
	is_aiming = true
	aim_timer = max_aim_time

func _release_arrow() -> void:
	is_aiming = false
	if is_instance_valid(bow_node):
		bow_node.position.z = 0.14
	if is_instance_valid(target) and bullet_scene:
		var aim_dir = target.global_position - global_position
		aim_dir.y = 0.0
		if aim_dir.length_squared() < 0.001:
			aim_dir = Vector3.FORWARD
		else:
			aim_dir = aim_dir.normalized()
		var parent = _get_bullets_node()
		var bullet = bullet_scene.instantiate() as Bullet
		parent.add_child(bullet)
		bullet.global_position = Vector3(global_position.x + aim_dir.x * 0.9, Bullet.BULLET_Y, global_position.z + aim_dir.z * 0.9)
		bullet.setup(aim_dir, true, 12.2, 1, "arrow")
		SoundManager.play_bow_shoot()

	shoot_cooldown_timer.wait_time = randf_range(1.6, 2.2)
	shoot_cooldown_timer.start()
