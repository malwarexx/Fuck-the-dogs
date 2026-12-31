extends CanvasLayer
# Grimorio del Michi Mago: lista de runas, libro abierto, dibujo y hechizos.

const Runes = preload("res://scripts/rune_magic.gd")
const Bolt = preload("res://scripts/rune_bolt.gd")
const ZONE = preload("res://scripts/rune_zone.gd")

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
var _msg: String = "Mantén CLICK DER y dibuja una runa"
var _canvas: Control

func _ready() -> void:
	layer = 5
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_ui)
	add_child(_canvas)

func _process(delta: float) -> void:
	zone_cooldown = maxf(0.0, zone_cooldown - delta)
	_flash = maxf(0.0, _flash - delta)
	_miss = maxf(0.0, _miss - delta)
	if is_instance_valid(player):
		_animate_mage(delta)
	var held = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and is_instance_valid(player) and not player.is_cinematic_frozen
	if held:
		var m = _canvas.get_local_mouse_position()
		if not _drawing:
			_drawing = true
			_stroke.clear()
		if _stroke.is_empty() or _stroke[-1].distance_to(m) > 3.0:
			_stroke.append(m)
	elif _drawing:
		_drawing = false
		var result: Dictionary = Runes.analyze(_stroke)
		_near = result["near"]
		_miss = 0.0 if result["id"] != "" else 1.2
		add_rune(result["id"])
		_stroke.clear()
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
	_msg = _spell(queue)["name"] + "  •  Click izquierdo"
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
	_cast_t = 0.35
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
	if player.mage_force_time > 0.0:
		bonus += 2
	var count: int = spell["orbs"]
	for i in count:
		var b = Bolt.new()
		b.dir = aim.rotated(Vector3.UP, (i - (count - 1) * 0.5) * 0.22)
		b.damage = spell["damage"] + maxi(bonus, 0)
		b.pierce = spell["pierce"]
		b.slows = spell["slow"]
		b.big = spell["big"]
		b.color = spell["color"]
		parent.add_child(b)
		var from: Vector3 = player.global_position
		if player._cat_rig.has("book"):   # la magia sale del libro
			from = player._cat_rig["book"].global_position
		b.global_position = Vector3(from.x, player.global_position.y + 0.8, from.z) + b.dir * 0.3
	Bolt.burst(player.get_parent(), player.global_position + Vector3(0, 0.9, 0) + aim * 0.8, spell["color"], 8, 0.8)
	SoundManager.play_laser()

# Animación: Chocolate levanta la pata, el libro se alza y da un saltito
func _animate_mage(delta: float) -> void:
	_cast_t = maxf(0.0, _cast_t - delta)
	var rig: Dictionary = player._cat_rig
	if rig.is_empty():
		return
	var k := sin(clampf(_cast_t / 0.35, 0.0, 1.0) * PI)
	var body: Node3D = rig["body"]
	if rig.has("book"):
		var book: Node3D = rig["book"]
		var clock := Time.get_ticks_msec() * 0.001
		var front := clampf(_cast_t / 0.35 * 1.6, 0.0, 1.0)
		if _drawing:
			front = 0.7
		var home := Vector3(-0.55, 0.45 + sin(clock * 2.4) * 0.08, 0.15)
		book.position = book.position.lerp(home.lerp(Vector3(0, 0.42, 0.62), front), minf(1.0, delta * 14.0))
		book.rotation = Vector3(-0.5, sin(clock * 1.3) * 0.35 * (1.0 - front), sin(clock * 1.9) * 0.12)
		book.scale = Vector3.ONE * (1.25 + front * 0.6)
	body.scale = Vector3(1.0 - k * 0.07, 1.0 + k * 0.12, 1.0 - k * 0.07)
	if _drawing:   # escribiendo en el aire
		var t := Time.get_ticks_msec() * 0.012
		rig["arm_r"].rotation = Vector3(-1.7 + sin(t) * 0.3, cos(t) * 0.4, 0.0)
		rig["arm_l"].rotation = Vector3(-0.9, 0.3, 0.0)
	elif k > 0.0:
		# empuja la magia con las dos patas hacia el libro
		rig["arm_r"].rotation = Vector3(-0.4 - k * 1.4, -0.5 * k, 0.0)
		rig["arm_l"].rotation = Vector3(-0.4 - k * 1.4, 0.5 * k, 0.0)
		body.rotation.x = k * 0.2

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

	if _flash > 0.0:
		var side := 150.0 + (0.5 - _flash) * 120.0
		_rune_icon(_flash_id, Rect2(view * 0.5 - Vector2(side, side) * 0.5, Vector2(side, side)), Color(Runes.INFO[_flash_id]["color"], _flash * 2.0), 8.0)
	elif _miss > 0.0 and _near != "":   # muestra la forma más parecida como guía
		var a := minf(1.0, _miss)
		var box := Rect2(view * 0.5 - Vector2(70, 70), Vector2(140, 140))
		_rune_icon(_near, box, Color(Runes.INFO[_near]["color"], a * 0.55), 6.0)
		_text(box.position + Vector2(0, 175), "¿" + Runes.INFO[_near]["name"] + "?", 18, Color(1, 1, 1, a), 140.0)

	if _stroke.size() > 1:
		_canvas.draw_polyline(_stroke, Color(0.8, 0.55, 1.0, 0.45), 14.0)
		_canvas.draw_polyline(_stroke, Color.WHITE, 4.0)
