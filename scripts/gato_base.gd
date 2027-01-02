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
const ROPA := ["Nada", "Bufanda", "Sombrero", "Capa", "Armadura"]

static var datos := {"raza": 0, "clase": "cat", "ojos": 0, "pelo": 0, "orejas": 0, "ropa": 0}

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

static func _pivote(padre: Node3D, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	padre.add_child(n)
	return n

static func _c(padre: Node3D, tam: Vector3, pos: Vector3, color: Color, giro := 0.0) -> MeshInstance3D:
	var caja := BoxMesh.new()
	caja.size = tam
	var m := StandardMaterial3D.new()
	m.albedo_color = color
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
	var tela := Color(0.75, 0.12, 0.25)
	match int(datos["ropa"]):
		1: _c(body, Vector3(0.46, 0.10, 0.36), Vector3(0, 0.45, 0), tela)
		2:
			_c(head, Vector3(0.70, 0.05, 0.56), Vector3(0, 0.99, 0), Color(0.25, 0.12, 0.40))
			_c(head, Vector3(0.34, 0.24, 0.30), Vector3(0, 1.13, 0), Color(0.35, 0.18, 0.55))
		3:
			for n in [capa, rig["cape_s2"], rig["cape_s3"]]:
				_c(n, Vector3(0.46, 0.23, 0.04), Vector3(0, -0.11, 0), tela)
		4:
			_c(body, Vector3(0.44, 0.34, 0.34), Vector3(0, 0.26, 0), Color(0.62, 0.66, 0.78))
			_c(body, Vector3(0.43, 0.08, 0.33), Vector3(0, 0.02, 0), Color(0.9, 0.7, 0.2))
	if clase == "mago":
		var libro := _pivote(body, Vector3(-0.52, 0.30, 0.18))
		rig["book"] = libro
		for s in [-1.0, 1.0]:
			var tapa := _pivote(libro, Vector3.ZERO)
			rig["book_l" if s < 0 else "book_r"] = tapa
			_c(tapa, Vector3(0.18, 0.04, 0.26), Vector3(s * 0.09, 0, 0), Color(0.45, 0.2, 0.65))
			_c(tapa, Vector3(0.15, 0.02, 0.22), Vector3(s * 0.09, 0.03, 0), Color(0.95, 0.9, 0.75))
	return rig
