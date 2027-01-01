extends RefCounted
# Balas en 2D: cada tipo se fotografía una vez y luego es un par de planos con esa imagen.

const Bake = preload("res://scripts/sprite_bake.gd")
const CELL := 64

static var _ready_types: Dictionary = {}   # clave -> [malla, material] (o null mientras se crea)

static func apply(bullet: Node3D, mesh_node: MeshInstance3D, deco: Node3D) -> void:
	var type: String = bullet.projectile_type
	if type in ["crescent_wave", "pelu_shockwave"]:
		return   # ya son sprites o efectos propios
	var source: Node3D = deco if deco != null else mesh_node
	var mat: Material = mesh_node.material_override
	var key := "%s_%s_%s" % [type, bullet.is_enemy, mat.get_instance_id() if deco == null and mat != null else 0]
	if not _ready_types.has(key):
		_ready_types[key] = null
		var copy: Node3D = source.duplicate(0)
		copy.transform = Transform3D.IDENTITY if source == mesh_node else source.transform
		_bake(bullet.get_tree(), key, copy)
		return
	var baked = _ready_types[key]
	if baked == null:
		return
	if deco != null:
		deco.visible = false
	mesh_node.mesh = baked[0]
	mesh_node.material_override = baked[1]

static func _bounds(node: Node3D, xf: Transform3D, acc: Array) -> void:
	if node is MeshInstance3D and node.mesh != null:
		var box: AABB = xf * node.mesh.get_aabb()
		acc[0] = box if acc[0] == null else acc[0].merge(box)
	for child in node.get_children():
		if child is Node3D:
			_bounds(child, xf * child.transform, acc)

static func _bake(tree: SceneTree, key: String, model: Node3D) -> void:
	var acc: Array = [null]
	_bounds(model, model.transform, acc)
	if acc[0] == null:
		model.free()
		return
	var box: AABB = acc[0]
	var world := maxf(box.size.x, maxf(box.size.y, box.size.z)) * 1.25
	var center := box.get_center()
	var flat: bool = box.size.z > box.size.x * 1.5   # alargada: flecha, hueso...
	var cells: Array = []
	# columna 0: vista de lado (o de frente si es redonda); columna 1: vista desde arriba
	for col in 2:
		var holder := Node3D.new()
		var turn := Basis()
		if flat:
			turn = Basis(Vector3.UP, -PI / 2.0) if col == 0 else Basis(Vector3.UP, -PI / 2.0) * Basis(Vector3.FORWARD, PI / 2.0)
		var copy: Node3D = model.duplicate(0)
		copy.transform = Transform3D(turn, turn * -center) * copy.transform
		copy.visible = true
		holder.add_child(copy)
		cells.append({"node": holder, "col": col, "row": 0, "feet": 0.0})
	model.free()
	var tex: ImageTexture = await Bake.render(tree, cells, 2, 1, CELL, world, 0.0)
	if tex == null:
		return
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.albedo_texture = tex
	var mesh: Mesh
	if flat:
		# dos planos cruzados a lo largo de la dirección de vuelo (-Z)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var h := world * 0.5
		for plane in [[Vector3.UP, 0.0], [Vector3.RIGHT, 0.5]]:
			var side: Vector3 = plane[0] * h
			var u0: float = plane[1]
			var pts := [[Vector3(0, 0, h) + side, Vector2(u0, 0)], [Vector3(0, 0, -h) + side, Vector2(u0 + 0.5, 0)],
					[Vector3(0, 0, -h) - side, Vector2(u0 + 0.5, 1)], [Vector3(0, 0, h) - side, Vector2(u0, 1)]]
			for i in [0, 1, 2, 0, 2, 3]:
				st.set_uv(pts[i][1])
				st.add_vertex(center + pts[i][0])
		mesh = st.commit()
	else:
		var q := QuadMesh.new()
		q.size = Vector2(world, world)
		q.center_offset = Vector3.ZERO
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
		m.uv1_scale = Vector3(0.5, 1, 1)
		mesh = q
	_ready_types[key] = [mesh, m]
