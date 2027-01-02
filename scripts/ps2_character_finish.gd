extends RefCounted
class_name PS2CharacterFinish

# Ajuste visual solamente: no modifica movimiento, ataques ni estadísticas.
static func apply_to_character(visual_root: Node3D, _character_id: String) -> void:
	if visual_root == null or not is_instance_valid(visual_root):
		return

	var meshes := visual_root.find_children("*", "MeshInstance3D", true, false)
	for item in meshes:
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue

		if mesh_instance.material_override is StandardMaterial3D:
			mesh_instance.material_override = _finish_material(mesh_instance.material_override as StandardMaterial3D)

		for surface in range(mesh_instance.mesh.get_surface_count()):
			var current := mesh_instance.get_active_material(surface)
			if current is StandardMaterial3D:
				mesh_instance.set_surface_override_material(surface, _finish_material(current as StandardMaterial3D))

static func _finish_material(source: StandardMaterial3D) -> StandardMaterial3D:
	var material := source.duplicate() as StandardMaterial3D
	if material == null:
		return source

	var color := material.albedo_color
	var luminance := color.r * 0.299 + color.g * 0.587 + color.b * 0.114
	var neutral := Color(luminance, luminance, luminance, color.a)
	var desaturated := color.lerp(neutral, 0.20)

	material.albedo_color = Color(
		desaturated.r * 0.74,
		desaturated.g * 0.74,
		desaturated.b * 0.74,
		color.a
	)
	material.roughness = maxf(material.roughness, 0.82)
	material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return material
