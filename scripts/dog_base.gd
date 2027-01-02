extends CharacterBody3D
class_name DogBase

# ==============================================================================
# CLASE BASE DE PERROS ENEMIGOS 3D LOW-POLY (ESTILO PS2 DARK FANTASY)
# ==============================================================================

signal died(dog_instance: Node3D)

# +30% de vida base para todos los perros normales y elites (jefes no incluidos)
const HP_MULT: float = 1.3
# Friccion del retroceso recibido (unidades/s^2): con impulso 7 recorre ~0.82 unidades
const KB_FRICTION: float = 30.0
const KB_MAX_SPEED: float = 12.0

@export var max_hp: int = 7
var hp: int = 7
var _base_max_hp: int = 7      # vida base de la subclase (sin multiplicadores)
var _wave_hp_bonus: int = 0    # bonificacion plana acumulada por oleada

var target: Node3D = null
var skin_index: int = 0
var walk_time: float = 0.0
var flash_time: float = 0.0
var is_dead: bool = false
var _knockback_vel: Vector3 = Vector3.ZERO
var _kb_resist: float = 1.0

var visuals: Node3D = null
var dog_rig: Dictionary = {}
var _body_mat: StandardMaterial3D = null
var _base_body_col: Color = Color.WHITE
var _is_elite: bool = false

# Barra de vida flotante 3D (billboard hacia la cámara)
var _hp_bar_root: Node3D = null
var _hp_fill_mesh: MeshInstance3D = null
const HP_BAR_W: float = 1.15

const SKIN_IDS = ["dog_golden", "dog_dalmatian", "dog_boxer", "dog_husky"]

func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 4
	collision_mask = 1 | 8
	_base_max_hp = max_hp
	_wave_hp_bonus = 0
	max_hp = _calc_scaled_hp()
	hp = max_hp
	skin_index = randi() % SKIN_IDS.size()

	dog_rig = MeshFactory3D.build_dog_rig(SKIN_IDS[skin_index])
	preload("res://scripts/monster_skins.gd").apply(get_script().resource_path.get_file().get_basename(), dog_rig)
	visuals = dog_rig["root"]
	_body_mat = dog_rig["body_mat"]
	_base_body_col = dog_rig["base_body_col"]
	add_child(visuals)

	_build_hp_bar()
	_update_hp_bar()

	var sprite := preload("res://scripts/enemy_sprite.gd").new()
	sprite.setup(self)
	add_child(sprite)

static var _hp_border_mesh: QuadMesh = null
static var _hp_trough_mesh: QuadMesh = null
static var _hp_fg_mesh: QuadMesh = null
static var _hp_border_mat: StandardMaterial3D = null
static var _hp_trough_mat: StandardMaterial3D = null
static var _hp_fill_normal_mat: StandardMaterial3D = null
static var _hp_fill_low_mat: StandardMaterial3D = null
static var _hp_fill_elite_mat: StandardMaterial3D = null

static func warm_up_hp_bar() -> void:
	if _hp_border_mesh == null:
		_hp_border_mesh = QuadMesh.new()
		_hp_border_mesh.size = Vector2(HP_BAR_W + 0.12, 0.24)
	if _hp_trough_mesh == null:
		_hp_trough_mesh = QuadMesh.new()
		_hp_trough_mesh.size = Vector2(HP_BAR_W, 0.14)
	if _hp_fg_mesh == null:
		_hp_fg_mesh = QuadMesh.new()
		_hp_fg_mesh.size = Vector2(HP_BAR_W, 0.14)
	if _hp_border_mat == null:
		_hp_border_mat = PS2Materials.make_unshaded(Color(0.03, 0.02, 0.04, 1.0))
	if _hp_trough_mat == null:
		_hp_trough_mat = PS2Materials.make_unshaded(Color(0.22, 0.05, 0.08, 1.0))
	if _hp_fill_normal_mat == null:
		_hp_fill_normal_mat = PS2Materials.make_unshaded(Color("#e82c4a"))
	if _hp_fill_low_mat == null:
		_hp_fill_low_mat = PS2Materials.make_unshaded(Color("#ff5a36"))
	if _hp_fill_elite_mat == null:
		_hp_fill_elite_mat = PS2Materials.make_unshaded(Color("#e8b648"))

func _build_hp_bar() -> void:
	warm_up_hp_bar()
	# Gira para mirar siempre a la cámara, SIN billboard shader:
	# así scale.x siempre refleja EXACTAMENTE el % de vida restante (billboard_keep_scale=false antes lo ignoraba!)
	_hp_bar_root = preload("res://scripts/face_camera.gd").new()
	_hp_bar_root.name = "HPBar3D"
	_hp_bar_root.position = Vector3(0.0, 1.62, 0.0)
	add_child(_hp_bar_root)

	var border = MeshInstance3D.new()
	border.mesh = _hp_border_mesh
	border.material_override = _hp_border_mat
	border.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hp_bar_root.add_child(border)

	var trough = MeshInstance3D.new()
	trough.mesh = _hp_trough_mesh
	trough.material_override = _hp_trough_mat
	trough.position = Vector3(0.0, 0.0, 0.008)
	trough.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hp_bar_root.add_child(trough)

	_hp_fill_mesh = MeshInstance3D.new()
	_hp_fill_mesh.mesh = _hp_fg_mesh
	_hp_fill_mesh.material_override = _hp_fill_normal_mat
	_hp_fill_mesh.position = Vector3(0.0, 0.0, 0.018)
	_hp_fill_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hp_bar_root.add_child(_hp_fill_mesh)

func _update_hp_bar() -> void:
	if not is_instance_valid(_hp_fill_mesh):
		return
	var ratio = clampf(float(hp) / float(max(1, max_hp)), 0.0, 1.0)
	# con la vida llena no se dibuja la barra (los elite sí la muestran)
	_hp_bar_root.visible = _is_elite or ratio < 1.0
	_hp_fill_mesh.visible = ratio > 0.0
	_hp_fill_mesh.scale.x = maxf(0.001, ratio)
	_hp_fill_mesh.position.x = -HP_BAR_W * 0.5 * (1.0 - ratio)
	if _is_elite:
		_hp_fill_mesh.material_override = _hp_fill_elite_mat
	elif ratio <= 0.45:
		_hp_fill_mesh.material_override = _hp_fill_low_mat
	else:
		_hp_fill_mesh.material_override = _hp_fill_normal_mat

# Vida final = (base + bonus de oleada) * (x3 si es elite) * 1.30 (+30% global).
func _calc_scaled_hp() -> int:
	var elite_mult: float = 3.0 if _is_elite else 1.0
	return int(round(float(_base_max_hp + _wave_hp_bonus) * elite_mult * HP_MULT))

func make_elite() -> void:
	_is_elite = true
	max_hp = _calc_scaled_hp()
	hp = max_hp
	_kb_resist = 0.72   # los elites son mas pesados: retroceden menos
	if is_instance_valid(visuals):
		visuals.scale = Vector3.ONE * 1.45
	if is_instance_valid(_hp_bar_root):
		_hp_bar_root.position.y = 2.15
	_base_body_col = Color(0.76, 0.56, 0.12)
	_body_mat = PS2Materials.make_flat_mat(_base_body_col, 0.85, 0.1, Color(0.35, 0.22, 0.02), 0.35)
	if dog_rig.has("torso"):
		dog_rig["torso"].material_override = _body_mat
	_update_hp_bar()

func update_target() -> void:
	if not is_instance_valid(target):
		target = Main.player_ref

func update_facing(delta: float = 0.016) -> void:
	if is_instance_valid(target) and is_instance_valid(visuals):
		var to_t = target.global_position - global_position
		to_t.y = 0.0
		if to_t.length_squared() > 0.01:
			# Modelo del perro apunta -Z hacia el frente
			var yaw = atan2(-to_t.x, -to_t.z)
			visuals.rotation.y = lerp_angle(visuals.rotation.y, yaw, minf(1.0, delta * 10.0))

func animate_trot(delta: float, is_moving: bool) -> void:
	if dog_rig.is_empty():
		return
	var body: Node3D = dog_rig["body"]
	var fl: Node3D = dog_rig["leg_fl"]
	var fr: Node3D = dog_rig["leg_fr"]
	var bl: Node3D = dog_rig["leg_bl"]
	var br: Node3D = dog_rig["leg_br"]
	var tail: Node3D = dog_rig["tail"]
	if is_moving:
		walk_time += delta * 14.0
		body.position.y = 0.58 + absf(sin(walk_time)) * 0.10
		fl.rotation.x = sin(walk_time) * 0.65
		br.rotation.x = sin(walk_time) * 0.65
		fr.rotation.x = -sin(walk_time) * 0.65
		bl.rotation.x = -sin(walk_time) * 0.65
		tail.rotation.y = sin(walk_time * 1.1) * 0.45
	else:
		body.position.y = 0.58
		fl.rotation.x = 0.0; fr.rotation.x = 0.0; bl.rotation.x = 0.0; br.rotation.x = 0.0

func process_flash(delta: float) -> void:
	if flash_time > 0.0:
		flash_time -= delta
		if flash_time <= 0.0 and dog_rig.has("torso"):
			dog_rig["torso"].material_override = _body_mat

# Retroceso al ser golpeado (espadazo de Diamond, estilo Minecraft): impulso que
# empuja al perro hacia atras y lo aturde brevemente mientras se desliza.
func apply_knockback(impulse: Vector3) -> void:
	if is_dead:
		return
	impulse.y = 0.0
	_knockback_vel = (_knockback_vel + impulse * _kb_resist).limit_length(KB_MAX_SPEED)

func _is_knocked_back() -> bool:
	return _knockback_vel.length_squared() > 0.04

# Llamar al inicio de _physics_process de cada subclase.
func _tick_knockback(delta: float) -> void:
	if _knockback_vel.length_squared() <= 0.0001:
		_knockback_vel = Vector3.ZERO
		return
	move_and_collide(_knockback_vel * delta)
	global_position.y = 0.0
	_knockback_vel = _knockback_vel.move_toward(Vector3.ZERO, KB_FRICTION * delta)

func apply_wave_scaling(hp_bonus: int, speed_multiplier: float) -> void:
	_wave_hp_bonus += hp_bonus
	max_hp = _calc_scaled_hp()
	hp = max_hp
	if "speed" in self:
		set("speed", get("speed") * speed_multiplier)
	_update_hp_bar()

func take_damage(amount: int) -> void:
	if is_dead:
		return
	amount = preload("res://scripts/perks.gd").damage(self, amount)
	hp = max(0, hp - amount)
	preload("res://scripts/efectos_tier.gd").impacto(self)
	flash_time = 0.11
	if dog_rig.has("torso"):
		dog_rig["torso"].material_override = PS2Materials.get_flash_mat()
	_update_hp_bar()
	preload("res://scripts/juice.gd").hit(self, visuals, hp <= 0)

	if hp <= 0:
		is_dead = true
		preload("res://scripts/perks.gd").killed(self)
		set_deferred("collision_layer", 0)
		set_deferred("collision_mask", 0)
		SoundManager.play_enemy_death()
		SoundManager.play_gore_splat()
		GoreEffect.spawn_dog_gore(self, global_position)
		died.emit(self)
		queue_free.call_deferred()
