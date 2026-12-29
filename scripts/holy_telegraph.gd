extends Node3D
class_name HolyTelegraph

# ==============================================================================
# PILAR DE LUZ CELESTIAL 3D (TELEGRAPH EN SUELO + COLUMNA DIVINA VERTICAL)
# ==============================================================================

var radius: float = 4.2
var delay: float = 1.25
var timer: float = 0.0
var damage: int = 2
var has_struck: bool = false

var _outer_ring: MeshInstance3D = null
var _outer_mat: StandardMaterial3D = null
var _inner_disc: MeshInstance3D = null
var _inner_mat: StandardMaterial3D = null

func setup(p_pos: Vector3, p_radius: float = 4.2, p_delay: float = 1.25, p_damage: int = 2) -> void:
	global_position = Vector3(p_pos.x, 0.04, p_pos.z)
	radius = p_radius
	delay = p_delay
	damage = p_damage

	# Anillo exterior de advertencia dorado
	_outer_ring = MeshInstance3D.new()
	var tm = TorusMesh.new()
	tm.inner_radius = maxf(0.1, radius - 0.22)
	tm.outer_radius = radius
	tm.rings = 24
	tm.ring_segments = 4
	_outer_ring.mesh = tm
	_outer_mat = PS2Materials.make_unshaded_unique(Color(1.0, 0.85, 0.22, 0.85), true)
	_outer_ring.material_override = _outer_mat
	add_child(_outer_ring)

	# Disco interior expansivo carmesí
	_inner_disc = MeshInstance3D.new()
	var cm = CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 1.0
	cm.height = 0.02
	cm.radial_segments = 20
	_inner_disc.mesh = cm
	_inner_mat = PS2Materials.make_unshaded_unique(Color(1.0, 0.16, 0.30, 0.32), true)
	_inner_disc.material_override = _inner_mat
	_inner_disc.scale = Vector3(0.05, 1.0, 0.05)
	add_child(_inner_disc)

func _process(delta: float) -> void:
	if has_struck:
		return
	timer += delta
	var progress = clampf(timer / delay, 0.0, 1.0)
	var pulse = 0.65 + sin(timer * 20.0) * 0.35
	if _outer_mat:
		_outer_mat.albedo_color.a = 0.45 + pulse * 0.45
	if _inner_disc:
		var r = maxf(0.05, radius * progress)
		_inner_disc.scale = Vector3(r, 1.0, r)
	if _inner_mat:
		_inner_mat.albedo_color.a = 0.18 + progress * 0.42
	if timer >= delay:
		_strike()

func _strike() -> void:
	has_struck = true
	SoundManager.play_laser()
	if is_instance_valid(_outer_ring):
		_outer_ring.visible = false
	if is_instance_valid(_inner_disc):
		_inner_disc.visible = false

	# Colosal columna de luz celestial bajando del cielo
	var beam = MeshInstance3D.new()
	var bm = CylinderMesh.new()
	bm.top_radius = radius * 0.92
	bm.bottom_radius = radius * 0.92
	bm.height = 28.0
	bm.radial_segments = 14
	beam.mesh = bm
	var bmat = PS2Materials.make_unshaded_unique(Color(1.0, 0.95, 0.55, 0.92), true)
	beam.material_override = bmat
	beam.position = Vector3(0, 14.0, 0)
	add_child(beam)

	var core = MeshInstance3D.new()
	var cm = CylinderMesh.new()
	cm.top_radius = radius * 0.48
	cm.bottom_radius = radius * 0.48
	cm.height = 28.0
	cm.radial_segments = 10
	core.mesh = cm
	var cmat = PS2Materials.make_unshaded_unique(Color(1.0, 1.0, 1.0, 0.95), true)
	core.material_override = cmat
	core.position = Vector3(0, 14.0, 0)
	add_child(core)

	# Daño al jugador en plano XZ
	if is_instance_valid(Main.player_ref):
		var p = Main.player_ref.global_position
		var dist_xz = Vector2(global_position.x - p.x, global_position.z - p.z).length()
		if dist_xz <= radius:
			var away := Vector3(p.x - global_position.x, 0.0, p.z - global_position.z)
			Main.player_ref.take_damage(damage, away.normalized() if away.length_squared() > 0.001 else Vector3.ZERO)

	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(bmat, "albedo_color:a", 0.0, 0.36)
	tw.tween_property(cmat, "albedo_color:a", 0.0, 0.28)
	tw.tween_property(beam, "scale:x", 0.1, 0.36)
	tw.tween_property(beam, "scale:z", 0.1, 0.36)
	tw.chain().tween_callback(queue_free)
