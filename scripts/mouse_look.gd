extends CanvasLayer
# Cursor pixel art y cámara libre: con la tecla "cam_lock" (C) el cursor se bloquea y el mouse gira la cámara

const SENSITIVITY := 0.0035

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
	# cámara libre desde el inicio (C la suelta). Chocolate empieza con cursor para dibujar
	locked = is_instance_valid(player) and player.character_id != "mago"
	layer = 5
	apply_cursor()
	_cross = Control.new()
	_cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cross.draw.connect(func():
		for d in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			_cross.draw_line(d * 5.0, d * 12.0, Color(0, 0, 0, 0.8), 5.0)
			_cross.draw_line(d * 6.0, d * 11.0, Color(1.0, 0.82, 0.3), 2.0))
	add_child(_cross)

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
	_cross.visible = locked and not menu
	_cross.position = get_viewport().get_visible_rect().size * Vector2(0.5, 0.5)

func _input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and Controls.matches_event("cam_lock", event):
		locked = not locked
	elif event is InputEventMouseMotion and not get_tree().paused:
		if locked and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			player.cam_yaw = wrapf(player.cam_yaw - event.relative.x * SENSITIVITY, -PI, PI)
			player.tilt_camera(event.relative.y * SENSITIVITY)
		elif event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:   # sin bloquear: arrastra la rueda
			player.cam_yaw = wrapf(player.cam_yaw - event.relative.x * SENSITIVITY, -PI, PI)
			player.tilt_camera(event.relative.y * SENSITIVITY)

func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
