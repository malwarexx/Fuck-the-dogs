extends RefCounted
# "Fotografía" modelos 3D en una sola imagen para usarlos después como sprites.
# cells: [{"node": Node3D, "col": int, "row": int, "feet": float}]; cada nodo se libera al terminar.

static func render(tree: SceneTree, cells: Array, cols: int, rows: int, cell_px: int, world: float, pitch: float) -> ImageTexture:
	var view := SubViewport.new()
	view.size = Vector2i(cell_px * cols, cell_px * rows)
	view.own_world_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	tree.root.add_child(view)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.70, 0.68, 0.85)
	env.environment.ambient_light_energy = 0.95
	view.add_child(env)
	for l in [[Vector3(-40, -35, 0), Color(1.0, 0.90, 0.75), 0.95], [Vector3(-15, 140, 0), Color(0.40, 0.65, 1.0), 0.70]]:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = l[0]
		sun.light_color = l[1]
		sun.light_energy = l[2]
		view.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = world * rows
	view.add_child(cam)
	cam.rotation_degrees.x = pitch
	cam.position = cam.basis.z * 40.0
	cam.current = true
	for c in cells:
		var node: Node3D = c["node"]
		var center: Vector3 = cam.basis.x * ((c["col"] - (cols - 1) * 0.5) * world) + cam.basis.y * (((rows - 1) * 0.5 - c["row"]) * world)
		node.position = center - Vector3(0, c["feet"], 0)
		view.add_child(node)
	for i in 3:
		await tree.process_frame
	await RenderingServer.frame_post_draw
	var img := view.get_texture().get_image()
	view.queue_free()
	if img == null or img.is_empty() or img.get_used_rect().size == Vector2i.ZERO:
		return null
	return ImageTexture.create_from_image(img)
