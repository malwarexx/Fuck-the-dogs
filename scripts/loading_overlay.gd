extends CanvasLayer
# Fade + pantalla de carga. Vive en la raíz, así sobrevive al cambio de escena.

const GAME_SCENE := "res://scenes/main.tscn"
const MESH_DIR := "res://assets/baked/meshes/"

var _black: ColorRect
var _art: LoadingArt

func _ready() -> void:
	layer = 128
	process_mode = Node.PROCESS_MODE_ALWAYS
	_black = ColorRect.new()
	_black.color = Color(0.02, 0.01, 0.04)
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.modulate.a = 0.0
	add_child(_black)
	_art = LoadingArt.new()
	_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_art.modulate.a = 0.0
	add_child(_art)
	_run()

func _fade(node: CanvasItem, alpha: float, time: float) -> void:
	var tw = create_tween()
	tw.tween_property(node, "modulate:a", alpha, time)
	await tw.finished

func _run() -> void:
	SoundManager.fade_out_music(1.6)
	await get_tree().create_timer(1.2).timeout   # la música del menú se apaga antes de cargar
	await _fade(_black, 1.0, 0.45)   # 1) fade desde el menú
	await _fade(_art, 1.0, 0.30)     # 2) pantalla de carga
	var started = Time.get_ticks_msec()

	var paths: Array[String] = [GAME_SCENE]
	for file in DirAccess.get_files_at(MESH_DIR):
		var res_path = MESH_DIR + file.trim_suffix(".remap")
		if res_path.ends_with(".res"):
			paths.append(res_path)
	for path in paths:
		ResourceLoader.load_threaded_request(path)

	var busy = true
	while busy:
		busy = false
		var total = 0.0
		for path in paths:
			var prog: Array = []
			if ResourceLoader.load_threaded_get_status(path, prog) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				busy = true
				total += prog[0] if prog.size() > 0 else 0.0
			else:
				total += 1.0
		_art.target = total / paths.size() * 0.85
		await get_tree().process_frame

	var keep: Array = []   # mantiene los meshes en memoria
	for path in paths:
		keep.append(ResourceLoader.load_threaded_get(path))

	get_tree().change_scene_to_packed(keep[0])   # 3) el juego arranca tapado
	_art.target = 0.97
	var waited = 0.0
	while waited < 12.0:
		var scene = get_tree().current_scene
		if scene != null and scene.has_meta("booted"):
			break
		await get_tree().process_frame
		waited += get_process_delta_time()

	_art.target = 1.0
	while _art.shown < 0.995 or Time.get_ticks_msec() - started < 1800:
		await get_tree().process_frame

	_black.modulate.a = 0.0
	await _fade(_art, 0.0, 0.5)      # 4) aparece el juego
	queue_free()


class LoadingArt extends Control:
	const TIPS: Array[String] = [
		"Las cajitas a veces esconden comida felina.",
		"Diamond puede saltar por encima de las balas.",
		"La TNT no distingue entre gatos y perros.",
		"El tercer mordisco de Pelu es el bueno.",
	]
	var target: float = 0.0
	var shown: float = 0.0
	var _t: float = 0.0
	var _tip: String = TIPS.pick_random()

	func _process(delta: float) -> void:
		_t += delta
		shown = move_toward(shown, target, delta * 1.1)
		queue_redraw()

	func _text(text: String, y: float, font_size: int, color: Color) -> void:
		var font = ThemeDB.fallback_font
		draw_string_outline(font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, 8, Color.BLACK)
		draw_string(font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, color)

	func _draw() -> void:
		var w = size.x
		var h = size.y
		# cielo en bandas estilo PS2
		for i in range(16):
			var col = Color(0.05, 0.02, 0.10).lerp(Color(0.45, 0.10, 0.22), i / 15.0)
			draw_rect(Rect2(0, h * i / 16.0, w, h / 16.0 + 1), col)
		for i in range(50):
			var p = Vector2(fmod(i * 197.0, w), fmod(i * 89.0, h * 0.5))
			var a = 0.4 + 0.4 * sin(_t * 2.0 + i)
			draw_rect(Rect2(p, Vector2(3, 3)), Color(1, 1, 0.9, a))
		draw_circle(Vector2(w * 0.78, h * 0.30), 80, Color(1.0, 0.86, 0.55))
		draw_circle(Vector2(w * 0.78 + 24, h * 0.30 - 18), 66, Color(0.98, 0.78, 0.50))

		_text("FUCK DE DOGS", h * 0.18, 62, Color(1.0, 0.76, 0.22))

		# suelo que corre
		var ground = h * 0.68
		draw_rect(Rect2(0, ground, w, h - ground), Color(0.07, 0.04, 0.08))
		for i in range(20):
			var x = fposmod(i * 64.0 - _t * 260.0, w + 64.0) - 64.0
			draw_rect(Rect2(x, ground + 6, 34, 6), Color(0.22, 0.12, 0.22))

		# gato huyendo de tres perros
		_runner(Vector2(w * 0.62, ground), Color(0.16, 0.13, 0.22), Color(0.5, 1.0, 0.6), true, 0.0)
		_runner(Vector2(w * 0.38, ground), Color(0.55, 0.30, 0.18), Color(1.0, 0.25, 0.2), false, 1.0)
		_runner(Vector2(w * 0.25, ground), Color(0.45, 0.50, 0.60), Color(1.0, 0.25, 0.2), false, 2.2)
		_runner(Vector2(w * 0.12, ground), Color(0.35, 0.20, 0.14), Color(1.0, 0.25, 0.2), false, 3.4)

		# barra de carga
		var bar = Rect2(w * 0.22, h * 0.80, w * 0.56, 24)
		draw_rect(bar.grow(5), Color.BLACK)
		draw_rect(bar, Color(0.16, 0.09, 0.18))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * shown, bar.size.y)), Color(1.0, 0.55, 0.20))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * shown, 6)), Color(1.0, 0.82, 0.40))
		_text("CARGANDO CALABOZO" + ".".repeat(int(_t * 3.0) % 4), h * 0.89, 22, Color.WHITE)
		_text(_tip, h * 0.95, 17, Color(0.75, 0.68, 0.82))

	func _runner(feet: Vector2, body: Color, eye: Color, is_cat: bool, phase: float) -> void:
		var step = sin(_t * 14.0 + phase)
		var base = feet + Vector2(0, -absf(step) * 7.0)
		var px = func(x: float, y: float, bw: float, bh: float, col: Color):
			draw_rect(Rect2(base + Vector2(x, y), Vector2(bw, bh)), col)
		for leg in [-34.0, -16.0, 8.0, 24.0]:
			var off = step * 8.0 if leg < 0 else -step * 8.0
			px.call(leg + off, -20, 10, 20, body.darkened(0.3))
		px.call(-38, -48, 70, 30, body)
		px.call(16, -74, 38, 34, body)
		if is_cat:
			px.call(16, -86, 10, 12, body)
			px.call(44, -86, 10, 12, body)
			px.call(-48, -76, 10, 36, body)
		else:
			px.call(12, -76, 10, 24, body.darkened(0.4))
			px.call(52, -58, 16, 14, body.lightened(0.15))
			px.call(-52, -54 + step * 4.0, 16, 9, body)
		px.call(40, -66, 8, 8, eye)
