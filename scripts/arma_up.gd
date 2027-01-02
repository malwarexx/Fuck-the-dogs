extends Node3D
# Animación de subida del arma: carga de energía, destello, modelo nuevo y explosión.
const Tier = preload("res://scripts/armas_tier.gd")

var player: Node3D = null
var _ui: CanvasLayer = null
var _fov := 64.0
var _fuera := false
var _color := Color.WHITE
var _evoluciona := false   # cambia de categoría: todo más grande

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	var nivel: int = player.class_level()
	_evoluciona = Tier.tier(nivel) > Tier.tier(player.weapon_level())
	_color = preload("res://scripts/efectos_tier.gd").COLOR.get(player.character_id, Color(1.0, 0.85, 0.3))
	global_position = player.global_position
	player.is_cinematic_frozen = true
	player.velocity = Vector3.ZERO
	player.visuals.rotation.y = player.cam_yaw
	var armas = player._armas
	_fuera = armas.fuera
	armas.fuera = true
	armas.exhibir = true
	_fov = player.camera.fov

	_ui = CanvasLayer.new()
	_ui.layer = 20
	add_child(_ui)
	for arriba in [true, false]:
		var barra := ColorRect.new()
		barra.color = Color.BLACK
		barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
		barra.set_anchors_preset(Control.PRESET_TOP_WIDE if arriba else Control.PRESET_BOTTOM_WIDE)
		if arriba:
			barra.offset_bottom = 70.0
		else:
			barra.offset_top = -70.0
		_ui.add_child(barra)

	# 1) carga: chispas en espiral y aros que suben
	SoundManager.play_laser()
	create_tween().tween_property(player.camera, "fov", _fov - 12.0, 1.1).set_trans(Tween.TRANS_SINE)
	var n := 14 if Ajustes.particulas < 2 else 30
	for i in n:
		var chispa := _caja(Vector3.ONE * 0.13, _color if i % 3 else Color.WHITE)
		var ang := i * TAU / n * 3.0
		var tw := chispa.create_tween()
		tw.tween_interval(i * 0.6 / n)
		tw.tween_method(func(k: float):
			var r := 3.2 * (1.0 - k)
			chispa.position = Vector3(cos(ang + k * 7.0) * r, 0.1 + k * 0.9, sin(ang + k * 7.0) * r), 0.0, 1.0, 0.5)
		tw.tween_callback(chispa.queue_free)
	for i in 3:
		_aro(0.25 + i * 0.3, 1.5, 0.2, 0.6)
	await _esperar(1.15)

	# 2) destello y aparece el arma nueva
	var flash := ColorRect.new()
	flash.color = Color(1, 1, 1, 0.85)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.add_child(flash)
	create_tween().tween_property(flash, "color:a", 0.0, 0.35)
	player.subir_arma()
	SoundManager.play_upgrade()
	create_tween().tween_property(player.camera, "fov", _fov - 4.0, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# 3) explosión
	var fuerza := 1.6 if _evoluciona else 1.0
	for i in 3:
		_aro(0.1, 0.3, 3.0 * fuerza + i * 0.8, 0.45 + i * 0.12)
	var columna := _caja(Vector3(0.9, 0.1, 0.9), Color(_color, 0.55))
	var tc := columna.create_tween().set_parallel(true)
	tc.tween_property(columna, "scale", Vector3(0.9 * fuerza, 7.0 * fuerza, 0.9 * fuerza), 0.2)
	tc.tween_property(columna, "position:y", 3.5 * fuerza, 0.2)
	tc.chain().tween_property(columna, "scale", Vector3(0.01, 9.0 * fuerza, 0.01), 0.7)
	for i in n:
		var pico := _caja(Vector3(0.12, 0.35, 0.12) * fuerza, _color if i % 2 else Color(1.0, 0.92, 0.45))
		var ang := i * TAU / n
		pico.position.y = 0.8
		var fin := Vector3(cos(ang), randf_range(-0.2, 1.0), sin(ang)) * 2.4 * fuerza
		var tp := pico.create_tween().set_parallel(true)
		tp.tween_property(pico, "position", fin, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tp.tween_property(pico, "scale", Vector3.ONE * 0.01, 0.7).set_ease(Tween.EASE_IN)
		tp.chain().tween_callback(pico.queue_free)

	var titulo := Label.new()
	titulo.text = ("¡ARMA EVOLUCIONADA!" if _evoluciona else "¡ARMA MEJORADA!") + "\nNIVEL %d" % nivel
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.set_anchors_preset(Control.PRESET_TOP_WIDE)
	titulo.offset_top = 90.0
	titulo.add_theme_font_size_override("font_size", 40 if _evoluciona else 30)
	titulo.add_theme_color_override("font_color", _color.lightened(0.35))
	titulo.add_theme_color_override("font_outline_color", Color.BLACK)
	titulo.add_theme_constant_override("outline_size", 10)
	_ui.add_child(titulo)
	await _esperar(1.6 if _evoluciona else 1.1)

	create_tween().tween_property(player.camera, "fov", _fov, 0.25)
	await _esperar(0.3)
	queue_free()

func _esperar(s: float) -> Signal:
	var tw := create_tween()
	tw.tween_interval(s)
	return tw.finished

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = color
	return m

func _malla(malla: Mesh, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = malla
	mi.material_override = _mat(color)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

func _caja(tam: Vector3, color: Color) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = tam
	return _malla(b, color)

func _aro(alto: float, de: float, hasta: float, dura: float) -> void:
	var t := TorusMesh.new()
	t.inner_radius = 0.9
	t.outer_radius = 1.0
	t.rings = 24
	t.ring_segments = 4
	var aro := _malla(t, _color)
	aro.position.y = alto
	aro.scale = Vector3(de, 0.5, de)
	var tw := aro.create_tween().set_parallel(true)
	tw.tween_property(aro, "scale", Vector3(hasta, 0.5, hasta), dura).set_ease(Tween.EASE_OUT)
	tw.tween_property(aro, "position:y", alto + 0.5, dura)
	tw.tween_property(aro.material_override, "albedo_color:a", 0.0, dura).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(aro.queue_free)

# Pase lo que pase, devolver el control
func _exit_tree() -> void:
	if not is_instance_valid(player):
		return
	player.is_cinematic_frozen = false
	if is_instance_valid(player.camera):
		player.camera.fov = _fov
	if player._armas != null:
		player._armas.exhibir = false
		player._armas.fuera = _fuera
