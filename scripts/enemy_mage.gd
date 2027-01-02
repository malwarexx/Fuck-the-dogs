extends DogBase
class_name EnemyMage

# ==============================================================================
# SABUESO NIGROMANTE (MAGO): Lanza anillos lentos de 5 orbes oscuros
# ==============================================================================

@export var speed: float = 2.8
@onready var bullet_scene: PackedScene = load("res://scenes/bullet.tscn")   # load, no preload: evita el ciclo que la dejaba vacía
var _cast_timer: float = 1.9
var _bullets_node: Node3D = null
var _staff_node: Node3D = null

func _ready() -> void:
	max_hp = 7
	super._ready()
	if dog_rig.has("weapon_mount"):
		_staff_node = MeshFactory3D.build_mage_staff_mesh()
		dog_rig["weapon_mount"].add_child(_staff_node)
	if dog_rig.has("body"):
		var hat = MeshFactory3D.build_mage_hat_mesh()
		hat.position = Vector3(0.0, 0.56, -0.52)
		dog_rig["body"].add_child(hat)

func _get_bullets_node() -> Node3D:
	if not is_instance_valid(_bullets_node):
		_bullets_node = get_meta("bullets_node") if has_meta("bullets_node") else get_parent()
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

	if dist < 8.0:
		velocity = -dir * speed
	elif dist > 14.0:
		velocity = dir * speed
	else:
		velocity = Vector3(-dir.z, 0.0, dir.x) * (speed * 0.7)
	move_and_slide()
	global_position.y = 0.0
	animate_trot(delta, velocity.length() > 0.25)

	_cast_timer -= delta
	if _cast_timer <= 0.0:
		_cast_timer = randf_range(2.4, 3.2)
		_cast_orb_fan(dir)

func _cast_orb_fan(dir: Vector3) -> void:
	if not bullet_scene: return
	var parent = _get_bullets_node()
	var base_ang = atan2(dir.z, dir.x)
	var count = 5
	var spread = 0.34 # amplio espacio entre orbes
	var half = (count - 1) * 0.5
	for i in range(count):
		var a = base_ang + (i - half) * spread
		var b = bullet_scene.instantiate() as Bullet
		parent.add_child(b)
		b.global_position = Vector3(global_position.x, Bullet.BULLET_Y, global_position.z)
		b.setup(Vector3(cos(a), 0, sin(a)), true, 8.2, 1, "mage_orb")
	SoundManager.play_laser()
