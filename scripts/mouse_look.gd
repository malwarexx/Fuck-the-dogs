extends CanvasLayer
# Cursor pixel art y cámara libre: con la tecla "cam_lock" (C) el cursor se bloquea y el mouse gira la cámara

const SENSITIVITY := 0.0035
const DRAW_SENSITIVITY := 0.0016   # dibujando: el trazo queda "pintado" en el aire

static var _cursor: ImageTexture = null
var player: Node3D = null
var locked := false
var _cross: Control

static func apply_cursor() -> void:
	if _cursor == null:
		var art := [
			"##..........", "#W#.........", "#WW#........", "#WYW#.......", "#WYYW#......", "#WYYYW#.....",
			"#WYYYYW#....", "#WYYYYYW#...", "#WYYWWWWW#..", "#WYW#CC#....", "#WW##CC#....", "#W#..#CC#...",
			"##...#CC#...", "......##....",
		]
		var colors := {"#": Color(0.07, 0.04, 0.12), "W": Color.WHITE, "Y": Color(1.0, 0.78, 0.22), "C": Color(0.40, 0.92, 1.0)}
		var img := Image.create_empty(12, art.size(), false, Image.FORMAT_RGBA8)
		for y in art.size():
			for x in 12:
				var ch: String = art[y][x]
				if colors.has(ch):
					img.set_pixel(x, y, colors[ch])
		img.resize(36, art.size() * 3, Image.INTERPOLATE_NEAREST)
		_cursor = ImageTexture.create_from_image(img)
	Input.set_custom_mouse_cursor(_cursor, Input.CURSOR_ARROW, Vector2(1, 1))
	Input.set_custom_mouse_cursor(_cursor, Input.CURSOR_POINTING_HAND, Vector2(1, 1))

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# cámara libre desde el inicio para todos, incluido Chocolate (C la suelta)
	locked = is_instance_valid(player)
	layer = 5
	apply_cursor()
	_cross = Control.new()
	_cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cross.draw.connect(func():
		var on_enemy: bool = is_instance_valid(player) and ("_aim_on_enemy" in player) and player._aim_on_enemy
		var col := Color(1.0, 0.22, 0.30) if on_enemy else Color(1.0, 0.84, 0.32)
		var gap := 4.0 if on_enemy else 6.0
		var tip := 10.0 if on_enemy else 12.0
		for d in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			_cross.draw_line(d * (gap - 1.0), d * (tip + 1.0), Color(0, 0, 0, 0.85), 5.0)
			_cross.draw_line(d * gap, d * tip, col, 2.2)
		if on_enemy:
			_cross.draw_circle(Vector2.ZERO, 2.0, col))
	add_child(_cross)

func _is_drawing_rune() -> bool:
	if not is_instance_valid(player) or player.character_id != "mago":
		return false
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not player.is_cinematic_frozen

func _process(_delta: float) -> void:
	# en pausa, cartas o fin de partida el cursor se suelta solo
	var main := get_tree().current_scene
	var menu: bool = get_tree().paused or (main != null and (main.get("is_game_over") == true or main.get("is_victory") == true))
	var cards: CanvasLayer = main.get("_card_layer") if main != null else null
	if cards != null and cards.visible:
		menu = true   # hay cartas en pantalla: se necesita el cursor
	var want := Input.MOUSE_MODE_CAPTURED if locked and not menu else Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != want:
		Input.mouse_mode = want
	_cross.visible = locked and not menu and not (player.is_cinematic_frozen and main.get("_run_ready") != true)
	if _cross.visible:
		var book = player.get("_mage_book")
		if _is_drawing_rune() and book != null:
			# con el mouse bloqueado el pincel es el centro de la pantalla
			_cross.position = get_viewport().get_visible_rect().size * 0.5 if locked else book.brush_screen_pos()
		else:
			_cross.position = get_viewport().get_visible_rect().size * Vector2(0.5, 0.5)
		_cross.queue_redraw()

func _input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and Controls.matches_event("cam_lock", event):
		locked = not locked
	elif event is InputEventMouseMotion and not get_tree().paused:
		if locked and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			var drawing := _is_drawing_rune()
			# Al dibujar con Chocolate, la cámara rota suave y el mouse permanece capturado (no queda libre)
			var sens := SENSITIVITY
			if drawing:   # la mira no se mueve: se dibuja girando la cámara
				var book = player.get("_mage_book")
				if book != null and book.has_method("add_locked_delta"):
					book.add_locked_delta(event.relative)
					sens = DRAW_SENSITIVITY
			player.cam_yaw = wrapf(player.cam_yaw - event.relative.x * sens, -PI, PI)
			player.tilt_camera(event.relative.y * sens)
		elif locked and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not _is_menu_open():
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:   # sin bloquear: arrastra la rueda
			player.cam_yaw = wrapf(player.cam_yaw - event.relative.x * SENSITIVITY, -PI, PI)
			player.tilt_camera(event.relative.y * SENSITIVITY)

func _is_menu_open() -> bool:
	var main := get_tree().current_scene
	var menu: bool = get_tree().paused or (main != null and (main.get("is_game_over") == true or main.get("is_victory") == true))
	var cards: CanvasLayer = main.get("_card_layer") if main != null else null
	if cards != null and cards.visible:
		menu = true
	return menu

func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
