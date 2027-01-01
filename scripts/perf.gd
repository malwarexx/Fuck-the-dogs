extends RefCounted
# Junta mallas repetidas: menos trabajo para la GPU a cambio de un poco de RAM.
# Las opciones de rendimiento están en ajustes.gd.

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
