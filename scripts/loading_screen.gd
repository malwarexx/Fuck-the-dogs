extends Control
# ==============================================================================
# PANTALLA DE CARGA — aparece entre el menú y main.tscn
# Precarga todos los assets bakeados en segundo plano con ResourceLoader async,
# luego hace la transición iris a la escena principal.
# ==============================================================================

const NEXT_SCENE := "res://scenes/main.tscn"

# Lista de todos los recursos a precargar
const PRELOAD_PATHS: Array[String] = [
	# Meshes de personajes
	"res://assets/baked/meshes/char_cat_mesh_body.res",
	"res://assets/baked/meshes/char_cat_mesh_chest.res",
	"res://assets/baked/meshes/char_cat_mesh_ear.res",
	"res://assets/baked/meshes/char_cat_mesh_eye.res",
	"res://assets/baked/meshes/char_cat_mesh_hem.res",
	"res://assets/baked/meshes/char_diamond_mesh_body.res",
	"res://assets/baked/meshes/char_diamond_mesh_chest.res",
	"res://assets/baked/meshes/char_diamond_mesh_ear.res",
	"res://assets/baked/meshes/char_diamond_mesh_eye.res",
	"res://assets/baked/meshes/char_diamond_mesh_hem.res",
	"res://assets/baked/meshes/char_negro_mesh_body.res",
	"res://assets/baked/meshes/char_negro_mesh_chest.res",
	"res://assets/baked/meshes/char_negro_mesh_claw.res",
	"res://assets/baked/meshes/char_negro_mesh_ear.res",
	"res://assets/baked/meshes/char_negro_mesh_eye.res",
	"res://assets/baked/meshes/char_negro_mesh_hem.res",
	"res://assets/baked/meshes/char_negro_mesh_pupil.res",
	"res://assets/baked/meshes/char_negro_mesh_shine.res",
	"res://assets/baked/meshes/char_pelu_mesh_body.res",
	"res://assets/baked/meshes/char_pelu_mesh_bow.res",
]

# Rutas extra opcionales — se agregan dinámicamente si existen
const EXTRA_SCAN_DIRS: Array[String] = [
	"res://assets/baked/meshes/",
	"res://assets/baked/textures/",
]

var _queue: Array[String] = []
var _total: int = 0
var _loaded: int = 0
var _current_path: String = ""
var _done: bool = false
var _transitioning: bool = false

# Nodos UI — construidos en código para no depender de una escena
var _bar: ProgressBar
var _status: Label
var _bg: ColorRect

func _ready() -> void:
	_build_ui()
	_build_queue()
	_total = _queue.size()
	if _total == 0:
		_start_transition()
		return
	_load_next()

func _build_ui() -> void:
	anchor_right = 1.0
	anchor_bottom = 1.0

	_bg = ColorRect.new()
	_bg.color = Color(0.04, 0.03, 0.05)
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)

	# Título
	var title = Label.new()
	title.text = "FUCK DE DOGS"
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.position = Vector2(-200, 180)
	title.size = Vector2(400, 60)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.95, 0.72, 0.22))
	add_child(title)

	# Subtítulo
	var sub = Label.new()
	sub.text = "CARGANDO..."
	sub.set_anchors_preset(Control.PRESET_CENTER_TOP)
	sub.position = Vector2(-150, 240)
	sub.size = Vector2(300, 30)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", Color(0.6, 0.55, 0.65))
	add_child(sub)

	# Barra de progreso
	_bar = ProgressBar.new()
	_bar.min_value = 0.0
	_bar.max_value = 1.0
	_bar.value = 0.0
	_bar.show_percentage = false
	_bar.set_anchors_preset(Control.PRESET_CENTER)
	_bar.position = Vector2(-220, -16)
	_bar.size = Vector2(440, 18)
	var bar_bg = StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.12, 0.08, 0.14)
	bar_bg.set_corner_radius_all(4)
	_bar.add_theme_stylebox_override("background", bar_bg)
	var bar_fill = StyleBoxFlat.new()
	bar_fill.bg_color = Color(0.72, 0.42, 0.90)
	bar_fill.set_corner_radius_all(4)
	_bar.add_theme_stylebox_override("fill", bar_fill)
	add_child(_bar)

	# Label de estado (nombre del archivo actual)
	_status = Label.new()
	_status.text = ""
	_status.set_anchors_preset(Control.PRESET_CENTER)
	_status.position = Vector2(-220, 10)
	_status.size = Vector2(440, 24)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 11)
	_status.add_theme_color_override("font_color", Color(0.45, 0.42, 0.50))
	add_child(_status)

func _build_queue() -> void:
	# Agregar rutas del array constante si el archivo existe
	for path in PRELOAD_PATHS:
		if ResourceLoader.exists(path) and not (path in _queue):
			_queue.append(path)
	# Escanear carpetas extra para agarrar todo lo que no está listado explícitamente
	for dir_path in EXTRA_SCAN_DIRS:
		var dir = DirAccess.open(dir_path)
		if dir == null:
			continue
		dir.list_dir_begin()
		var fname = dir.get_next()
		while fname != "":
			if not dir.current_is_dir():
				var full = dir_path + fname
				if ResourceLoader.exists(full) and not (full in _queue):
					_queue.append(full)
			fname = dir.get_next()
		dir.list_dir_end()

func _load_next() -> void:
	if _queue.is_empty():
		_done = true
		_start_transition()
		return
	_current_path = _queue[0]
	_queue.remove_at(0)
	var short = _current_path.get_file()
	_status.text = short
	ResourceLoader.load_threaded_request(_current_path)

func _process(_delta: float) -> void:
	if _done or _transitioning:
		return
	if _current_path == "":
		return

	var progress_arr: Array = []
	var status = ResourceLoader.load_threaded_get_status(_current_path, progress_arr)

	match status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			# Progreso parcial dentro del recurso actual
			var file_prog = progress_arr[0] if progress_arr.size() > 0 else 0.0
			var overall = (float(_loaded) + file_prog) / float(_total)
			_bar.value = overall

		ResourceLoader.THREAD_LOAD_LOADED:
			# Recurso listo — descartamos la referencia, el caché de Godot lo retiene
			ResourceLoader.load_threaded_get(_current_path)
			_loaded += 1
			_bar.value = float(_loaded) / float(_total)
			_load_next()

		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			# Si falla, seguimos con el siguiente sin bloquear
			_loaded += 1
			_load_next()

func _start_transition() -> void:
	if _transitioning:
		return
	_transitioning = true
	_status.text = "¡LISTO!"
	_bar.value = 1.0
	# Breve pausa para que se vea la barra llena, luego iris + cambio de escena
	await get_tree().create_timer(0.3).timeout
	var iris = _IrisClose.new()
	add_child(iris)
	iris.call_deferred("close_then", func():
		get_tree().change_scene_to_file(NEXT_SCENE)
	)

class _IrisClose extends ColorRect:
	func _ready() -> void:
		color = Color.WHITE
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat = ShaderMaterial.new()
		mat.shader = load("res://shaders/iris_wipe.gdshader")
		material = mat
		mat.set_shader_parameter("radius", 0.80)
	func close_then(cb: Callable) -> void:
		var mat = material as ShaderMaterial
		var tw = create_tween()
		tw.tween_method(func(r: float): mat.set_shader_parameter("radius", r),
			0.80, 0.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_callback(cb)
