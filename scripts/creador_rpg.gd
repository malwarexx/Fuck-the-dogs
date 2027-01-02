extends CanvasLayer
# Creador de personaje estilo RPG clásico
const G = preload("res://scripts/gato_base.gd")
const FILAS := [["raza", "Raza"], ["clase", "Clase"], ["pelo", "Color de pelo"], ["ojos", "Ojos"], ["orejas", "Orejitas"], ["cabeza", "Cabeza"], ["espalda", "Espalda"], ["cintura", "Cintura"]]
var _mundo: SubViewport
var _modelo: Node3D
var _textos := {}

func _ready() -> void:
	layer = 60
	G.cargar()
	var fondo := ColorRect.new()
	fondo.color = Color(0.07, 0.05, 0.11)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.add_child(centro)
	var todo := VBoxContainer.new()
	centro.add_child(todo)
	var titulo := Label.new()
	titulo.text = "CREAR PERSONAJE"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 40)
	todo.add_child(titulo)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 28)
	todo.add_child(fila)
	var marco := SubViewportContainer.new()
	fila.add_child(marco)
	_mundo = SubViewport.new()
	_mundo.size = Vector2i(340, 440)
	_mundo.own_world_3d = true
	_mundo.transparent_bg = true
	marco.add_child(_mundo)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.95, 3.0)
	cam.fov = 40
	_mundo.add_child(cam)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-35, 25, 0)
	_mundo.add_child(luz)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.65, 0.62, 0.8)
	_mundo.add_child(env)
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 4)
	fila.add_child(lista)
	for f in FILAS:
		var linea := HBoxContainer.new()
		lista.add_child(linea)
		var nombre := Label.new()
		nombre.text = f[1]
		nombre.custom_minimum_size.x = 150
		linea.add_child(nombre)
		_boton(linea, "<", 44, _cambiar.bind(f[0], -1))
		var valor := Label.new()
		valor.custom_minimum_size.x = 160
		valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		linea.add_child(valor)
		_textos[f[0]] = valor
		_boton(linea, ">", 44, _cambiar.bind(f[0], 1))
	_boton(lista, "CREAR", 0, _crear)
	_boton(lista, "VOLVER", 0, queue_free)
	_refrescar()

func _boton(padre: Node, texto: String, ancho: int, accion: Callable) -> void:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(ancho, 44)
	b.pressed.connect(accion)
	padre.add_child(b)

func _cambiar(k: String, paso: int) -> void:
	if k == "clase":
		G.datos[k] = G.CLASES[posmod(G.CLASES.find(G.datos[k]) + paso, G.CLASES.size())]
	else:
		var lista: Array = {"raza": G.RAZAS, "pelo": G.PELO, "ojos": G.OJOS, "orejas": G.OREJAS, "cabeza": G.CABEZA, "espalda": G.ESPALDA, "cintura": G.CINTURA}[k]
		G.datos[k] = posmod(int(G.datos[k]) + paso, lista.size())
	G.guardar_borrador = true
	SoundManager.play_hit()
	_refrescar()

func _refrescar() -> void:
	var d := G.datos
	_textos["raza"].text = G.RAZAS[d["raza"]][0]
	_textos["clase"].text = G.N_CLASE[maxi(0, G.CLASES.find(d["clase"]))]
	_textos["pelo"].text = G.PELO[d["pelo"]][0]
	_textos["ojos"].text = G.OJOS[d["ojos"]][0]
	_textos["orejas"].text = G.OREJAS[d["orejas"]]
	_textos["cabeza"].text = G.CABEZA[d["cabeza"]]
	_textos["espalda"].text = G.ESPALDA[d["espalda"]]
	_textos["cintura"].text = G.CINTURA[d["cintura"]]
	if _modelo != null:
		_modelo.queue_free()
	var rig: Dictionary = G.construir(d["clase"])
	if rig.has("book"):
		rig["book"].visible = false
	for g in rig["root"].find_children("Claws*", "MeshInstance3D", true, false):
		g.visible = false
	_modelo = rig["root"]
	_modelo.rotation.y = 0.35
	_mundo.add_child(_modelo)

func _process(delta: float) -> void:
	if _modelo != null:
		_modelo.rotation.y += delta * 0.6

func _crear() -> void:
	G.guardar()
	G.guardar_borrador = false
	Player.selected_character = G.datos["clase"]
	CatCreator.set_class_id(G.datos["clase"])
	get_tree().reload_current_scene()

func _input(event: InputEvent) -> void:
	if event is InputEventKey:   # el menú de atrás no reacciona
		if event.pressed and event.keycode == KEY_ESCAPE:
			G.guardar_borrador = false
			queue_free()
		get_viewport().set_input_as_handled()
