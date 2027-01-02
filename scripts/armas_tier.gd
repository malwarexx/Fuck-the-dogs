extends RefCounted
# Modelo del arma según el nivel: 0 chafa (1-3), 1 normal (4-7), 2 imponente (8+)
const G = preload("res://scripts/gato_base.gd")

static func tier(nivel: int) -> int:
	return 0 if nivel < 4 else (1 if nivel < 8 else 2)

static func luz(padre: Node3D, tam: Vector3, pos: Vector3, color: Color, giro := 0.0) -> MeshInstance3D:
	var mi := G._c(padre, tam, pos, color, giro)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	mi.material_override = m
	return mi

# Prepara un grupo "Tier" dentro del arma (una sola vez) y esconde el modelo normal si es chafa
static func _grupo(padre: Node3D, t: int, ocultar: bool, salvo: Node = null) -> Node3D:
	if padre.has_node("Tier"):
		return null
	var ocultos: Array = []
	if ocultar:
		for h in padre.get_children():
			if h is Node3D and h != salvo and h.visible:
				h.visible = false
				ocultos.append(h)
	var g := Node3D.new()
	g.set_meta("ocultos", ocultos)
	g.name = "Tier"
	padre.add_child(g)
	return g

# Deshace el modelo del nivel anterior para poder poner el nuevo
static func quitar(raiz: Node) -> void:
	for g in raiz.find_children("Tier", "Node3D", true, false):
		for n in g.get_meta("ocultos", []):
			if is_instance_valid(n):
				n.visible = true
		g.get_parent().remove_child(g)
		g.queue_free()
	for e in raiz.find_children("TierEspada*", "", true, false):
		e.get_parent().remove_child(e)
		e.queue_free()

static func guitarra(w: Node3D, t: int) -> void:
	var g := _grupo(w, t, t == 0)
	if g == null:
		return
	var carton := Color(0.66, 0.50, 0.30)
	if t == 0:   # guitarra de caja de zapatos con ligas
		G._c(g, Vector3(0.30, 0.22, 0.09), Vector3(0, -0.05, 0.10), carton, 6.0)
		G._c(g, Vector3(0.05, 0.05, 0.05), Vector3(0, -0.05, 0.15), Color(0.2, 0.12, 0.08))
		G._c(g, Vector3(0.05, 0.05, 0.50), Vector3(0, 0, 0.44), Color(0.45, 0.30, 0.15))
		G._c(g, Vector3(0.11, 0.06, 0.06), Vector3(0, 0.01, 0.70), Color(0.75, 0.75, 0.78), 18.0)
		for s in [-1.0, 1.0]:
			G._c(g, Vector3(0.008, 0.008, 0.70), Vector3(s * 0.02, 0.035, 0.34), Color(0.9, 0.3, 0.3))
	elif t == 2:   # alas de hacha en llamas
		for s in [-1.0, 1.0]:
			for k in 4:
				luz(g, Vector3(0.08, 0.30 - k * 0.05, 0.08), Vector3(s * (0.18 + k * 0.09), 0.04 * k, 0.12 - k * 0.07), Color.from_hsv(0.95 + k * 0.045, 0.85, 1.0), -s * (20.0 + k * 12.0))
		luz(g, Vector3(0.05, 0.05, 1.10), Vector3(0, 0.09, 0.55), Color(0.4, 1.0, 1.0))
		luz(g, Vector3(0.18, 0.18, 0.08), Vector3(0, 0, 1.08), Color(1.0, 0.85, 0.2), 45.0)

static func libro(rig: Dictionary, t: int) -> void:
	for lado in ["book_l", "book_r"]:
		var s := -1.0 if lado == "book_l" else 1.0
		var g := _grupo(rig[lado], t, t == 0)
		if g == null:
			continue
		if t == 0:   # cuaderno arrugado
			G._c(g, Vector3(0.11, 0.015, 0.16), Vector3(s * 0.055, 0, 0), Color(0.88, 0.85, 0.74), s * 7.0)
			for k in 3:
				G._c(g, Vector3(0.07, 0.004, 0.01), Vector3(s * 0.055, 0.018, -0.04 + k * 0.04), Color(0.35, 0.4, 0.7), s * 7.0)
		elif t == 2:   # grimorio dorado con runas flotando
			G._c(g, Vector3(0.28, 0.05, 0.38), Vector3(s * 0.14, -0.04, 0), Color(1.0, 0.76, 0.22))
			for k in 4:
				luz(g, Vector3(0.05, 0.09, 0.02), Vector3(s * (0.16 + 0.12 * sin(k * 1.6)), 0.16 + k * 0.11, 0.18 * cos(k * 1.6)), Color(0.8, 0.5, 1.0) if k % 2 == 0 else Color(0.3, 1.0, 1.0), 45.0 * s)

static func caballero(k: Node, t: int) -> void:
	var g := _grupo(k._body, t, t == 0, k._arm)
	if g == null:
		return
	var madera := Color(0.62, 0.45, 0.26)
	if t == 0:   # muñeco de palo con cacerola
		for h in k._arm.get_children():
			h.visible = false
			g.get_meta("ocultos").append(h)
		G._c(g, Vector3(0.07, 1.05, 0.07), Vector3(0, 0.62, 0), madera)
		G._c(g, Vector3(0.30, 0.38, 0.14), Vector3(0, 1.38, 0), Color(0.72, 0.56, 0.34))
		G._c(g, Vector3(0.22, 0.22, 0.20), Vector3(0, 1.74, 0), Color(0.85, 0.72, 0.50))
		G._c(g, Vector3(0.28, 0.12, 0.26), Vector3(0, 1.90, 0), Color(0.55, 0.57, 0.62), 12.0)
		G._c(g, Vector3(0.30, 0.05, 0.05), Vector3(-0.28, 1.45, 0), madera, 30.0)
		G._c(k._arm, Vector3(0.05, 0.05, 0.90), Vector3(0, 0, 0.45), madera).name = "TierEspada"
	elif t == 2:   # rey: alas, corona y mandoble de luz
		var oro := Color(1.0, 0.80, 0.25)
		for s in [-1.0, 1.0]:
			for i in 6:
				luz(g, Vector3(0.75 - i * 0.07, 0.10, 0.03), Vector3(s * (0.70 - i * 0.04), 2.15 - i * 0.18, -0.30), Color.from_hsv(0.50 + i * 0.05, 0.6, 1.0), s * (42.0 - i * 13.0))
		for i in 5:
			luz(g, Vector3(0.05, 0.20 - absf(i - 2) * 0.03, 0.05), Vector3((i - 2) * 0.08, 2.48, 0), oro)
		luz(k._arm, Vector3(0.07, 0.15, 2.10), Vector3(0, 0, 1.75), Color(1.0, 0.95, 0.6)).name = "TierEspada"

# Aura a los pies del gatito en el nivel imponente
static func poder(cuerpo: Node3D, t: int) -> void:
	if t < 2 or cuerpo.has_node("Poder"):
		return
	var g := Node3D.new()
	g.name = "Poder"
	cuerpo.add_child(g)
	for i in 10:
		var a := i * TAU / 10.0
		luz(g, Vector3(0.05, 0.16 + (i % 3) * 0.08, 0.05), Vector3(cos(a) * 0.62, -0.45 + (i % 4) * 0.22, sin(a) * 0.62), Color(1.0, 0.8, 0.25) if i % 2 == 0 else Color(1.0, 0.35, 0.5))
