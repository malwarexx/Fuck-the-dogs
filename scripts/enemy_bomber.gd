extends DogBase
class_name EnemyBomber

# ==============================================================================
# CACHORRO PESTE (BOMBER): Corre rápido, se infla y explota en 8 orbes radiales
# ==============================================================================

@export var speed: float = 6.2
@onready var bullet_scene: PackedScene = load("res://scenes/bullet.tscn")   # load, no preload: evita el ciclo que la dejaba vacía
var _fusing: bool = false
var _fuse_timer: float = 0.65
var _ring: MeshInstance3D = null
var _ring_mat: StandardMaterial3D = null
var _sack: Node3D = null
var _bullets_node: Node3D = null

func _ready() -> void:
	max_hp = 7
	super._ready()
	if is_instance_valid(visuals):
		visuals.scale = Vector3.ONE * 0.85
	if dog_rig.has("body"):
		_sack = MeshFactory3D.build_bomber_sack_mesh()
		_sack.position = Vector3(0, 0.42, 0.08)
		dog_rig["body"].add_child(_sack)

	_ring = MeshInstance3D.new()
	var tm = TorusMesh.new(); tm.inner_radius = 2.6; tm.outer_radius = 2.8; tm.rings = 16; tm.ring_segments = 4
	_ring.mesh = tm
	_ring_mat = PS2Materials.make_unshaded_unique(Color(0.62, 1.0, 0.22, 0.55), true)
	_ring.material_override = _ring_mat
	_ring.position.y = 0.06
	_ring.visible = false
	add_child(_ring)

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

	var to_p = target.global_position - global_position
	to_p.y = 0.0
	var dist = to_p.length()

	if _fusing:
		velocity = Vector3.ZERO
		_fuse_timer -= delta
		var pulse = 1.0 + sin(_fuse_timer * 35.0) * 0.18
		if is_instance_valid(_sack): _sack.scale = Vector3.ONE * (1.28 * pulse)
		if _ring_mat: _ring_mat.albedo_color.a = 0.4 + absf(sin(_fuse_timer * 28.0)) * 0.5
		if _fuse_timer <= 0.0:
			_explode()
		return

	update_facing(delta)
	velocity = (to_p.normalized() if dist > 0.001 else Vector3.FORWARD) * speed
	move_and_slide()
	global_position.y = 0.0
	animate_trot(delta * 1.4, true)

	if dist < 2.9:
		_fusing = true
		_ring.visible = true

func _explode() -> void:
	if is_dead: return
	is_dead = true
	if is_instance_valid(target) and global_position.distance_to(target.global_position) <= 2.9:
		var away = target.global_position - global_position
		away.y = 0.0
		target.take_damage(2, away.normalized() if away.length_squared() > 0.001 else Vector3.ZERO, self)
	if bullet_scene:
		var parent = _get_bullets_node()
		for i in range(8):
			var a = i * (TAU / 8.0)
			var b = bullet_scene.instantiate() as Bullet
			parent.add_child(b)
			b.global_position = Vector3(global_position.x, Bullet.BULLET_Y, global_position.z)
			b.setup(Vector3(cos(a), 0, sin(a)), true, 8.8, 1, "plague_orb")
	SoundManager.play_gib_explosion()
	GoreEffect.spawn_dog_gore(self, global_position)
	died.emit(self)
	queue_free()
