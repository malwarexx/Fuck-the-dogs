extends CharacterBody3D
class_name BossAngel

# ==============================================================================
# JEFE 1 (OLA 20): "The Ar-CANgel" — SERAFÍN CANINO GÓTICO 3D LOW-POLY PS2
# 3 Fases con barras independientes (120 / 160 / 220) y escudo (50% / 70% / 85%)
# ==============================================================================

signal hp_changed(current_hp: int, max_hp: int, phase: int)
signal phase_transition_started(next_phase: int)
signal boss_defeat_started(boss_instance: Node3D)

@onready var bullet_scene: PackedScene = load("res://scenes/bullet.tscn")   # load, no preload: evita el ciclo que la dejaba vacía
const HolyTelegraphClass = preload("res://scripts/holy_telegraph.gd")

const PHASE_HPS: Array[int] = [120, 160, 220]

var phase: int = 1
var max_hp: int = 120
var hp: int = 120

var time_alive: float = 0.0
var flash_time: float = 0.0
var is_dying: bool = false
var is_defeated: bool = false
var is_invulnerable: bool = false
var is_cinematic: bool = false
var is_angry_cinematic: bool = false
var damage_buffer: float = 0.0

var rig: Dictionary = {}
var visuals: Node3D = null
var _bullets_node: Node3D = null
var _aura_pool: MeshInstance3D = null
var _aura_mat: StandardMaterial3D = null

var timer_radial: float = 1.0
var timer_feather: float = 0.8
var timer_telegraph: float = 2.0
var timer_spiral: float = 0.0
var spiral_angle: float = 0.0
var _phase_ring_alt: bool = false
var timer_dash: float = 5.0
var is_dashing: bool = false
var dash_target: Vector3 = Vector3.ZERO

func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 4
	collision_mask = 1 | 8

	max_hp = PHASE_HPS[0]
	hp = max_hp

	rig = MeshFactory3D.build_boss_angel_rig()
	visuals = rig["root"]
	add_child(visuals)

	# Halo luminoso falso en el suelo bajo el jefe (0 coste de luz dinámica!)
	_aura_pool = MeshInstance3D.new()
	var pm = PlaneMesh.new()
	pm.size = Vector2(7.0, 7.0)
	_aura_pool.mesh = pm
	_aura_mat = PS2Materials.make_unshaded_unique(Color(0.22, 0.92, 1.0, 0.25), true)
	_aura_mat.albedo_texture = PS2Materials.get_texture("shadow_blob")
	_aura_pool.material_override = _aura_mat
	_aura_pool.position = Vector3(0.0, 0.04, 0.0)
	add_child(_aura_pool)

	var col = CollisionShape3D.new()
	var shape = SphereShape3D.new()
	shape.radius = 1.45
	col.shape = shape
	col.position = Vector3(0.0, 1.85, 0.0)
	add_child(col)

	hp_changed.emit(hp, max_hp, phase)

func _get_bullets_node() -> Node3D:
	if not is_instance_valid(_bullets_node):
		if has_meta("bullets_node"):
			_bullets_node = get_meta("bullets_node")
		else:
			_bullets_node = get_parent()
	return _bullets_node

func _physics_process(delta: float) -> void:
	if is_dying:
		return
	time_alive += delta
	_process_flash(delta)
	_animate_visuals(delta)

	if is_cinematic:
		return

	var shield_mat: StandardMaterial3D = rig["shield_mat"]
	var shield: Node3D = rig["shield"]
	if is_invulnerable:
		shield_mat.albedo_color.a = 0.36 + sin(time_alive * 22.0) * 0.18
		shield.scale = Vector3.ONE * (1.12 + sin(time_alive * 14.0) * 0.08)
		return
	else:
		shield_mat.albedo_color.a = 0.11 + sin(time_alive * 4.0) * 0.05
		shield.scale = Vector3.ONE

	# Flotación majestuosa sobre el norte de la Catedral del Limbo (ampliada)
	if not is_dashing:
		var hover_x = sin(time_alive * 0.90) * 8.6
		var hover_z = -5.4 + cos(time_alive * 1.40) * 2.2
		global_position = global_position.lerp(Vector3(hover_x, 0.0, hover_z), minf(1.0, delta * 2.4))
	else:
		global_position = global_position.move_toward(dash_target, delta * 18.0)
		if global_position.distance_to(dash_target) < 0.7:
			is_dashing = false
			timer_dash = randf_range(4.2, 6.8)

	match phase:
		1: _process_phase_1(delta)
		2: _process_phase_2(delta)
		3: _process_phase_3(delta)

func set_angry_eyes(angry: bool) -> void:
	is_angry_cinematic = angry
	var eye_mat: StandardMaterial3D = rig.get("eye_mat")
	var fury: Node3D = rig.get("fury_group")
	if eye_mat:
		if angry or phase == 3:
			eye_mat.albedo_color = Color(1.0, 0.14, 0.24)
		elif phase == 2:
			eye_mat.albedo_color = Color(1.0, 0.88, 0.22)
		else:
			eye_mat.albedo_color = Color(0.15, 0.96, 1.0)
	if fury:
		fury.visible = (angry or phase == 3) and not is_defeated
	if _aura_mat:
		var c = Color(1.0, 0.16, 0.28, 0.28) if (angry or phase == 3) else (Color(1.0, 0.84, 0.24, 0.26) if phase == 2 else Color(0.22, 0.92, 1.0, 0.25))
		_aura_mat.albedo_color = c

func enter_defeat_pose() -> void:
	is_defeated = true
	is_cinematic = true
	is_invulnerable = true
	damage_buffer = 0.0
	var fury: Node3D = rig.get("fury_group")
	if fury: fury.visible = false
	var eye_mat: StandardMaterial3D = rig.get("eye_mat")
	if eye_mat: eye_mat.albedo_color = Color(0.45, 0.10, 0.14)

	var tw = create_tween()
	tw.set_parallel(true)
	var target_x = clampf(global_position.x * 0.25, -2.0, 2.0)
	var target_z = clampf(global_position.z, -4.2, -1.2)
	tw.tween_property(self, "global_position", Vector3(target_x, 0.0, target_z), 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var sm: StandardMaterial3D = rig.get("shield_mat")
	if sm: tw.tween_property(sm, "albedo_color:a", 0.0, 0.4)

func _animate_visuals(delta: float) -> void:
	if rig.is_empty():
		return
	var body: Node3D = rig["body"]
	var wing_l: Node3D = rig["wing_l"]
	var wing_r: Node3D = rig["wing_r"]
	var halo: Node3D = rig["halo"]

	if is_defeated:
		body.position.y = lerpf(body.position.y, 1.15, delta * 3.0)
		body.rotation.x = lerpf(body.rotation.x, 0.22, delta * 3.0)
		body.rotation.z = sin(time_alive * 6.5) * 0.05
		wing_l.rotation.z = -0.58 + sin(time_alive * 3.0) * 0.04
		wing_r.rotation.z = 0.58 - sin(time_alive * 3.0) * 0.04
		halo.rotation.y += delta * 0.5
		halo.position.y = 2.05
		return

	var wing_spd = 5.5 if phase == 1 else (8.5 if phase == 2 else 11.5)
	var flap = sin(time_alive * wing_spd) * 0.36
	wing_l.rotation.y = 0.15 + flap * 0.55
	wing_r.rotation.y = -0.15 - flap * 0.55
	wing_l.rotation.z = flap * 0.45
	wing_r.rotation.z = -flap * 0.45

	body.position.y = 1.85 + sin(time_alive * 2.6) * 0.22
	halo.position.y = 2.38 + sin(time_alive * 3.5) * 0.12
	halo.rotation.y += delta * (1.4 if phase < 3 else 3.2)

	var tilt = sin(time_alive * 0.95) * 0.10
	visuals.rotation.z = lerp_angle(visuals.rotation.z, tilt, delta * 5.0)

func _process_flash(delta: float) -> void:
	if flash_time > 0.0:
		flash_time -= delta
		if flash_time <= 0.0:
			var am: StandardMaterial3D = rig.get("armor_mat")
			if am:
				am.emission_enabled = false

# ==============================================================================
# FASES DE ATAQUE (ESPACIADO MÁS AMPLIO Y LEGIBLE ENTRE BALAS)
# ==============================================================================
func _process_phase_1(delta: float) -> void:
	timer_radial -= delta
	if timer_radial <= 0.0:
		timer_radial = 2.35
		_fire_radial_ring(14, 7.6, "holy_orb", 1)

	timer_feather -= delta
	if timer_feather <= 0.0:
		timer_feather = 1.45
		_fire_aimed_feather_fan(3, 12.2)

	timer_telegraph -= delta
	if timer_telegraph <= 0.0:
		timer_telegraph = 3.8
		_spawn_giant_telegraph(4.6, 1.35)

func _process_phase_2(delta: float) -> void:
	timer_radial -= delta
	if timer_radial <= 0.0:
		timer_radial = 2.8
		_phase_ring_alt = not _phase_ring_alt
		var count = 12
		var off = 0.0 if _phase_ring_alt else (TAU / count * 0.5)
		_fire_radial_ring(count, 6.4, "holy_orb", 1, off)

	timer_feather -= delta
	if timer_feather <= 0.0:
		timer_feather = 1.85
		_fire_aimed_feather_fan(3, 10.2)

	timer_spiral -= delta
	if timer_spiral <= 0.0:
		timer_spiral = 0.22
		spiral_angle += 0.14
		for k in range(4):
			_fire_bullet_at_angle(spiral_angle + k * PI * 0.5, 6.8, "holy_orb", 1)

	timer_telegraph -= delta
	if timer_telegraph <= 0.0:
		timer_telegraph = 3.8
		_spawn_giant_telegraph(5.0, 1.35)

func _process_phase_3(delta: float) -> void:
	timer_spiral -= delta
	if timer_spiral <= 0.0:
		timer_spiral = 0.145
		spiral_angle += 0.24
		for k in range(4):
			_fire_bullet_at_angle(spiral_angle + k * PI * 0.5, 8.2, "holy_orb_crimson", 1)

	timer_radial -= delta
	if timer_radial <= 0.0:
		timer_radial = 2.7
		_fire_radial_ring(14, 7.2, "holy_orb_crimson", 1, randf_range(0, TAU))

	timer_dash -= delta
	if timer_dash <= 0.0 and not is_dashing:
		is_dashing = true
		var tx = -14.0 if global_position.x > 0.0 else 14.0
		dash_target = Vector3(tx, 0.0, randf_range(-7.0, 2.0))
		SoundManager.play_laser()
		_fire_radial_ring(16, 9.8, "holy_feather", 1)

	timer_telegraph -= delta
	if timer_telegraph <= 0.0:
		timer_telegraph = 3.2
		_spawn_giant_telegraph(5.5, 1.2)

func _fire_radial_ring(count: int, spd: float, p_type: String, dmg: int, base_angle: float = 0.0) -> void:
	if not bullet_scene: return
	var parent = _get_bullets_node()
	var step = TAU / count
	for i in range(count):
		var ang = base_angle + i * step
		var dir = Vector3(cos(ang), 0.0, sin(ang))
		var b = bullet_scene.instantiate() as Bullet
		parent.add_child(b)
		b.global_position = Vector3(global_position.x, Bullet.BULLET_Y, global_position.z)
		b.setup(dir, true, spd, dmg, p_type)
	SoundManager.play_bow_shoot()

func _fire_bullet_at_angle(angle: float, spd: float, p_type: String, dmg: int) -> void:
	if not bullet_scene: return
	var parent = _get_bullets_node()
	var dir = Vector3(cos(angle), 0.0, sin(angle))
	var b = bullet_scene.instantiate() as Bullet
	parent.add_child(b)
	b.global_position = Vector3(global_position.x, Bullet.BULLET_Y, global_position.z)
	b.setup(dir, true, spd, dmg, p_type)

func _fire_aimed_feather_fan(count: int, spd: float) -> void:
	if not bullet_scene or not is_instance_valid(Main.player_ref): return
	var aim = Main.player_ref.global_position - global_position
	aim.y = 0.0
	if aim.length_squared() < 0.001: aim = Vector3(0, 0, 1)
	var base_ang = atan2(aim.z, aim.x)
	var spread = 0.25
	var parent = _get_bullets_node()
	var half = (count - 1) * 0.5
	for i in range(count):
		var ang = base_ang + (i - half) * spread
		var dir = Vector3(cos(ang), 0.0, sin(ang))
		var b = bullet_scene.instantiate() as Bullet
		parent.add_child(b)
		b.global_position = Vector3(global_position.x, Bullet.BULLET_Y, global_position.z)
		b.setup(dir, true, spd, 1, "holy_feather")
	SoundManager.play_bow_shoot()

func _spawn_giant_telegraph(p_radius: float, p_delay: float) -> void:
	if not is_instance_valid(Main.player_ref): return
	var p = Main.player_ref.global_position
	p.x = clampf(p.x, -17.0, 17.0)
	p.z = clampf(p.z, -10.5, 10.5)
	var parent = _get_bullets_node()
	var tele = HolyTelegraphClass.new()
	parent.add_child(tele)
	tele.setup(p, p_radius, p_delay, 2)

func take_damage(amount: int) -> void:
	if is_dying or is_invulnerable or is_cinematic:
		return
	preload("res://scripts/efectos_tier.gd").impacto(self)
	var _pl = Main.player_ref
	if is_instance_valid(_pl):
		var _dmg_stat := int(Progression.get_data(_pl.character_id).get("dmg", 0))
		if _dmg_stat > 0:
			amount = int(round(float(amount) * (1.0 + 0.07 * float(_dmg_stat))))
	var mult = 0.50 if phase == 1 else (0.30 if phase == 2 else 0.15)
	damage_buffer += amount * mult
	if damage_buffer < 1.0:
		_trigger_hit_flash(0.04)
		SoundManager.play_hit()
		return
	var eff = int(damage_buffer)
	damage_buffer -= eff
	hp = max(0, hp - eff)
	_trigger_hit_flash(0.08)
	hp_changed.emit(hp, max_hp, phase)
	SoundManager.play_hit()

	if hp <= 0:
		damage_buffer = 0.0
		if phase < 3:
			call_deferred("_start_phase_transition", phase + 1)
		else:
			call_deferred("_start_defeat_cinematic")

func _trigger_hit_flash(dur: float) -> void:
	flash_time = dur
	var am: StandardMaterial3D = rig.get("armor_mat")
	if am:
		am.emission_enabled = true
		am.emission = Color.WHITE
		am.emission_energy_multiplier = 1.4

func _start_defeat_cinematic() -> void:
	if is_defeated or is_dying:
		return
	is_defeated = true
	is_invulnerable = true
	is_cinematic = true
	damage_buffer = 0.0
	var parent = _get_bullets_node()
	if is_instance_valid(parent):
		for b in parent.get_children():
			if b != self and b.has_method("despawn"):
				b.despawn()
	boss_defeat_started.emit(self)

func _start_phase_transition(next_p: int) -> void:
	is_invulnerable = true
	damage_buffer = 0.0
	SoundManager.play_laser()
	phase_transition_started.emit(next_p)

	var parent = _get_bullets_node()
	if is_instance_valid(parent):
		for b in parent.get_children():
			if b != self and b.has_method("despawn"):
				b.despawn()

	var wm: StandardMaterial3D = rig.get("wing_mat")
	var hm: StandardMaterial3D = rig.get("halo_mat")
	var sm: StandardMaterial3D = rig.get("shield_mat")
	if next_p == 2:
		if wm: wm.albedo_color = Color(1.0, 0.88, 0.34)
		if sm: sm.albedo_color = Color(1.0, 0.82, 0.22, 0.28)
	elif next_p == 3:
		if wm:
			wm.albedo_color = Color(0.95, 0.18, 0.32)
			wm.emission = Color(0.55, 0.04, 0.12)
		if hm: hm.albedo_color = Color(1.0, 0.16, 0.32)
		if sm: sm.albedo_color = Color(1.0, 0.18, 0.35, 0.28)

	phase = next_p
	set_angry_eyes(false)

	await get_tree().create_timer(2.0).timeout
	max_hp = PHASE_HPS[phase - 1]
	hp = max_hp
	is_invulnerable = false
	hp_changed.emit(hp, max_hp, phase)

	if phase == 2:
		timer_spiral = 0.5; timer_radial = 1.2; timer_feather = 1.8; timer_telegraph = 3.5
	elif phase == 3:
		timer_spiral = 0.4; timer_radial = 1.0; timer_dash = 3.5; timer_telegraph = 2.8
