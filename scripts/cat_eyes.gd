extends RefCounted
# Abre y cierra los ojos de cualquier gatito (para parpadeos y desmayos)
static func find(root: Node) -> Array:
	var out: Array = []
	for n in root.find_children("Ojo*", "Node3D", true, false) + root.find_children("Brillo*", "Node3D", true, false):   # mago
		out.append({"node": n, "ocultar": str(n.name).begins_with("Brillo")})
	for n in root.find_children("EyesN*", "Node3D", true, false):   # catknight
		out.append({"node": n})
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m = mi.material_override
		if mi.mesh == null or not m is StandardMaterial3D or m.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED or m.transparency != 0:
			continue
		var box: AABB = mi.mesh.get_aabb()
		var c: float = box.get_center().y
		if mi.name in ["Eyes", "Pupils", "Shine"] or (mi.name != "Whiskers" and c > 0.62 and c < 0.78 and box.size.y < 0.2):
			out.append({"mi": mi, "mat": m, "y": mi.position.y, "c": c})
	return out

static func set_open(eyes: Array, open: float) -> void:
	for e in eyes:
		if e.has("node"):
			if is_instance_valid(e["node"]):
				if e.get("ocultar", false):
					e["node"].visible = open > 0.5
					continue
				e["node"].scale.y = lerpf(0.14, 1.0, open)
			continue
		var mi: MeshInstance3D = e["mi"]
		if not is_instance_valid(mi):
			continue
		if mi.name in ["Pupils", "Shine"]:
			mi.visible = open > 0.5
			continue
		var s := lerpf(0.14, 1.0, open)
		mi.scale.y = s
		mi.position.y = e["y"] + e["c"] * (1.0 - s)
		var mat: StandardMaterial3D = e["mat"]
		if open < 0.5:
			mat = mat.duplicate()
			mat.albedo_color = mat.albedo_color.darkened(0.75)
			mat.emission_enabled = false
		mi.material_override = mat
