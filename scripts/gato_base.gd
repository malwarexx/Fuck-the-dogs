extends RefCounted
# Gatito "pelón": sin ningún accesorio hasta que tú se lo pongas en el creador.
const RUTA := "user://gatito_rpg.cfg"
const CLASES := ["cat", "catknight", "pelu", "negro", "mago"]
const N_CLASE := ["Guitarrista", "Stand", "Bolas de pelo", "Garras", "Mago"]
# raza: [nombre, pelaje, panza, manchas]
const RAZAS := [["Gris", Color(0.42, 0.40, 0.52), Color(0.72, 0.70, 0.80), Color(0.26, 0.24, 0.34)],
	["Calicó", Color(0.96, 0.92, 0.86), Color(1, 0.98, 0.95), Color(0.90, 0.50, 0.18)],
	["Negro", Color(0.13, 0.12, 0.17), Color(0.22, 0.20, 0.28), Color(0.08, 0.07, 0.10)],
	["Diamante", Color(0.40, 0.85, 0.90), Color(0.85, 1.0, 1.0), Color(0.20, 0.55, 0.75)],
	["Chocolate", Color(0.45, 0.27, 0.16), Color(0.80, 0.62, 0.45), Color(0.28, 0.15, 0.09)],
	["Crema", Color(0.95, 0.78, 0.52), Color(1.0, 0.92, 0.76), Color(0.80, 0.52, 0.26)]]
const OJOS := [["Amarillos", Color(1, 0.85, 0.2)], ["Verdes", Color(0.3, 1, 0.4)], ["Azules", Color(0.25, 0.65, 1)], ["Rojos", Color(1, 0.2, 0.2)], ["Rosas", Color(1, 0.35, 0.8)]]
const PELO := [["De su raza", Color.BLACK], ["Naranja", Color(0.95, 0.52, 0.15)], ["Blanco", Color(0.95, 0.95, 1.0)], ["Rosa", Color(1.0, 0.55, 0.75)], ["Azul", Color(0.25, 0.45, 0.95)], ["Violeta", Color(0.55, 0.30, 0.80)], ["Lima", Color(0.55, 0.90, 0.30)]]
const OREJAS := ["Puntiagudas", "Enormes", "Redondas", "Caídas"]
const CABEZA := ["Nada", "Sombrero", "Corona", "Lentes", "Moño", "Casco", "Flor"]
const ESPALDA := ["Nada", "Capa", "Mochila", "Alitas", "Carcaj", "Caparazón"]
const CINTURA := ["Nada", "Cinturón", "Bolsita", "Faja", "Falda", "Pergaminos"]

static var datos := {"raza": 0, "clase": "cat", "ojos": 0, "pelo": 0, "orejas": 0, "cabeza": 0, "espalda": 0, "cintura": 0}

static var guardar_borrador := false

static func cargar() -> bool:
	if guardar_borrador:
		return true
	var cfg := ConfigFile.new()
	if cfg.load(RUTA) != OK:
		return false
	for k in datos:
		datos[k] = cfg.get_value("gato", k, datos[k])
	return true

static func guardar() -> void:
	var cfg := ConfigFile.new()
	for k in datos:
		cfg.set_value("gato", k, datos[k])
	cfg.save(RUTA)

static var _mats := {}

static func _pivote(padre: Node3D, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	padre.add_child(n)
	return n

static func _c(padre: Node3D, tam: Vector3, pos: Vector3, color: Color, giro := 0.0) -> MeshInstance3D:
	var caja := BoxMesh.new()
	caja.size = tam
	if not _mats.has(color):
		var nuevo := StandardMaterial3D.new()
		nuevo.albedo_color = color
		_mats[color] = nuevo
	var m: StandardMaterial3D = _mats[color]
	var mi := MeshInstance3D.new()
	mi.mesh = caja
	mi.material_override = m
	mi.position = pos
	mi.rotation_degrees.z = giro
	padre.add_child(mi)
	return mi

static func construir(clase: String) -> Dictionary:
	cargar()
	var r: Array = RAZAS[datos["raza"]]
	var tinte: Color = PELO[datos["pelo"]][1]
	var pelo: Color = r[1] if datos["pelo"] == 0 else tinte
	var panza: Color = r[2] if datos["pelo"] == 0 else tinte.lightened(0.45)
	var mancha: Color = r[3] if datos["pelo"] == 0 else tinte.darkened(0.35)
	var root := Node3D.new()
	var body := _pivote(root, Vector3(0, 0.68, 0))
	_c(body, Vector3(0.40, 0.52, 0.30), Vector3(0, 0.20, 0), pelo)
	_c(body, Vector3(0.24, 0.36, 0.02), Vector3(0, 0.17, 0.155), panza)
	var head := _pivote(body, Vector3.ZERO)
	_c(head, Vector3(0.66, 0.50, 0.46), Vector3(0, 0.72, 0), pelo)
	_c(head, Vector3(0.24, 0.14, 0.05), Vector3(0, 0.60, 0.25), panza)
	_c(head, Vector3(0.06, 0.04, 0.02), Vector3(0, 0.65, 0.285), Color(0.95, 0.45, 0.55))
	_c(head, Vector3(0.22, 0.09, 0.02), Vector3(0.12, 0.92, 0.232), mancha)
	var ojos := _pivote(head, Vector3(0, 0.75, 0))
	ojos.name = "EyesN"
	for s in [-1.0, 1.0]:
		_c(ojos, Vector3(0.13, 0.12, 0.02), Vector3(s * 0.15, 0, 0.235), OJOS[datos["ojos"]][1])
		_c(ojos, Vector3(0.035, 0.09, 0.02), Vector3(s * 0.14, 0, 0.247), Color(0.04, 0.02, 0.06))
		var x: float = s * 0.22
		match int(datos["orejas"]):
			0:
				_c(head, Vector3(0.18, 0.14, 0.10), Vector3(x, 1.03, 0), pelo)
				_c(head, Vector3(0.09, 0.11, 0.09), Vector3(x + s * 0.02, 1.14, 0), pelo)
			1: _c(head, Vector3(0.22, 0.40, 0.09), Vector3(x + s * 0.06, 1.14, 0), pelo, -s * 18.0)
			2: _c(head, Vector3(0.22, 0.20, 0.10), Vector3(x, 1.03, 0), pelo, 45.0)
			3: _c(head, Vector3(0.13, 0.34, 0.14), Vector3(s * 0.39, 0.80, 0), mancha, s * 20.0)
	var rig := {"root": root, "body": body, "head": head, "eyes_n": ojos}
	for s in [-1.0, 1.0]:
		var lado: String = "l" if s < 0 else "r"
		var brazo := _pivote(body, Vector3(s * 0.26, 0.34, 0))
		_c(brazo, Vector3(0.13, 0.36, 0.15), Vector3(0, -0.17, 0), pelo)
		_c(brazo, Vector3(0.15, 0.11, 0.17), Vector3(0, -0.37, 0.01), panza)
		var pierna := _pivote(body, Vector3(s * 0.12, -0.05, 0))
		_c(pierna, Vector3(0.17, 0.52, 0.19), Vector3(0, -0.30, 0), pelo)
		_c(pierna, Vector3(0.19, 0.11, 0.26), Vector3(0, -0.57, 0.04), panza)
		rig["arm_" + lado] = brazo
		rig["leg_" + lado] = pierna
		if clase == "negro":   # las garras son su arma: salen con R
			for k in 3:
				_c(brazo, Vector3(0.022, 0.13, 0.03), Vector3((k - 1) * 0.045, -0.47, 0.08), Color(0.6, 1.0, 0.7)).name = "Claws%d" % k
	var cola := _pivote(body, Vector3(0, 0.02, -0.17))
	for k in 4:
		_c(cola, Vector3(0.09, 0.15, 0.09), Vector3(0, k * 0.11, -0.04 - k * 0.07), mancha if k == 3 else pelo)
	rig["tail"] = cola
	var capa := _pivote(body, Vector3(0, 0.44, -0.18))
	rig["cape"] = capa
	rig["cape_s2"] = _pivote(capa, Vector3(0, -0.22, -0.04))
	rig["cape_s3"] = _pivote(rig["cape_s2"], Vector3(0, -0.22, -0.04))
	_detalles(head, body, ojos, int(datos["raza"]) if datos["pelo"] == 0 else -1, pelo, panza, mancha)
	_accesorios(head, body, rig)
	_fijo(clase, head, body)
	if clase == "mago":
		var libro := _pivote(body, Vector3(-0.52, 0.30, 0.18))
		rig["book"] = libro
		for s in [-1.0, 1.0]:
			var tapa := _pivote(libro, Vector3.ZERO)
			rig["book_l" if s < 0 else "book_r"] = tapa
			_c(tapa, Vector3(0.18, 0.04, 0.26), Vector3(s * 0.09, 0, 0), Color(0.45, 0.2, 0.65))
			_c(tapa, Vector3(0.15, 0.02, 0.22), Vector3(s * 0.09, 0.03, 0), Color(0.95, 0.9, 0.75))
	_unir(root)
	if clase == "catknight":
		_aura(body)
	return rig

static func _detalles(head: Node3D, body: Node3D, ojos: Node3D, raza: int, pelo: Color, panza: Color, mancha: Color) -> void:
	var tinta := Color(0.08, 0.05, 0.08)
	for s in [-1.0, 1.0]:
		_c(ojos, Vector3(0.028, 0.028, 0.012), Vector3(s * 0.15 - 0.03, 0.03, 0.256), Color.WHITE)
		for k in 2:   # bigotes
			_c(head, Vector3(0.18, 0.012, 0.012), Vector3(s * 0.25, 0.62 - k * 0.045, 0.27), Color(0.95, 0.95, 1.0), s * (8.0 - k * 16.0))
		_c(head, Vector3(0.05, 0.015, 0.012), Vector3(s * 0.027, 0.578, 0.28), tinta, s * 20.0)   # boca
		_c(head, Vector3(0.08, 0.16, 0.30), Vector3(s * 0.345, 0.62, 0.02), panza)   # cachetes
		for k in 3:   # deditos
			_c(body, Vector3(0.012, 0.05, 0.012), Vector3(s * 0.12 + (k - 1) * 0.05, -0.62, 0.22), tinta)
	match raza:
		1:   # calicó: naranja, negro, canela y dorado
			var negro := Color(0.14, 0.11, 0.14)
			var canela := Color(0.66, 0.34, 0.14)
			var oro := Color(1.0, 0.72, 0.28)
			for p in [[head, Vector3(0.26, 0.22, 0.02), Vector3(-0.19, 0.86, 0.236), negro], [head, Vector3(0.22, 0.13, 0.02), Vector3(0.21, 0.87, 0.238), oro],
					[head, Vector3(0.30, 0.03, 0.34), Vector3(0.15, 0.975, -0.02), mancha], [head, Vector3(0.03, 0.26, 0.30), Vector3(-0.333, 0.80, -0.05), canela],
					[head, Vector3(0.34, 0.30, 0.02), Vector3(0.10, 0.76, -0.235), negro], [body, Vector3(0.02, 0.22, 0.20), Vector3(0.203, 0.30, 0), mancha],
					[body, Vector3(0.02, 0.18, 0.22), Vector3(-0.203, 0.08, -0.02), negro], [body, Vector3(0.24, 0.24, 0.02), Vector3(-0.06, 0.28, -0.155), canela],
					[body, Vector3(0.14, 0.14, 0.02), Vector3(0.11, 0.06, -0.157), oro], [body, Vector3(0.175, 0.16, 0.195), Vector3(-0.12, -0.20, 0), mancha]]:
				_c(p[0], p[1], p[2], p[3])
		2:   # negro: mechón blanco
			for k in 3:
				_c(body, Vector3(0.14 - k * 0.04, 0.05, 0.02), Vector3(0, 0.36 - k * 0.05, 0.17), Color.WHITE)
		3:   # diamante: destellos
			for p in [Vector3(-0.22, 0.90, 0.24), Vector3(0.27, 0.55, 0.24), Vector3(0.14, 0.30, 0.17), Vector3(-0.13, 0.06, 0.17)]:
				_c(head if p.y > 0.5 else body, Vector3(0.045, 0.045, 0.02), p, Color.WHITE, 45.0)
		_:   # rayas atigradas
			for k in 3:
				_c(head, Vector3(0.05, 0.13 - absf(k - 1) * 0.04, 0.02), Vector3((k - 1) * 0.09, 0.90, 0.237), mancha)
				for s in [-1.0, 1.0]:
					_c(body, Vector3(0.02, 0.045, 0.24), Vector3(s * 0.205, 0.34 - k * 0.12, -0.02), mancha)

static func _accesorios(head: Node3D, body: Node3D, rig: Dictionary) -> void:
	var rojo := Color(0.80, 0.14, 0.24)
	var oro := Color(1.0, 0.76, 0.22)
	var cuero := Color(0.40, 0.23, 0.12)
	var tinta := Color(0.08, 0.06, 0.10)
	var clase_maga: bool = datos["clase"] == "mago"
	match int(datos["cabeza"]):
		1:
			if not clase_maga:
				_c(head, Vector3(0.70, 0.05, 0.56), Vector3(0, 0.99, 0), cuero)
				_c(head, Vector3(0.36, 0.20, 0.32), Vector3(0, 1.11, 0), cuero)
				_c(head, Vector3(0.37, 0.05, 0.33), Vector3(0, 1.04, 0), oro)
		2:
			if not clase_maga:
				_c(head, Vector3(0.40, 0.08, 0.32), Vector3(0, 1.01, 0), oro)
				for x in [-0.16, 0.0, 0.16]:
					_c(head, Vector3(0.07, 0.13, 0.07), Vector3(x, 1.11, 0.12), oro)
		3:
			for s in [-1.0, 1.0]:
				_c(head, Vector3(0.19, 0.03, 0.02), Vector3(s * 0.15, 0.825, 0.27), tinta)
				_c(head, Vector3(0.19, 0.03, 0.02), Vector3(s * 0.15, 0.68, 0.27), tinta)
				_c(head, Vector3(0.03, 0.17, 0.02), Vector3(s * 0.245, 0.752, 0.27), tinta)
		4:
			for s in [-1.0, 1.0]:
				_c(head, Vector3(0.14, 0.12, 0.08), Vector3(0.15 + s * 0.09, 1.02, 0.18), rojo, s * 25.0)
			_c(head, Vector3(0.06, 0.07, 0.09), Vector3(0.15, 1.02, 0.18), oro)
		5:
			if not clase_maga:
				_c(head, Vector3(0.72, 0.18, 0.52), Vector3(0, 0.96, -0.01), Color(0.62, 0.66, 0.78))
				_c(head, Vector3(0.07, 0.14, 0.40), Vector3(0, 1.10, 0), rojo)
		6:
			for k in 4:
				_c(head, Vector3(0.09, 0.09, 0.04), Vector3(-0.22, 0.98, 0.21), Color(1.0, 0.55, 0.8), k * 22.5)
			_c(head, Vector3(0.05, 0.05, 0.05), Vector3(-0.22, 0.98, 0.235), oro)
	match int(datos["espalda"]):
		1:
			for n in [rig["cape"], rig["cape_s2"], rig["cape_s3"]]:
				_c(n, Vector3(0.46, 0.23, 0.04), Vector3(0, -0.11, 0), rojo)
				_c(n, Vector3(0.04, 0.23, 0.05), Vector3(0.22, -0.11, 0), oro)
		2:
			_c(body, Vector3(0.34, 0.36, 0.18), Vector3(0, 0.20, -0.25), cuero)
			_c(body, Vector3(0.36, 0.12, 0.20), Vector3(0, 0.36, -0.25), Color(0.55, 0.34, 0.18))
		3:
			for s in [-1.0, 1.0]:
				for k in 3:
					_c(body, Vector3(0.28 - k * 0.05, 0.09, 0.03), Vector3(s * (0.34 - k * 0.04), 0.38 - k * 0.09, -0.20), Color(0.92, 0.94, 1.0), s * (28.0 - k * 10.0))
		4:
			_c(body, Vector3(0.14, 0.46, 0.14), Vector3(0.06, 0.24, -0.23), cuero, -25.0)
			for k in 3:
				_c(body, Vector3(0.025, 0.16, 0.025), Vector3(0.14 + k * 0.05, 0.52, -0.23 - (k % 2) * 0.04), oro, -25.0)
		5:
			_c(body, Vector3(0.44, 0.46, 0.14), Vector3(0, 0.20, -0.22), Color(0.22, 0.55, 0.30))
			_c(body, Vector3(0.28, 0.30, 0.06), Vector3(0, 0.20, -0.31), Color(0.40, 0.75, 0.35))
	match int(datos["cintura"]):
		1:
			_c(body, Vector3(0.43, 0.08, 0.33), Vector3(0, 0.0, 0), cuero)
			_c(body, Vector3(0.11, 0.11, 0.03), Vector3(0, 0.0, 0.175), oro)
		2:
			_c(body, Vector3(0.42, 0.04, 0.32), Vector3(0, 0.02, 0), cuero)
			_c(body, Vector3(0.14, 0.17, 0.12), Vector3(0.23, -0.08, 0.06), Color(0.55, 0.34, 0.18))
		3:
			_c(body, Vector3(0.43, 0.13, 0.33), Vector3(0, 0.02, 0), rojo)
			_c(body, Vector3(0.09, 0.28, 0.03), Vector3(-0.13, -0.14, 0.18), rojo, -8.0)
		4:
			for k in 3:
				_c(body, Vector3(0.44 + k * 0.04, 0.07, 0.34 + k * 0.04), Vector3(0, 0.02 - k * 0.065, 0), Color(0.55, 0.22, 0.70) if k != 1 else oro)
		5:
			_c(body, Vector3(0.42, 0.04, 0.32), Vector3(0, 0.02, 0), cuero)
			for x in [-0.14, 0.0, 0.14]:
				_c(body, Vector3(0.07, 0.17, 0.07), Vector3(x, -0.08, 0.19), Color(0.95, 0.88, 0.65))

# Accesorio fijo: se reconoce la clase de un vistazo
static func _fijo(clase: String, head: Node3D, body: Node3D) -> void:
	var oro := Color(1.0, 0.76, 0.22)
	match clase:
		"mago":
			var tela := Color(0.34, 0.18, 0.62)
			_c(head, Vector3(0.80, 0.05, 0.64), Vector3(0, 0.99, 0), tela)
			for k in 4:
				_c(head, Vector3(0.40 - k * 0.09, 0.12, 0.36 - k * 0.08), Vector3(k * k * 0.022, 1.07 + k * 0.11, 0), tela, -k * 9.0)
			_c(head, Vector3(0.41, 0.05, 0.37), Vector3(0, 1.04, 0), oro)
			_c(head, Vector3(0.08, 0.08, 0.02), Vector3(0, 1.13, 0.18), oro, 45.0)
		"cat":   # audífonos de guitarrista
			_c(head, Vector3(0.72, 0.05, 0.08), Vector3(0, 0.995, -0.08), Color(0.12, 0.10, 0.14))
			for s in [-1.0, 1.0]:
				_c(head, Vector3(0.10, 0.22, 0.20), Vector3(s * 0.38, 0.76, -0.08), Color(0.85, 0.12, 0.22))
		"catknight":   # broche (su aura se pone en _aura)
			_c(body, Vector3(0.09, 0.09, 0.03), Vector3(0.10, 0.38, 0.17), oro, 45.0)
		"pelu":   # collar con cascabel
			_c(body, Vector3(0.44, 0.06, 0.34), Vector3(0, 0.45, 0), Color(0.90, 0.15, 0.30))
			_c(body, Vector3(0.10, 0.10, 0.08), Vector3(0, 0.40, 0.19), oro)
		"negro":   # pañuelo ninja
			_c(head, Vector3(0.68, 0.17, 0.08), Vector3(0, 0.56, 0.25), Color(0.55, 0.08, 0.14))
			_c(body, Vector3(0.44, 0.08, 0.34), Vector3(0, 0.45, 0), Color(0.55, 0.08, 0.14))

# Junta las cajas de cada articulación en una sola malla con color por vértice (menos dibujos)
static var _mat_unido: StandardMaterial3D = null

static func _unir(nodo: Node3D) -> void:
	var piezas: Array = []
	for hijo in nodo.get_children():
		if hijo is MeshInstance3D:
			if not str(hijo.name).begins_with("Claws"):
				piezas.append(hijo)
		elif hijo is Node3D:
			_unir(hijo)
	if piezas.is_empty():
		return
	if _mat_unido == null:
		_mat_unido = StandardMaterial3D.new()
		_mat_unido.vertex_color_use_as_albedo = true
		_mat_unido.vertex_color_is_srgb = true
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for mi in piezas:
		var datos_malla: Array = mi.mesh.surface_get_arrays(0)
		var color: Color = mi.material_override.albedo_color
		var t: Transform3D = mi.transform
		for i in datos_malla[Mesh.ARRAY_INDEX]:
			st.set_color(color)
			st.set_normal((t.basis * datos_malla[Mesh.ARRAY_NORMAL][i]).normalized())
			st.add_vertex(t * datos_malla[Mesh.ARRAY_VERTEX][i])
		nodo.remove_child(mi)
		mi.free()
	var unida := MeshInstance3D.new()
	unida.mesh = st.commit()
	unida.material_override = _mat_unido
	nodo.add_child(unida)

# Aura de la clase Stand: dos envolturas de luz (va después de unir las piezas)
static func _aura(body: Node3D) -> void:
	for a in [[0.52, Color(0.55, 0.25, 1.0, 0.20)], [0.66, Color(0.15, 0.90, 1.0, 0.10)]]:
		var cil := CylinderMesh.new()
		cil.bottom_radius = a[0]
		cil.top_radius = a[0] * 0.45
		cil.height = 1.9
		cil.radial_segments = 10
		cil.rings = 1
		cil.cap_top = false
		cil.cap_bottom = false
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = a[1]
		var mi := MeshInstance3D.new()
		mi.mesh = cil
		mi.material_override = m
		mi.position.y = 0.32
		body.add_child(mi)
