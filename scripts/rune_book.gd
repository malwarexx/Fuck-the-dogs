extends CanvasLayer
# Grimorio del Michi Mago: lista de runas, libro abierto, dibujo y hechizos.

const Runes = preload("res://scripts/rune_magic.gd")
const BULLET = preload("res://scenes/bullet.tscn")
const ZONE = preload("res://scripts/rune_zone.gd")

var player: Node = null
var queue: Array[String] = []
var zone_cooldown: float = 0.0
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
	var held = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and is_instance_valid(player) and not player.is_cinematic_frozen
	if held:
		var m = _canvas.get_local_mouse_position()
		if not _drawing:
			_drawing = true
			_stroke.clear()
		if _stroke.is_empty() or _stroke[-1].distance_to(m) > 4.0:
			_stroke.append(m)
	elif _drawing:
		_drawing = false
		add_rune(Runes.recognize(_stroke))
		_stroke.clear()
	_canvas.queue_redraw()

func add_rune(id: String) -> void:
	if id == "":
		_msg = "No reconocí la runa, intenta de nuevo"
		return
	if queue.size() >= 2:
		queue.remove_at(0)
	queue.append(id)
	_msg = "Click izquierdo para lanzar"
	SoundManager.play_upgrade()

# Combina las runas: daño = proyectiles, el resto = zona, poder = duplica
func cast() -> void:
	var damage = queue.count("damage")
	var power = queue.count("power")
	var buffs: Array[String] = []
	for id in ["heal", "shield", "force"]:
		if id in queue:
			buffs.append(id)
	if not buffs.is_empty() and zone_cooldown > 0.0:
		_msg = "La zona se recarga (%.0fs)" % ceilf(zone_cooldown)
		return
	if queue.is_empty():
		_bolts(1, 1)          # chispita para no quedar indefenso
		return
	var bolts = damage * (1 + power)
	if damage == 0 and buffs.is_empty():
		bolts = power * 2
	if bolts > 0:
		_bolts(bolts, 3)
	if not buffs.is_empty():
		var zone = ZONE.new()
		zone.buffs = buffs
		zone.radius = 3.6 if power > 0 else 2.6
		zone.duration = 9.0 if power > 0 else 6.0
		player.get_parent().add_child(zone)
		zone.global_position = Vector3(player.global_position.x, 0.06, player.global_position.z)
		zone_cooldown = 8.0
	queue.clear()
	_msg = "Mantén CLICK DER y dibuja una runa"

func _bolts(count: int, damage: int) -> void:
	var parent = player._bullets_node if is_instance_valid(player._bullets_node) else player.get_parent()
	var aim: Vector3 = player._aim_world - player.global_position
	aim.y = 0.0
	aim = aim.normalized() if aim.length() > 0.1 else Vector3.FORWARD
	var bonus: int = player.bullet_damage - 1 if "bullet_damage" in player else 0
	if player.mage_force_time > 0.0:
		bonus += 2
	for i in count:
		var dir = aim.rotated(Vector3.UP, (i - (count - 1) * 0.5) * 0.28)
		var b = BULLET.instantiate()
		parent.add_child(b)
		b.global_position = player.global_position + dir * 0.7
		b.setup(dir, false, 12.0, damage + maxi(bonus, 0), "arcane_orb", 1.0)
		b.shooter = player
	SoundManager.play_laser()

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

func _draw_ui() -> void:
	var view = _canvas.size

	# lista de las 5 runas a la izquierda
	var y := 170.0
	_canvas.draw_rect(Rect2(12, y - 8, 132, 5 * 56 + 12), Color(0.08, 0.04, 0.12, 0.82))
	for id in Runes.ORDER:
		var info = Runes.INFO[id]
		_rune_icon(id, Rect2(24, y + 8, 30, 30), info["color"], 3.0)
		_text(Vector2(66, y + 30), info["name"], 14, info["color"])
		y += 56.0

	# libro abierto abajo al centro
	var c = Vector2(view.x * 0.5 + 40.0, view.y - 108.0)
	_canvas.draw_rect(Rect2(c + Vector2(-134, -54), Vector2(268, 108)), Color(0.28, 0.14, 0.48))
	for side in [-1.0, 1.0]:
		var page = PackedVector2Array([c + Vector2(0, -42), c + Vector2(side * 122, -52), c + Vector2(side * 122, 40), c + Vector2(0, 48)])
		_canvas.draw_colored_polygon(page, Color(0.93, 0.87, 0.70))
	_canvas.draw_line(c + Vector2(0, -42), c + Vector2(0, 48), Color(0.45, 0.30, 0.20), 3.0)
	for i in 2:
		var slot = Rect2(c + Vector2(-88 if i == 0 else 36, -28), Vector2(52, 52))
		if i < queue.size():
			_rune_icon(queue[i], slot, Runes.INFO[queue[i]]["color"].darkened(0.25), 6.0)
		else:
			_text(slot.position + Vector2(20, 34), "?", 22, Color(0.55, 0.45, 0.35))
	var note = _msg
	if zone_cooldown > 0.0:
		note += "   (zona %.0fs)" % ceilf(zone_cooldown)
	_text(Vector2(c.x - 220, c.y + 66), note, 13, Color.WHITE, 440.0)

	# trazo mientras dibujas
	if _stroke.size() > 1:
		_canvas.draw_polyline(_stroke, Color(0.8, 0.55, 1.0, 0.45), 14.0)
		_canvas.draw_polyline(_stroke, Color.WHITE, 4.0)
