extends RefCounted
# Efectos de ataque según el nivel: 0 basurita, 1 chispas, 2 imponente
const Tier = preload("res://scripts/armas_tier.gd")
const COLOR := {"cat": Color(1.0, 0.35, 0.8), "pelu": Color(1.0, 0.65, 0.3), "negro": Color(0.4, 1.0, 0.8),
	"mago": Color(0.65, 0.45, 1.0), "catknight": Color(0.35, 0.85, 1.0)}
const MAXIMO := 36   # piezas vivas a la vez, para no ahogar la compu

static var _vivas := 0
static var _cubo: BoxMesh = null
static var _anillo: TorusMesh = null
static var _mats := {}

static func _pieza(escena: Node, pos: Vector3, tam: Vector3, color: Color, malla: Mesh = null) -> MeshInstance3D:
	if _vivas >= MAXIMO:
		return null
	if _cubo == null:
		_cubo = BoxMesh.new()
		_anillo = TorusMesh.new()
		_anillo.inner_radius = 0.82
		_anillo.outer_radius = 1.0
		_anillo.rings = 16
		_anillo.ring_segments = 4
	if not _mats.has(color):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = color
		_mats[color] = m
	var mi := MeshInstance3D.new()
	mi.mesh = malla if malla != null else _cubo
	mi.material_override = _mats[color]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	escena.add_child(mi)
	mi.global_position = pos
	mi.scale = tam
	_vivas += 1
	mi.tree_exited.connect(func(): _vivas -= 1)
	return mi

static func _volar(mi: MeshInstance3D, destino: Vector3, escala: Vector3, dura: float) -> void:
	if mi == null:
		return
	var tw := mi.create_tween().set_parallel(true)
	tw.tween_property(mi, "global_position", destino, dura).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(mi, "scale", escala, dura).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(mi.queue_free)

# fuerza: 0.5 al disparar, 1.0 al golpear
static func lanzar(escena: Node, pos: Vector3, clase: String, nivel: int, fuerza: float) -> void:
	if escena == null or Ajustes.particulas == 0:
		return
	var color: Color = COLOR.get(clase, Color.WHITE)
	match Tier.tier(nivel):
		0:   # dos migajas tristes que se caen al piso
			for i in 2:
				var p := pos + Vector3(randf_range(-0.1, 0.1), 0, randf_range(-0.1, 0.1))
				_volar(_pieza(escena, p, Vector3.ONE * 0.08, Color(0.48, 0.40, 0.30)),
					Vector3(p.x + randf_range(-0.25, 0.25), 0.05, p.z + randf_range(-0.25, 0.25)), Vector3.ONE * 0.03, 0.4)
		1:
			for i in 6:
				var d := Vector3(cos(i * TAU / 6.0), randf_range(-0.2, 0.7), sin(i * TAU / 6.0)) * 0.8 * fuerza
				_volar(_pieza(escena, pos, Vector3.ONE * 0.13, color), pos + d, Vector3.ONE * 0.01, 0.25)
		2:
			for i in (14 if Ajustes.particulas == 2 else 7):
				var d := Vector3(randf_range(-1, 1), randf_range(-0.3, 1.3), randf_range(-1, 1)).normalized() * 2.2 * fuerza
				_volar(_pieza(escena, pos, Vector3.ONE * randf_range(0.15, 0.28), color if i % 3 else Color(1.0, 0.9, 0.35)),
					pos + d, Vector3.ONE * 0.01, 0.4)
			var aro := _pieza(escena, Vector3(pos.x, 0.12, pos.z), Vector3.ONE * 0.2, color, _anillo)
			_volar(aro, Vector3(pos.x, 0.12, pos.z), Vector3(2.6, 0.2, 2.6) * fuerza, 0.35)
			if fuerza >= 1.0:   # columna de luz en el golpe
				_volar(_pieza(escena, pos + Vector3(0, 1.2, 0), Vector3(0.35, 3.2, 0.35), Color(1.0, 0.95, 0.7)),
					pos + Vector3(0, 1.8, 0), Vector3(0.01, 4.0, 0.01), 0.28)

# golpe sobre un enemigo (con respiro, porque rayos y auras pegan muchas veces por segundo)
static func impacto(enemigo: Node3D) -> void:
	var pl = Main.player_ref
	if not is_instance_valid(pl) or not enemigo.is_inside_tree():
		return
	var ahora := Time.get_ticks_msec()
	if ahora - int(enemigo.get_meta("efecto_ms", 0)) < 180:
		return
	enemigo.set_meta("efecto_ms", ahora)
	lanzar(enemigo.get_tree().current_scene, enemigo.global_position + Vector3(0, 0.8, 0), pl.character_id, pl.weapon_level(), 1.0)

# tamaño de las balas propias (solo el dibujo, no cambia dónde pegan)
static func bala(b) -> void:   # sin tipo: la bala puede morir antes de esta llamada diferida
	if not is_instance_valid(b):
		return
	var pl = Main.player_ref
	if not is_instance_valid(pl) or pl.character_id == "pelu" \
			or b.projectile_type == "crescent_wave":   # la media luna ya trae su dibujo por nivel
		return
	var k: float = [0.55, 1.0, 1.7][Tier.tier(pl.weapon_level())]
	for h in b.get_children():
		if h is Node3D and not h is CollisionShape3D:
			h.scale *= k
