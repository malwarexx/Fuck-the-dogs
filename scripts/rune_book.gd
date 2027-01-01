extends CanvasLayer
# Grimorio del Michi Mago: lista de runas, libro abierto, dibujo 3D en el aire y hechizos.

const Runes = preload("res://scripts/rune_magic.gd")
const Bolt = preload("res://scripts/rune_bolt.gd")
const ZONE = preload("res://scripts/rune_zone.gd")

const STROKE_TO_3D := 0.0080     # escala del lienzo 3D flotante frente a Chocolate (círculo amplio)
const CANVAS_LIMIT := 320.0      # radio del área de dibujo en modo cámara bloqueada
const LOCKED_SENS := 0.95        # sensibilidad del pincel rúnico moviendo la cámara
const PLANE_HEIGHT := 1.75       # altura del lienzo sobre los pies de Chocolate
const PLANE_DIST := 3.2          # distancia frente a Chocolate para que el círculo grande se vea entero

var player: Node = null
var queue: Array[String] = []
var zone_cooldown: float = 0.0
var charges: int = 0
var _cast_t: float = 0.0
var _flash: float = 0.0
var _near: String = ""
var _miss: float = 0.0
var _flash_id: String = ""
var _stroke := PackedVector2Array()
var _drawing: bool = false
var _locked_pos := Vector2.ZERO
var _brush_2d := Vector2.ZERO
var _trail: MeshInstance3D = null
var _draw_view := Vector2.ZERO   # yaw y pitch antes de dibujar
var _view_saved: bool = false
var _anim_t := 0.0
var _success_t := 0.0
var _miss_shake_t := 0.0
var _prev_speed := 0.0
var _msg: String = "Mantén CLICK DER y dibuja una runa"
var _canvas: Control

# Nodos 3D del lienzo rúnico flotante frente a Chocolate
var _rune_3d: Node3D = null
var _frame_node: Node3D = null
var _frame_ring_mat: StandardMaterial3D = null
var _stroke_mesh: ImmediateMesh = null
var _stroke_outer_mat: StandardMaterial3D = null
var _stroke_inner_mat: StandardMaterial3D = null
var _guide_mesh: ImmediateMesh = null
var _guide_mat: StandardMaterial3D = null
var _guide_label: Label3D = null
var _brush_orb: MeshInstance3D = null
var _brush_mat: StandardMaterial3D = null
var _backing_mat: StandardMaterial3D = null

func _ready() -> void:
	layer = 5
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_ui)
	add_child(_canvas)
	_build_3d_canvas()

func _exit_tree() -> void:
	if is_instance_valid(_rune_3d):
		_rune_3d.queue_free()

func is_drawing() -> bool:
	return _drawing

# Posición en pantalla de la punta del pincel (ahí va la mira)
func brush_screen_pos() -> Vector2:
	if not is_instance_valid(_rune_3d) or not is_instance_valid(player.camera):
		return get_viewport().get_visible_rect().size * 0.5
	var tip := Vector3(_brush_2d.x * STROKE_TO_3D, -_brush_2d.y * STROKE_TO_3D, 0.0) * _rune_3d.scale.x
	return player.camera.unproject_position(_rune_3d.global_position + _rune_3d.global_transform.basis.orthonormalized() * tip)

# Recibe movimiento relativo del mouse cuando la cámara está bloqueada (mouse_look.gd)
func add_locked_delta(rel: Vector2) -> void:
	if not _view_saved:
		_view_saved = true
		_draw_view = Vector2(player.cam_yaw, player.cam_pitch)
	if not _drawing:
		_drawing = true
		_stroke.clear()
		_locked_pos = Vector2.ZERO
		_brush_2d = Vector2.ZERO
		_stroke.append(_locked_pos)
	_locked_pos += rel
	var lim := CANVAS_LIMIT * 3.0
	if _locked_pos.length() > lim:
		_locked_pos = _locked_pos.normalized() * lim
	_brush_2d = _locked_pos
	if _stroke.is_empty() or _stroke[-1].distance_to(_locked_pos) > 3.5:
		_stroke.append(_locked_pos)

func _build_3d_canvas() -> void:
	_rune_3d = Node3D.new()
	_rune_3d.name = "FloatingRune3D"
	_rune_3d.top_level = true
	_rune_3d.visible = false
	add_child(_rune_3d)

	# Fondo translúcido circular amplio para que el trazo resalte sobre cuevas y cielo
	var backing := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 1.82
	pm.bottom_radius = 1.82
	pm.height = 0.01
	pm.radial_segments = 32
	pm.rings = 1
	backing.mesh = pm
	backing.rotation_degrees.x = 90.0
	_backing_mat = PS2Materials.make_unshaded(Color(0.08, 0.03, 0.16, 0.24), true)
	backing.material_override = _backing_mat
	backing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rune_3d.add_child(backing)

	# Marco rúnico flotante grande (anillo doble + 8 rombos cardinales/diagonales)
	_frame_node = Node3D.new()
	_rune_3d.add_child(_frame_node)
	var grow := CANVAS_LIMIT / 210.0   # marco y fondo acompañan a la zona más grande
	_frame_node.scale = Vector3.ONE * grow
	backing.scale = Vector3(grow, 1.0, grow)
	_frame_ring_mat = PS2Materials.make_unshaded(Color(0.76, 0.48, 1.0, 0.62), true)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.74
	tm.outer_radius = 1.82
	tm.rings = 36
	tm.ring_segments = 4
	ring.mesh = tm
	ring.rotation_degrees.x = 90.0
	ring.material_override = _frame_ring_mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_frame_node.add_child(ring)

	var ring_in := MeshInstance3D.new()
	var tm_in := TorusMesh.new()
	tm_in.inner_radius = 1.56
	tm_in.outer_radius = 1.59
	tm_in.rings = 32
	tm_in.ring_segments = 4
	ring_in.mesh = tm_in
	ring_in.rotation_degrees.x = 90.0
	ring_in.material_override = _frame_ring_mat
	ring_in.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_frame_node.add_child(ring_in)

	var tick_bm := BoxMesh.new()
	tick_bm.size = Vector3(0.18, 0.18, 0.03)
	var tick_sm := BoxMesh.new()
	tick_sm.size = Vector3(0.11, 0.11, 0.025)
	for i in 8:
		var a := i * TAU / 8.0
		var tk := MeshInstance3D.new()
		tk.mesh = tick_bm if i % 2 == 0 else tick_sm
		tk.position = Vector3(cos(a) * 1.84, sin(a) * 1.84, 0.01)
		tk.rotation_degrees.z = 45.0
		tk.material_override = _frame_ring_mat
		tk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_frame_node.add_child(tk)

	# Cinta 3D para el trazo actual (aura exterior + núcleo blanco)
	_stroke_mesh = ImmediateMesh.new()
	_stroke_outer_mat = PS2Materials.make_unshaded(Color(0.80, 0.50, 1.0, 0.55), true)
	_stroke_outer_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_stroke_inner_mat = PS2Materials.make_unshaded(Color(1.0, 1.0, 1.0, 0.98), true)
	_stroke_inner_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var stroke_mi := MeshInstance3D.new()
	stroke_mi.mesh = _stroke_mesh
	stroke_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rune_3d.add_child(stroke_mi)
	_trail = stroke_mi

	# Cinta 3D para la runa reconocida (destello) o la guía de error
	_guide_mesh = ImmediateMesh.new()
	_guide_mat = PS2Materials.make_unshaded(Color(1.0, 1.0, 1.0, 0.9), true)
	_guide_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var guide_mi := MeshInstance3D.new()
	guide_mi.mesh = _guide_mesh
	guide_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rune_3d.add_child(guide_mi)

	# Etiqueta 3D flotante para mostrar la runa sugerida al fallar
	_guide_label = Label3D.new()
	_guide_label.font_size = 64
	_guide_label.pixel_size = 0.0055
	_guide_label.outline_size = 14
	_guide_label.position = Vector3(0.0, -1.35, 0.05)
	_guide_label.visible = false
	_guide_label.no_depth_test = true
	_rune_3d.add_child(_guide_label)

	# Orbe brillante en la punta del pincel rúnico
	_brush_orb = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.115
	sm.height = 0.23
	sm.radial_segments = 8
	sm.rings = 4
	_brush_orb.mesh = sm
	_brush_mat = PS2Materials.make_unshaded(Color(1.0, 0.95, 1.0, 0.98), true)
	_brush_orb.material_override = _brush_mat
	_brush_orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_brush_orb.visible = false
	_rune_3d.add_child(_brush_orb)

func _is_cam_locked() -> bool:
	return is_instance_valid(player) and player._mouse_look != null and player._mouse_look.locked and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED

func _get_forward_xz() -> Vector3:
	if not is_instance_valid(player):
		return Vector3.FORWARD
	var fwd := Vector3.FORWARD
	if player._mouse_look != null and player._mouse_look.locked:
		fwd = Vector3.FORWARD.rotated(Vector3.UP, player.cam_yaw)
	else:
		var aim: Vector3 = player._aim_world - player.global_position
		aim.y = 0.0
		fwd = aim.normalized() if aim.length_squared() > 0.01 else Vector3.FORWARD.rotated(Vector3.UP, player.cam_yaw)
	return fwd

func _update_3d_transform(delta: float) -> void:
	if not is_instance_valid(_rune_3d) or not is_instance_valid(player):
		return
	if _is_cam_locked() and is_instance_valid(player.camera):
		var view: Transform3D = player.camera.global_transform.orthonormalized()
		_rune_3d.global_transform = Transform3D(view.basis, view.origin - view.basis.z * 4.9)
		return
	var fwd := _get_forward_xz()
	var target_pos: Vector3 = player.global_position + Vector3(0.0, PLANE_HEIGHT, 0.0) + fwd * PLANE_DIST
	if not _rune_3d.visible:
		_rune_3d.global_position = target_pos
	else:
		_rune_3d.global_position = _rune_3d.global_position.lerp(target_pos, minf(1.0, delta * 24.0))
	if is_instance_valid(player.camera):
		var cam_basis: Basis = player.camera.global_transform.basis.orthonormalized()
		_rune_3d.global_transform = Transform3D(cam_basis, _rune_3d.global_position)

func _unlocked_pointer_to_canvas() -> Vector2:
	var vp := get_viewport()
	if not vp or not is_instance_valid(player) or not is_instance_valid(player.camera):
		return _canvas.get_local_mouse_position() - _canvas.size * 0.5
	var mpos := vp.get_mouse_position()
	var cam: Camera3D = player.camera
	var normal := cam.global_transform.basis.z.normalized()
	var plane := Plane(normal, _rune_3d.global_position)
	var hit = plane.intersects_ray(cam.project_ray_origin(mpos), cam.project_ray_normal(mpos))
	if hit != null:
		var local_hit: Vector3 = _rune_3d.to_local(hit)
		var p := Vector2(local_hit.x / STROKE_TO_3D, -local_hit.y / STROKE_TO_3D)
		p.x = clampf(p.x, -CANVAS_LIMIT * 1.15, CANVAS_LIMIT * 1.15)
		p.y = clampf(p.y, -CANVAS_LIMIT * 1.15, CANVAS_LIMIT * 1.15)
		return p
	var center := cam.unproject_position(_rune_3d.global_position)
	return mpos - center

func _append_ribbon(mesh: ImmediateMesh, pts: PackedVector2Array, half_w: float, z_off: float, mat: Material, scale_k: float = 1.0) -> void:
	if pts.size() < 2:
		return
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, mat)
	for i in pts.size():
		var p: Vector2 = pts[i]
		var t := Vector2.RIGHT
		if i == 0:
			t = (pts[1] - pts[0]).normalized()
		elif i == pts.size() - 1:
			t = (pts[i] - pts[i - 1]).normalized()
		else:
			t = (pts[i + 1] - pts[i - 1]).normalized()
		if t.length_squared() < 0.0001:
			t = Vector2.RIGHT
		var n := Vector2(-t.y, t.x) * half_w
		var center := Vector3(p.x * STROKE_TO_3D * scale_k, -p.y * STROKE_TO_3D * scale_k, z_off)
		var off := Vector3(n.x, -n.y, 0.0)
		mesh.surface_add_vertex(center + off)
		mesh.surface_add_vertex(center - off)
	mesh.surface_end()

func _shape_pts(id: String, radius_px: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in Runes.shape(id):
		out.append((p - Vector2(0.5, 0.5)) * radius_px)
	return out

func _update_3d_meshes(delta: float) -> void:
	if not is_instance_valid(_rune_3d):
		return
	var show_any := _drawing or _flash > 0.0 or (_miss > 0.0 and _near != "")
	_rune_3d.visible = show_any
	if not show_any:
		return

	_update_3d_transform(delta)
	# el trazo se desplaza para que la punta quede siempre en la mira
	var pinned := _is_cam_locked()
	_trail.position = Vector3(-_brush_2d.x, _brush_2d.y, 0.0) * STROKE_TO_3D if pinned and _drawing else Vector3.ZERO
	_stroke_mesh.clear_surfaces()
	_guide_mesh.clear_surfaces()

	_frame_node.visible = _drawing
	_backing_mat.albedo_color.a = 0.24 if _drawing else (0.14 * maxf(_flash * 2.0, minf(1.0, _miss)))
	if _drawing:
		_frame_node.rotation.z += delta * 0.9
		var pulse := 1.0 + sin(_anim_t * 6.0) * 0.035
		_frame_node.scale = Vector3.ONE * pulse
		var tint := Color(0.80, 0.50, 1.0, 0.62)
		if not queue.is_empty():
			tint = Color(Runes.INFO[queue[-1]]["color"], 0.62)
		_frame_ring_mat.albedo_color = tint
		_stroke_outer_mat.albedo_color = Color(tint.r, tint.g, tint.b, 0.62)
		_append_ribbon(_stroke_mesh, _stroke, 0.068, 0.02, _stroke_outer_mat)
		_append_ribbon(_stroke_mesh, _stroke, 0.028, 0.035, _stroke_inner_mat)
		_brush_orb.visible = true
		_brush_orb.position = Vector3(0, 0, 0.05) if pinned else Vector3(_brush_2d.x * STROKE_TO_3D, -_brush_2d.y * STROKE_TO_3D, 0.05)
		_brush_orb.scale = Vector3.ONE * (0.92 + sin(_anim_t * 16.0) * 0.20)
		_brush_mat.albedo_color = Color(1.0, 0.95, 1.0, 0.98)
	else:
		_brush_orb.visible = false

	_guide_label.visible = false
	if _flash > 0.0 and _flash_id != "":
		var k := 1.0 + (0.5 - _flash) * 0.85
		var col: Color = Runes.INFO[_flash_id]["color"]
		_guide_mat.albedo_color = Color(col.r, col.g, col.b, clampf(_flash * 2.2, 0.0, 1.0))
		_append_ribbon(_guide_mesh, _shape_pts(_flash_id, 270.0), 0.058, 0.05, _guide_mat, k)
	elif _miss > 0.0 and _near != "":
		var a := minf(1.0, _miss)
		var col: Color = Runes.INFO[_near]["color"]
		_guide_mat.albedo_color = Color(col.r, col.g, col.b, a * 0.62)
		_append_ribbon(_guide_mesh, _shape_pts(_near, 250.0), 0.044, 0.04, _guide_mat)
		_guide_label.visible = true
		_guide_label.text = "¿" + Runes.INFO[_near]["name"] + "?"
		_guide_label.modulate = Color(1.0, 1.0, 1.0, a)
		_guide_label.outline_modulate = Color(0.05, 0.03, 0.08, a)

func _process(delta: float) -> void:
	_anim_t += delta
	zone_cooldown = maxf(0.0, zone_cooldown - delta)
	_flash = maxf(0.0, _flash - delta)
	_miss = maxf(0.0, _miss - delta)
	_success_t = maxf(0.0, _success_t - delta)
	_miss_shake_t = maxf(0.0, _miss_shake_t - delta)

	var held: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and is_instance_valid(player) and not player.is_cinematic_frozen and not get_tree().paused
	if held:
		var locked_mode: bool = player._mouse_look != null and player._mouse_look.locked
		if not _drawing:
			_drawing = true
			_stroke.clear()
			_update_3d_transform(1.0)
			if locked_mode:
				_locked_pos = Vector2.ZERO
				_brush_2d = Vector2.ZERO
				_stroke.append(_locked_pos)
			else:
				var p0 := _unlocked_pointer_to_canvas()
				_brush_2d = p0
				_stroke.append(p0)
		elif not locked_mode:
			var m := _unlocked_pointer_to_canvas()
			_brush_2d = m
			if _stroke.is_empty() or _stroke[-1].distance_to(m) > 3.5:
				_stroke.append(m)
	elif _drawing:
		_drawing = false
		var result: Dictionary = Runes.analyze(_stroke)
		_near = result["near"]
		_miss = 0.0 if result["id"] != "" else 1.25
		if result["id"] == "":
			_miss_shake_t = 0.42
		add_rune(result["id"])
		_stroke.clear()
		if _view_saved:   # la cámara vuelve suave a donde apuntabas
			_view_saved = false
			var from := Vector2(player.cam_yaw, player.cam_pitch)
			var back := create_tween()
			back.tween_method(func(k: float):
				player.cam_yaw = lerp_angle(from.x, _draw_view.x, k)
				player.cam_pitch = lerpf(from.y, _draw_view.y, k), 0.0, 1.0, 0.3).set_trans(Tween.TRANS_SINE)

	_update_3d_meshes(delta)
	if is_instance_valid(player):
		_animate_mage(delta)
	_canvas.queue_redraw()

func add_rune(id: String) -> void:
	if id == "":
		_msg = "No reconocí la runa, intenta de nuevo"
		return
	if charges > 0:   # dibujar de nuevo reemplaza el hechizo cargado
		charges = 0
		queue.clear()
	if queue.size() >= 2:
		queue.remove_at(0)
	queue.append(id)
	_flash_id = id
	_flash = 0.5
	_success_t = 0.44
	_msg = _spell(queue)["name"] + "  •  Click izquierdo"
	if is_instance_valid(player) and is_instance_valid(_rune_3d):
		Bolt.burst(player.get_parent(), _rune_3d.global_position, Runes.INFO[id]["color"], 12, 1.35)
	SoundManager.play_upgrade()

# Traduce 1 o 2 runas a un hechizo
func _spell(q: Array) -> Dictionary:
	var dmg := q.count("damage")
	var power := q.count("power")
	var ice := q.count("ice")
	var zone: Array[String] = []
	for id in ["heal", "shield", "force"]:
		if id in q:
			zone.append(id)
	if ice == 2 or (ice == 1 and not zone.is_empty()):
		zone.append("ice")
	var s := {"name": "", "zone": zone, "big_zone": power > 0 or (q.size() == 2 and q[0] == q[1]), "charges": 0, "orbs": 0, "damage": 0, "pierce": 0, "slow": false, "big": false, "color": Color.WHITE}
	var names: Array = []
	for id in q:
		names.append(Runes.INFO[id]["name"])
	s["name"] = " + ".join(names)
	var attacks: bool = dmg > 0 or (zone.is_empty() and (power > 0 or ice > 0))
	if not attacks:
		return s
	s["color"] = Runes.INFO["ice" if ice > 0 else ("power" if power > 0 else "damage")]["color"]
	s["slow"] = ice > 0
	if power > 0 and zone.is_empty():   # orbe grande que atraviesa
		s.merge({"big": true, "orbs": 1, "charges": 3 if power == 1 else 2, "damage": 9 if power == 2 else (7 if dmg > 0 else 5), "pierce": 4 if power == 2 else 1}, true)
	else:
		var orbs := 1
		if dmg == 2: orbs = 3
		elif dmg == 1: orbs = 2
		s.merge({"orbs": orbs, "damage": 2, "charges": 4 if zone.is_empty() else 3}, true)
	return s

# Click izquierdo: sin runa no hay disparo
func cast() -> void:
	if queue.is_empty():
		_msg = "Primero dibuja una runa (CLICK DER)"
		return
	var spell := _spell(queue)
	if charges == 0:   # primer lanzamiento
		if not spell["zone"].is_empty():
			if zone_cooldown > 0.0:
				_msg = "La zona se recarga (%.0fs)" % ceilf(zone_cooldown)
				return
			_zone(spell)
		charges = spell["charges"] + (1 if player.perks.has("mago_ink") and spell["charges"] > 0 else 0)
	if charges > 0:
		_bolts(spell)
		charges -= 1
	_cast_t = 0.38
	if charges <= 0:
		queue.clear()
		_msg = "Mantén CLICK DER y dibuja una runa"
	else:
		_msg = "%s  •  quedan %d" % [spell["name"], charges]

func _zone(spell: Dictionary) -> void:
	var zone = ZONE.new()
	zone.buffs = spell["zone"]
	zone.owner_cat = player
	zone.radius = 5.0 if spell["big_zone"] else 3.8
	zone.duration = 8.0 if spell["big_zone"] else 6.0
	if player.perks.has("mago_circle"):
		zone.radius += 1.2
		zone.duration += 2.0
	player.get_parent().add_child(zone)
	zone_cooldown = 10.0 if player.perks.has("mago_bookmark") else 14.0
	for id in spell["zone"]:
		Bolt.burst(player.get_parent(), player.global_position + Vector3(0, 0.4, 0), Runes.INFO[id]["color"], 12, 2.4)

func _bolts(spell: Dictionary) -> void:
	var parent = player._bullets_node if is_instance_valid(player._bullets_node) else player.get_parent()
	var aim: Vector3 = player._aim_world - player.global_position
	aim.y = 0.0
	aim = aim.normalized() if aim.length() > 0.1 else Vector3.FORWARD
	var bonus: int = player.bullet_damage - 1 if "bullet_damage" in player else 0
	var extra_orbs: int = maxi(0, player.multishot_count - 1)
	if player.perks.has("mago_double_ink"):
		extra_orbs += 1
	var count: int = int(spell["orbs"]) + extra_orbs
	var base_dmg: int = maxi(1, int(floor(float(int(spell["damage"]) + maxi(bonus, 0)) * player.homing_dmg_mult)))
	if player.has_method("class_dmg"):
		base_dmg = player.class_dmg(base_dmg)
	var size_m: float = player.bullet_size_mult * (1.15 if player.perks.has("mago_double_ink") else 1.0)
	var spd: float = 13.0 * (1.30 if player.perks.has("ranged_velocity") else 1.0)
	var extra_bounce: int = 1 if player.perks.has("ranged_ricochet") else 0
	var can_split: bool = player.perks.has("ranged_split")

	for i in count:
		var is_c: bool = (player.crit_chance > 0.0 and randf() < player.crit_chance)
		var b = Bolt.new()
		b.dir = aim.rotated(Vector3.UP, (i - (count - 1) * 0.5) * 0.20)
		b.damage = base_dmg * 2 if is_c else base_dmg
		b.pierce = int(spell["pierce"]) + player.pierce_bonus
		b.bounces = extra_bounce
		b.slows = spell["slow"]
		b.big = spell["big"]
		b.color = spell["color"]
		b.speed = spd
		b.homing_extra = player.homing_bonus
		b.size_mult = size_m
		b.is_crit = is_c
		b.can_split = can_split
		parent.add_child(b)
		var from: Vector3 = player.global_position
		if player._cat_rig.has("book"):   # la magia sale del libro
			from = player._cat_rig["book"].global_position
		b.global_position = Vector3(from.x, player.global_position.y + 0.8, from.z) + b.dir * 0.3
	Bolt.burst(player.get_parent(), player.global_position + Vector3(0, 0.9, 0) + aim * 0.8, spell["color"], 8, 0.8)
	SoundManager.play_laser()

# Animaciones expresivas de Chocolate: flotación, orejas/sombrero dinámicos,
# pata derecha siguiendo el trazo en el aire, grimorio aleteando, ojos/halo arcanos,
# saltito al reconocer runa, negación con la cabeza al fallar y retroceso al lanzar.
func _animate_mage(delta: float) -> void:
	_cast_t = maxf(0.0, _cast_t - delta)
	var rig: Dictionary = player._cat_rig
	if rig.is_empty():
		return

	var d := minf(1.0, delta * 14.0)
	var speed: float = Vector3(player.velocity.x, 0.0, player.velocity.z).length()
	var spd_blend := clampf(speed / 9.0, 0.0, 1.0)
	var accel := clampf((speed - _prev_speed) / maxf(delta, 0.008), -20.0, 20.0)
	_prev_speed = speed

	var body: Node3D = rig["body"]
	var head: Node3D = rig.get("head")
	var ear_l: Node3D = rig.get("ear_l")
	var ear_r: Node3D = rig.get("ear_r")
	var hat: Node3D = rig.get("hat")
	var halo: Node3D = rig.get("halo")
	var halo_mat: StandardMaterial3D = rig.get("halo_mat")
	var eye_gl: Node3D = rig.get("eye_glow_l")
	var eye_gr: Node3D = rig.get("eye_glow_r")
	var eye_mat: StandardMaterial3D = rig.get("eye_glow_mat")
	var paw_glow: Node3D = rig.get("paw_glow")
	var paw_mat: StandardMaterial3D = rig.get("paw_glow_mat")
	var arm_r: Node3D = rig["arm_r"]
	var arm_l: Node3D = rig["arm_l"]

	var cast_k := sin(clampf(_cast_t / 0.38, 0.0, 1.0) * PI)
	var succ_k := sin(clampf(_success_t / 0.44, 0.0, 1.0) * PI)
	var miss_k := clampf(_miss_shake_t / 0.42, 0.0, 1.0)

	var active_col: Color = Color(0.78, 0.48, 1.0)
	if not queue.is_empty():
		active_col = Runes.INFO[queue[-1]]["color"]
	elif _flash > 0.0 and _flash_id != "":
		active_col = Runes.INFO[_flash_id]["color"]

	# Levitación suave + saltito de éxito
	var float_y := sin(_anim_t * 3.1) * 0.045 * (1.0 - spd_blend * 0.5)
	if _drawing:
		float_y += 0.08 + sin(_anim_t * 7.5) * 0.025
	body.position.y = lerpf(body.position.y, 0.68 + float_y + succ_k * 0.20, d)
	body.scale = Vector3(1.0 - cast_k * 0.08 + succ_k * 0.06, 1.0 + cast_k * 0.14 + succ_k * 0.12, 1.0 - cast_k * 0.08)

	# Inclinación corporal según estado
	var tgt_body_x := 0.04 * spd_blend
	var tgt_body_y := 0.0
	if _drawing:
		tgt_body_x = 0.14
	elif cast_k > 0.0:
		tgt_body_x = cast_k * 0.24
	elif succ_k > 0.0:
		tgt_body_y = sin((1.0 - _success_t / 0.44) * TAU) * 0.22
	body.rotation.x = lerpf(body.rotation.x, tgt_body_x, d)
	body.rotation.y = lerpf(body.rotation.y, tgt_body_y, d)

	# Cabeza: mira hacia arriba al dibujar, sacude al fallar, asiente al lanzar
	if is_instance_valid(head):
		var hx := sin(_anim_t * 2.2) * 0.04
		var hy := 0.0
		var hz := sin(_anim_t * 1.6) * 0.03
		if _drawing:
			hx = -0.14 + (_brush_2d.y / CANVAS_LIMIT) * 0.16
			hy = (_brush_2d.x / CANVAS_LIMIT) * -0.22
		elif cast_k > 0.0:
			hx = -cast_k * 0.16
		elif miss_k > 0.0:
			hy = sin(_anim_t * 36.0) * 0.34 * miss_k
			hx = 0.10 * miss_k
		elif succ_k > 0.0:
			hx = -0.18 * succ_k
		head.rotation = head.rotation.lerp(Vector3(hx, hy, hz), minf(1.0, delta * 16.0))

	# Orejotas expresivas: se levantan al dibujar/acertar y caen al fallar
	if is_instance_valid(ear_l) and is_instance_valid(ear_r):
		var twitch := sin(_anim_t * 9.0) * 0.04 if fmod(_anim_t, 3.6) < 0.22 else 0.0
		var ear_z := 0.0
		var ear_x := -spd_blend * 0.18
		if _drawing:
			ear_z = -0.16
			ear_x = -0.24
		elif succ_k > 0.0:
			ear_z = -0.28 * succ_k
		elif miss_k > 0.0:
			ear_z = 0.36 * miss_k
		elif cast_k > 0.0:
			ear_x = -0.35 * cast_k
		ear_l.rotation = ear_l.rotation.lerp(Vector3(ear_x, 0.0, ear_z + twitch), d)
		ear_r.rotation = ear_r.rotation.lerp(Vector3(ear_x, 0.0, -ear_z - twitch), d)

	# Sombrero dinámico: rebota y se inclina con la velocidad y los hechizos
	if is_instance_valid(hat):
		var hat_y := 0.25 + succ_k * 0.12 + cast_k * 0.08 + (0.04 if _drawing else 0.0)
		var hat_rx := -0.14 * spd_blend - cast_k * 0.26 + accel * 0.004
		var hat_rz := sin(_anim_t * 2.5) * 0.04 + (0.14 * miss_k * sin(_anim_t * 32.0))
		hat.position.y = lerpf(hat.position.y, hat_y, d)
		hat.rotation = hat.rotation.lerp(Vector3(hat_rx, 0.0, hat_rz), d)

	# Grimorio flotante con páginas que aletean
	if rig.has("book"):
		var book: Node3D = rig["book"]
		var front := clampf(_cast_t / 0.38 * 1.6, 0.0, 1.0)
		if _drawing:
			front = 0.85
		elif charges > 0 or not queue.is_empty():
			front = maxf(front, 0.45)
		var home := Vector3(-0.55, 0.45 + sin(_anim_t * 2.4) * 0.09, 0.15)
		var active_pos := Vector3(-0.18 if _drawing else 0.0, 0.44 + sin(_anim_t * 6.0) * 0.04, 0.64)
		book.position = book.position.lerp(home.lerp(active_pos, front), d)
		book.rotation = Vector3(-0.52 - cast_k * 0.22, sin(_anim_t * 1.3) * 0.35 * (1.0 - front), sin(_anim_t * 1.9) * 0.12)
		book.scale = Vector3.ONE * (1.22 + front * 0.52 + cast_k * 0.28 + succ_k * 0.22)
		if rig.has("book_l") and rig.has("book_r"):
			var flap := sin(_anim_t * (10.5 if _drawing else 2.8)) * (0.20 if _drawing else 0.06) + cast_k * 0.28
			rig["book_l"].rotation.z = flap
			rig["book_r"].rotation.z = -flap

	# Aura/halo arcano girando detrás de Chocolate
	var show_halo: bool = _drawing or charges > 0 or not queue.is_empty() or _cast_t > 0.0 or _success_t > 0.0
	if is_instance_valid(halo):
		halo.visible = show_halo
		if show_halo:
			halo.rotation.z += delta * (4.2 if _drawing else 1.8)
			var hs := 0.92 + (0.24 if _drawing else 0.0) + cast_k * 0.30 + sin(_anim_t * 5.0) * 0.06
			halo.scale = Vector3.ONE * hs
			if halo_mat != null:
				halo_mat.albedo_color = Color(active_col.r, active_col.g, active_col.b, 0.85 if _drawing else 0.55)

	# Brillo arcano en los ojos
	var glow_eyes: bool = _drawing or cast_k > 0.15 or succ_k > 0.15
	if is_instance_valid(eye_gl) and is_instance_valid(eye_gr) and eye_mat != null:
		eye_gl.visible = glow_eyes
		eye_gr.visible = glow_eyes
		if glow_eyes:
			var ea := 0.88 if _drawing else maxf(cast_k, succ_k)
			eye_mat.albedo_color = Color(active_col.r, active_col.g, active_col.b, ea)

	# Pata derecha sigue físicamente el pincel en el aire al dibujar
	if is_instance_valid(paw_glow):
		paw_glow.visible = _drawing or cast_k > 0.08
		if paw_mat != null:
			paw_mat.albedo_color = Color(active_col.r, active_col.g, active_col.b, 0.95)
	if _drawing:
		var nx := clampf(_brush_2d.x / CANVAS_LIMIT, -1.0, 1.0)
		var ny := clampf(_brush_2d.y / CANVAS_LIMIT, -1.0, 1.0)
		arm_r.rotation = arm_r.rotation.lerp(Vector3(-1.55 + ny * 0.55, -nx * 0.65, 0.08), minf(1.0, delta * 22.0))
		arm_l.rotation = arm_l.rotation.lerp(Vector3(-1.15 + sin(_anim_t * 6.0) * 0.08, 0.35, -0.06), d)
	elif cast_k > 0.0:
		arm_r.rotation = Vector3(-0.4 - cast_k * 1.45, -0.45 * cast_k, 0.0)
		arm_l.rotation = Vector3(-0.4 - cast_k * 1.45, 0.45 * cast_k, 0.0)
	elif succ_k > 0.0:
		arm_r.rotation = arm_r.rotation.lerp(Vector3(-2.3, 0.15, 0.2), d)
		arm_l.rotation = arm_l.rotation.lerp(Vector3(-2.3, -0.15, -0.2), d)

func _rune_icon(id: String, rect: Rect2, color: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for p in Runes.shape(id):
		pts.append(rect.position + p * rect.size)
	_canvas.draw_polyline(pts, color, width)

func _text(pos: Vector2, text: String, font_size: int, color: Color, width: float = -1.0) -> void:
	var font = ThemeDB.fallback_font
	var align = HORIZONTAL_ALIGNMENT_CENTER if width > 0.0 else HORIZONTAL_ALIGNMENT_LEFT
	_canvas.draw_string_outline(font, pos, text, align, width, font_size, 5, Color.BLACK)
	_canvas.draw_string(font, pos, text, align, width, font_size, color)

func _slot(r: Rect2, col: Color, lit: bool) -> void:
	_canvas.draw_rect(r, Color(0.07, 0.04, 0.09, 0.92))
	_canvas.draw_rect(r, col if lit else Color(0.45, 0.35, 0.22), false, 3.0 if lit else 2.0)
	for c in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		_canvas.draw_rect(Rect2(c - Vector2(3, 3), Vector2(6, 6)), Color(0.75, 0.58, 0.28))

func _draw_ui() -> void:
	var view := _canvas.size
	var mid := view.x * 0.5
	var spell := _spell(queue) if not queue.is_empty() else {}
	var wait := clampf(zone_cooldown / 14.0, 0.0, 1.0)

	# fila de runas: solo dibujos
	var x := mid - (Runes.ORDER.size() * 58.0 - 6.0) * 0.5
	for id in Runes.ORDER:
		var col: Color = Runes.INFO[id]["color"]
		var r := Rect2(x, view.y - 64.0, 52, 52)
		_slot(r, col, id in queue)
		_rune_icon(id, r.grow(-11), col, 2.5)
		if wait > 0.0 and id in ["heal", "shield", "force"]:
			_canvas.draw_rect(Rect2(r.position, Vector2(52, 52 * wait)), Color(0, 0, 0, 0.65))
			_text(r.position + Vector2(0, 33), "%d" % ceili(zone_cooldown), 15, Color.WHITE, 52.0)
		x += 58.0

	# libro abierto detrás de las runas cargadas
	var c := Vector2(mid, view.y - 108.0)
	_canvas.draw_rect(Rect2(c + Vector2(-104, -38), Vector2(208, 76)), Color(0.30, 0.14, 0.50))
	for side in [-1.0, 1.0]:
		_canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -30), c + Vector2(side * 96, -38),
			c + Vector2(side * 96, 30), c + Vector2(0, 36)]), Color(0.93, 0.86, 0.68))
		for k in 3:
			_canvas.draw_line(c + Vector2(side * 70, -20 + k * 20), c + Vector2(side * 90, -22 + k * 20), Color(0.6, 0.48, 0.34), 2.0)
	_canvas.draw_line(c + Vector2(0, -30), c + Vector2(0, 36), Color(0.45, 0.28, 0.18), 3.0)

	# las 2 runas cargadas y los usos que quedan
	for i in 2:
		var r := Rect2(mid - 60.0 + i * 64.0, view.y - 138.0, 56, 56)
		var col: Color = Runes.INFO[queue[i]]["color"] if i < queue.size() else Color(0.4, 0.3, 0.5)
		_slot(r, col, i < queue.size())
		if i < queue.size():
			_rune_icon(queue[i], r.grow(-10), col, 4.0)
	if not spell.is_empty():
		var total: int = spell["charges"]
		var left := charges if charges > 0 else total
		for i in total:
			var p := Vector2(mid - (total - 1) * 8.0 + i * 16.0, view.y - 148.0)
			_canvas.draw_circle(p, 6.0, Color.BLACK)
			_canvas.draw_circle(p, 4.0, spell["color"] if i < left else Color(0.25, 0.2, 0.3))
		if total == 0:   # es un círculo
			_canvas.draw_arc(Vector2(mid, view.y - 150.0), 8.0, 0, TAU, 20, Color.WHITE, 2.0)
		_text(Vector2(mid - 160, view.y - 164.0), spell["name"], 13, Color(0.92, 0.85, 0.7), 320.0)
	elif not _drawing:   # pista con icono de mouse (botón derecho)
		var m := Vector2(mid + 82.0, view.y - 126.0)
		_canvas.draw_rect(Rect2(m, Vector2(20, 30)), Color.WHITE, false, 2.0)
		_canvas.draw_rect(Rect2(m + Vector2(10, 0), Vector2(10, 13)), Color(0.8, 0.55, 1.0))
