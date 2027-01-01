extends Node
# Rendimiento: sin bloqueo de VSync, tope 60, modo ligero (F3) y contador (F4).
# También junta mallas repetidas: menos trabajo para la GPU a cambio de un poco de RAM.

static var low: bool = false
var _label: Label
var _clock: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 60
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_label = Label.new()
	_label.position = Vector2(12, 140)
	_label.add_theme_font_size_override("font_size", 13)
	_label.add_theme_constant_override("outline_size", 5)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.visible = false
	layer.add_child(_label)
	apply()

func apply() -> void:
	get_viewport().scaling_3d_scale = 0.5 if low else 0.72

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	if event.keycode == KEY_F3:
		low = not low
		apply()
		_label.visible = true
	elif event.keycode == KEY_F4:
		_label.visible = not _label.visible

func _process(delta: float) -> void:
	_clock += delta
	if _clock < 0.5:
		return
	_clock = 0.0
	# en modo ligero se esconden las sombras y rayos transparentes (cuestan mucho relleno)
	var props: Node = get_parent().get("_room_props")
	if props != null:
		for child in props.get_children():
			if child is MeshInstance3D and child.material_override is StandardMaterial3D \
					and child.material_override.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				child.visible = not low
	if _label.visible:
		_label.text = "FPS %d | dibujos %d | 3D %s (F3)" % [Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "LIGERO" if low else "NORMAL"]

# Une los hijos que comparten material en una sola malla. "keep" no se toca.
static func merge(parent: Node3D, keep: Array = []) -> void:
	var groups: Dictionary = {}
	for child in parent.get_children():
		if child is MeshInstance3D and child.mesh != null and child.material_override != null \
				and child.visible and child.get_child_count() == 0 and not child in keep:
			if not groups.has(child.material_override):
				groups[child.material_override] = []
			groups[child.material_override].append(child)
	for mat in groups:
		if groups[mat].size() < 2:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for mi in groups[mat]:
			st.append_from(mi.mesh, 0, mi.transform)
			parent.remove_child(mi)
			mi.free()
		var merged := MeshInstance3D.new()
		merged.mesh = st.commit()
		merged.material_override = mat
		merged.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(merged)

# Junta las piezas fijas del gato. Lo que el código usa por separado (ojos, etc.) no se toca.
static func merge_character(player: Node) -> void:
	var keep: Array = []
	for info in player.get_property_list():
		if info["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and info["name"] != "_visuals_meshes":
			var value = player.get(info["name"])
			var list: Array = value if value is Array else (value.values() if value is Dictionary else [value])
			for item in list:
				if typeof(item) == TYPE_OBJECT and is_instance_valid(item) and item is MeshInstance3D:
					keep.append(item)
	var pivots: Array = [player.visuals]
	pivots.append_array(player.visuals.find_children("*", "Node3D", true, false))
	for pivot in pivots:
		if is_instance_valid(pivot) and not pivot is MeshInstance3D:
			var named: Array = pivot.get_children().filter(func(c): return not String(c.name).begins_with("@"))
			merge(pivot, keep + named)
	# la lista que usa el tinte de daño se rehace con las mallas nuevas
	var fresh: Array[MeshInstance3D] = []
	for mi in player.visuals.find_children("*", "MeshInstance3D", true, false):
		fresh.append(mi)
	player._visuals_meshes = fresh
