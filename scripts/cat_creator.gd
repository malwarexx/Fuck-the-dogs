extends RefCounted
class_name CatCreator
# ==============================================================================
# CREADOR DE PERSONAJE "Fuck de dogs" (Godot 4.8)
# - Raza visual (6 rigs existentes) independiente de la CLASE (kit de combate).
# - Personalización: color de ojos, color de pelo, tipo de orejas y ropa.
# - Cada clase tiene nombre propio y empieza "chafa"; sube de nivel con Progression.
# - Persistencia en user://cat_creator.cfg
# ==============================================================================

const CONFIG_PATH := "user://cat_creator.cfg"
const SAVE_SECTION := "personaje"

# Clases jugables (kit de combate). El id coincide con character_id / Progression.
const CLASS_ORDER: Array[String] = ["cat", "catknight", "pelu", "negro", "mago"]
const CLASES := {
	"cat": {
		"name": "LA ESTRADA", "short": "ESTRADA", "role": "Guitarra y cañón",
		"desc": "Clase de guitarra profana y cañón. Cuatro armas, reliquias y rayo láser.",
		"tiers": ["Chafa", "Afinada", "Templada", "Fina", "Legendaria"],
		"accent": Color(0.98, 0.32, 0.36),
	},
	"catknight": {
		"name": "EL ESTANDARTE", "short": "ESTANDARTE", "role": "Stand de esgrima",
		"desc": "Clase de stand: un maestro de esgrima que pelea detrás de su gato.",
		"tiers": ["Chafa", "Aprendiz", "Maestra", "Fina", "Legendaria"],
		"accent": Color(0.45, 0.70, 1.0),
	},
	"pelu": {
		"name": "MADEJA", "short": "MADEJA", "role": "Bolas de pelo",
		"desc": "Clase de bolas de pelo lentas; cada tercer disparo es un mordisco.",
		"tiers": ["Chafa", "Peluda", "Esponjosa", "Fina", "Legendaria"],
		"accent": Color(1.0, 0.54, 0.76),
	},
	"negro": {
		"name": "FILO NEGRO", "short": "FILO NEGRO", "role": "Garras y sombras",
		"desc": "Clase de zarpazos cuerpo a cuerpo con media luna y HAKAI.",
		"tiers": ["Chafa", "Afilada", "Cortante", "Fina", "Legendaria"],
		"accent": Color(0.36, 0.94, 0.62),
	},
	"mago": {
		"name": "GRIMORIO", "short": "GRIMORIO", "role": "Magia rúnica",
		"desc": "Clase de grimorio: dibuja runas y combina hasta dos para lanzar magia.",
		"tiers": ["Chafa", "Garabateada", "Trazada", "Fina", "Legendaria"],
		"accent": Color(0.72, 0.48, 1.0),
	},
}
# diamond queda como kit heredado (no se ofrece entre las 5 clases principales).
const LEGACY_CLASSES := ["diamond"]

# Nivel mínimo para cada rango de mejora de clase.
const TIER_LEVELS: Array[int] = [1, 3, 5, 8, 12]
const POWER_PER_LEVEL: float = 0.12

# Razas visuales (los 6 rigs existentes).
const RACE_ORDER: Array[String] = ["cat", "pelu", "negro", "diamond", "mago", "catknight"]
const RAZAS := {
	"cat": {"name": "Gato Común", "short": "COMÚN", "desc": "Gato gótico de pelaje índigo, orejas altas y capa."},
	"pelu": {"name": "Gata Calicó", "short": "CALICÓ", "desc": "Gata esponjosa de tres colores con lazos rosas."},
	"negro": {"name": "Gato Negro", "short": "NEGRO", "desc": "Gato carbón con bufanda verde y garras blancas."},
	"diamond": {"name": "Gato Acorazado", "short": "ACORAZADO", "desc": "Gato con armadura de diamante pixelada."},
	"mago": {"name": "Gato Chocolate", "short": "CHOCOLATE", "desc": "Michi chocolate de orejas enormes y sombrero."},
	"catknight": {"name": "Gatito Crema", "short": "CREMA", "desc": "Gatito crema de gorrita blanca y capa roja."},
}

# Color de ojos (id -> nombre + color).
const EYE_ORDER: Array[String] = ["original", "cyan", "ambar", "verde", "rojo", "violeta", "dorado", "azul", "rosa", "blanco", "negro"]
const EYE_COLORS := {
	"original": {"name": "Original", "color": Color.WHITE},
	"cyan": {"name": "Cian", "color": Color(0.25, 0.98, 1.0)},
	"ambar": {"name": "Ámbar", "color": Color(1.0, 0.70, 0.16)},
	"verde": {"name": "Verde", "color": Color(0.20, 1.0, 0.34)},
	"rojo": {"name": "Rojo", "color": Color(1.0, 0.16, 0.20)},
	"violeta": {"name": "Violeta", "color": Color(0.72, 0.38, 1.0)},
	"dorado": {"name": "Dorado", "color": Color(1.0, 0.86, 0.28)},
	"azul": {"name": "Azul", "color": Color(0.28, 0.52, 1.0)},
	"rosa": {"name": "Rosa", "color": Color(1.0, 0.42, 0.74)},
	"blanco": {"name": "Blanco", "color": Color(0.96, 0.96, 0.92)},
	"negro": {"name": "Negro", "color": Color(0.04, 0.04, 0.06)},
}

# Color de pelo (id -> nombre + color). "original" deja el color de la raza.
const FUR_ORDER: Array[String] = ["original", "carbon", "blanco", "gris", "naranja", "chocolate", "crema", "rosa", "violeta", "dorado", "azul", "rojo"]
const FUR_COLORS := {
	"original": {"name": "Original", "color": Color.WHITE},
	"carbon": {"name": "Carbón", "color": Color(0.09, 0.08, 0.12)},
	"blanco": {"name": "Blanco", "color": Color(0.90, 0.88, 0.84)},
	"gris": {"name": "Gris", "color": Color(0.42, 0.42, 0.48)},
	"naranja": {"name": "Naranja", "color": Color(0.88, 0.40, 0.10)},
	"chocolate": {"name": "Chocolate", "color": Color(0.40, 0.24, 0.13)},
	"crema": {"name": "Crema", "color": Color(0.84, 0.72, 0.56)},
	"rosa": {"name": "Rosa", "color": Color(0.90, 0.46, 0.64)},
	"violeta": {"name": "Violeta", "color": Color(0.52, 0.28, 0.76)},
	"dorado": {"name": "Dorado", "color": Color(0.92, 0.74, 0.24)},
	"azul": {"name": "Azul", "color": Color(0.22, 0.42, 0.82)},
	"rojo": {"name": "Rojo", "color": Color(0.72, 0.14, 0.16)},
}

# Tipos de orejas.
const EAR_ORDER: Array[String] = ["normales", "puntiagudas", "caidas", "enormes", "ninguna"]
const EAR_TYPES := {
	"normales": {"name": "Normales"},
	"puntiagudas": {"name": "Puntiagudas"},
	"caidas": {"name": "Caídas"},
	"enormes": {"name": "Enormes"},
	"ninguna": {"name": "Sin orejas"},
}

# Ropas.
const OUTFIT_ORDER: Array[String] = ["auto", "ninguna", "bufanda", "capa", "armadura", "tunica", "sombrero"]
const OUTFITS := {
	"auto": {"name": "La de la raza"},
	"ninguna": {"name": "Ninguna"},
	"bufanda": {"name": "Bufanda"},
	"capa": {"name": "Capa"},
	"armadura": {"name": "Armadura"},
	"tunica": {"name": "Túnica"},
	"sombrero": {"name": "Sombrero"},
}

# Nodos de ropa por defecto que se ocultan al elegir otra ropa.
const DEFAULT_OUTFIT_NODES := {
	"cat": ["Scarf", "Pauldron", "Bracer", "BracerTrim", "Cape1", "Cape2", "CapeHem"],
	"pelu": ["Collar", "EarBow", "EarBowTails", "BackBow", "BackBowTails"],
	"negro": ["ScarfCollar", "Scarf1", "ScarfUnder1", "Scarf2", "ScarfUnder2", "ScarfTailA", "ScarfTailB"],
	"diamond": ["Armor", "ArmorDark", "Belt", "Glint", "Helmet", "PauldronR"],
	"mago": ["hat", "halo"],
	"catknight": [],
}

# Nodos/materiales de pelaje que se tiñen por raza (búsqueda por nombre de nodo).
const FUR_NODE_NAMES := {
	"cat": ["Fur", "Tail", "Arm", "Leg", "Forearm"],
	"pelu": ["Torso", "CalicoHead", "Arm", "Leg", "Tail"],
	"negro": ["Torso", "Fur", "Arm", "Leg", "Tail"],
	"diamond": ["FurTorso", "FurHead", "Arm", "Hand", "Tail"],
	"mago": [],
	"catknight": [],
}

static var _cfg_cache: Dictionary = {}
static var _cfg_loaded: bool = false

static func _defaults() -> Dictionary:
	return {
		"race": "cat",
		"class": "cat",
		"eyes": "original",
		"fur": "original",
		"ears": "normales",
		"outfit": "auto",
	}

static func _sanitize(cfg: Dictionary) -> Dictionary:
	var d := _defaults()
	if cfg.has("race") and RAZAS.has(str(cfg["race"])):
		d["race"] = str(cfg["race"])
	if cfg.has("class") and CLASES.has(str(cfg["class"])):
		d["class"] = str(cfg["class"])
	if cfg.has("eyes") and EYE_COLORS.has(str(cfg["eyes"])):
		d["eyes"] = str(cfg["eyes"])
	if cfg.has("fur") and FUR_COLORS.has(str(cfg["fur"])):
		d["fur"] = str(cfg["fur"])
	if cfg.has("ears") and EAR_TYPES.has(str(cfg["ears"])):
		d["ears"] = str(cfg["ears"])
	if cfg.has("outfit") and OUTFITS.has(str(cfg["outfit"])):
		d["outfit"] = str(cfg["outfit"])
	return d

static func _ensure_loaded() -> void:
	if _cfg_loaded:
		return
	_cfg_loaded = true
	_cfg_cache = _defaults()
	var cf := ConfigFile.new()
	if cf.load(CONFIG_PATH) != OK:
		return
	var loaded := {}
	for k in ["race", "class", "eyes", "fur", "ears", "outfit"]:
		loaded[k] = str(cf.get_value(SAVE_SECTION, k, _cfg_cache[k]))
	_cfg_cache = _sanitize(loaded)
	if not cls_ok(_cfg_cache["class"]):
		_cfg_cache["class"] = "cat"

static func cls_ok(cid: String) -> bool:
	return CLASES.has(cid) or cid in LEGACY_CLASSES

static func get_cfg() -> Dictionary:
	_ensure_loaded()
	return _cfg_cache.duplicate()

static func get_appearance() -> Dictionary:
	_ensure_loaded()
	return {
		"eyes": _cfg_cache["eyes"], "fur": _cfg_cache["fur"],
		"ears": _cfg_cache["ears"], "outfit": _cfg_cache["outfit"],
	}

static func get_race() -> String:
	_ensure_loaded()
	return str(_cfg_cache["race"])

static func get_class_id() -> String:
	_ensure_loaded()
	return str(_cfg_cache["class"])

static func set_value(key: String, value: String) -> void:
	_ensure_loaded()
	var trial := _cfg_cache.duplicate()
	trial[key] = value
	_cfg_cache = _sanitize(trial)
	_save()

static func set_race(race_id: String) -> void:
	set_value("race", race_id)

static func set_class_id(class_id: String) -> void:
	set_value("class", class_id)

static func set_choice(key: String, value: String) -> void:
	set_value(key, value)

static func cycle(key: String, step: int) -> String:
	_ensure_loaded()
	var order: Array = []
	match key:
		"race": order = RACE_ORDER
		"class": order = CLASS_ORDER
		"eyes": order = EYE_ORDER
		"fur": order = FUR_ORDER
		"ears": order = EAR_ORDER
		"outfit": order = OUTFIT_ORDER
	if order.is_empty():
		return ""
	var cur := str(_cfg_cache.get(key, order[0]))
	var idx: int = order.find(cur)
	if idx < 0:
		idx = 0
	var nxt := str(order[posmod(idx + step, order.size())])
	_cfg_cache[key] = nxt
	_save()
	return nxt

static func _save() -> void:
	var cf := ConfigFile.new()
	for k in _cfg_cache.keys():
		cf.set_value(SAVE_SECTION, k, _cfg_cache[k])
	cf.save(CONFIG_PATH)

# --- Rangos / poder de clase ---

static func tier_index(level: int) -> int:
	var idx := 0
	for i in TIER_LEVELS.size():
		if level >= TIER_LEVELS[i]:
			idx = i
	return idx

static func tier_name(class_id: String, level: int) -> String:
	var info: Dictionary = CLASES.get(class_id, {})
	var tiers: Array = info.get("tiers", ["Chafa", "Afinada", "Templada", "Fina", "Legendaria"])
	return str(tiers[clampi(tier_index(level), 0, tiers.size() - 1)])

static func tier_label(class_id: String) -> String:
	return tier_name(class_id, Progression.level_of(class_id))

static func class_name_of(class_id: String) -> String:
	if CLASES.has(class_id):
		return str(CLASES[class_id]["name"])
	return class_id.to_upper()

static func class_power_mult(level: int) -> float:
	return minf(4.0, 1.0 + POWER_PER_LEVEL * float(maxi(0, level - 1)))

# ==============================================================================
# APLICACIÓN VISUAL AL RIG
# ==============================================================================

static func _find_nodes(root: Node, nm: String) -> Array:
	var out: Array = []
	if root == null:
		return out
	if root.name == nm:
		out.append(root)
	for c in root.get_children():
		out.append_array(_find_nodes(c, nm))
	return out

static func _recolor_shared(root: Node3D, old_mat: Material, new_mat: Material) -> void:
	if old_mat == null or new_mat == null:
		return
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var mesh := mi as MeshInstance3D
		if mesh != null and mesh.material_override == old_mat:
			mesh.material_override = new_mat

static func _copy_mat(m: Material) -> Material:
	if m == null:
		return null
	var d = m.duplicate()
	return d as Material

static func _tint_fur(root: Node3D, race_id: String, color: Color) -> void:
	var mats_seen: Array = []
	for nm in FUR_NODE_NAMES.get(race_id, []):
		for n in _find_nodes(root, nm):
			var mi := n as MeshInstance3D
			if mi == null or mi.material_override == null:
				continue
			var old := mi.material_override
			if old in mats_seen:
				continue
			mats_seen.append(old)
			var d := _copy_mat(old)
			if d is BaseMaterial3D:
				(d as BaseMaterial3D).albedo_color = color
			_recolor_shared(root, old, d)

static func _tint_eyes(root: Node3D, race_id: String, color: Color, rig: Dictionary) -> void:
	var eye_nodes: Array = []
	for nm in ["Eyes", "Ojo1", "Ojo2"]:
		eye_nodes.append_array(_find_nodes(root, nm))
	if race_id == "mago":
		# En el mago el material negro es compartido con otras piezas:
		# sólo cambiamos el material de los nodos de ojos, no el compartido.
		var mago_seen: Dictionary = {}
		for n in eye_nodes:
			var mi2 := n as MeshInstance3D
			if mi2 != null and mi2.material_override != null:
				var old2: Material = mi2.material_override
				if not mago_seen.has(old2):
					var d2 := _copy_mat(old2)
					if d2 is BaseMaterial3D:
						(d2 as BaseMaterial3D).albedo_color = color
					mago_seen[old2] = d2
				mi2.material_override = mago_seen[old2]
		return
	if race_id == "catknight":
		# El rig de Catknight hornea los ojos con vertex colors: ponemos un overlay.
		var eyes_n = rig.get("eyes_n")
		if eyes_n is Node3D:
			for child in (eyes_n as Node3D).get_children():
				if child.has_meta("cc_eye_overlay"):
					child.queue_free()
			for side in [-1.0, 1.0]:
				var ov := MeshInstance3D.new()
				ov.name = "CatCreatorEye"
				var bm := BoxMesh.new()
				bm.size = Vector3(0.115, 0.125, 0.012)
				ov.mesh = bm
				ov.material_override = PS2Materials.make_unshaded(color)
				ov.position = Vector3(side * 0.155, 0.0, 0.282)
				ov.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				ov.set_meta("cc_eye_overlay", true)
				(eyes_n as Node3D).add_child(ov)
		return
	var seen: Array = []
	for n in eye_nodes:
		var mi := n as MeshInstance3D
		if mi == null or mi.material_override == null:
			continue
		var old := mi.material_override
		if old in seen:
			continue
		seen.append(old)
		var d := _copy_mat(old)
		if d is BaseMaterial3D:
			(d as BaseMaterial3D).albedo_color = color
			(d as BaseMaterial3D).emission_enabled = false
		_recolor_shared(root, old, d)

static func _apply_ears(rig: Dictionary, ear_type: String) -> void:
	var ears: Array = []
	if rig.get("ear_l") != null:
		ears.append(rig["ear_l"])
	if rig.get("ear_r") != null:
		ears.append(rig["ear_r"])
	if ears.size() < 2 and rig.has("ears") and rig["ears"] is Array:
		ears = rig["ears"]
	if ears.size() < 2:
		return
	var sc := Vector3.ONE
	var rot_z := 0.0
	match ear_type:
		"puntiagudas":
			sc = Vector3(0.74, 1.42, 1.0)
		"caidas":
			sc = Vector3(0.95, 0.72, 1.05)
			rot_z = 0.82
		"enormes":
			sc = Vector3(1.55, 1.55, 1.55)
		"ninguna":
			sc = Vector3(0.001, 0.001, 0.001)
	for i in ears.size():
		var e = ears[i]
		if not (e is Node3D):
			continue
		var en := e as Node3D
		en.scale = sc
		if ear_type == "caidas":
			var side := 1.0 if i == 0 else -1.0
			en.rotation.z = side * rot_z
		elif ear_type != "original":
			en.rotation.z = 0.0

static func _hide_default_outfit(root: Node3D, race_id: String) -> void:
	for nm in DEFAULT_OUTFIT_NODES.get(race_id, []):
		for n in _find_nodes(root, nm):
			if n is Node3D:
				(n as Node3D).visible = false
	# En mago la capa está en pivotes cape* (vacíos por defecto): no se oculta.

static func _mk_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, nm: String = "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = PS2Materials.make_unshaded(color)
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if nm != "":
		mi.name = nm
	parent.add_child(mi)
	return mi

static func _add_generic_outfit(rig: Dictionary, outfit: String) -> void:
	if outfit == "" or outfit == "auto" or outfit == "ninguna":
		return
	var body = rig.get("body")
	if not (body is Node3D):
		return
	var root = rig.get("root")
	if root is Node3D:
		for old in _find_nodes(root, "CC_Outfit"):
			old.queue_free()
	var holder := Node3D.new()
	holder.name = "CC_Outfit"
	(body as Node3D).add_child(holder)
	match outfit:
		"bufanda":
			_mk_box(holder, Vector3(0.44, 0.11, 0.31), Vector3(0, 0.45, 0.0), Color(0.62, 0.10, 0.16))
			_mk_box(holder, Vector3(0.12, 0.34, 0.06), Vector3(0.16, 0.26, 0.16), Color(0.50, 0.07, 0.12), "BufandaTira")
		"armadura":
			_mk_box(holder, Vector3(0.44, 0.48, 0.28), Vector3(0, 0.20, 0.0), Color(0.30, 0.55, 0.62))
			_mk_box(holder, Vector3(0.20, 0.18, 0.26), Vector3(-0.31, 0.46, 0.0), Color(0.22, 0.44, 0.52))
			_mk_box(holder, Vector3(0.20, 0.18, 0.26), Vector3(0.31, 0.46, 0.0), Color(0.22, 0.44, 0.52))
			_mk_box(holder, Vector3(0.12, 0.10, 0.04), Vector3(0, 0.30, 0.145), Color(0.85, 0.72, 0.30))
		"tunica":
			_mk_box(holder, Vector3(0.42, 0.66, 0.30), Vector3(0, 0.10, -0.01), Color(0.26, 0.16, 0.46))
			_mk_box(holder, Vector3(0.44, 0.06, 0.32), Vector3(0, 0.02, -0.01), Color(0.90, 0.72, 0.26))
			_mk_box(holder, Vector3(0.10, 0.36, 0.03), Vector3(0, 0.28, 0.15), Color(0.90, 0.72, 0.26))
		"capa":
			var cape = rig.get("cape")
			if cape is Node3D:
				_mk_box(cape as Node3D, Vector3(0.44, 0.38, 0.06), Vector3(0, -0.17, -0.03), Color(0.50, 0.07, 0.12))
				var c2 = rig.get("cape_s2")
				if c2 is Node3D:
					_mk_box(c2 as Node3D, Vector3(0.42, 0.28, 0.05), Vector3(0, -0.05, -0.02), Color(0.42, 0.05, 0.10))
			else:
				_mk_box(holder, Vector3(0.44, 0.46, 0.06), Vector3(0, 0.20, -0.17), Color(0.50, 0.07, 0.12))
		"sombrero":
			var hd = rig.get("head")
			if hd is Node3D and hd != body:
				var hatp := Node3D.new()
				hatp.name = "CC_Hat"
				(hd as Node3D).add_child(hatp)
				_mk_box(hatp, Vector3(0.52, 0.05, 0.52), Vector3(0, 0.27, 0), Color(0.16, 0.11, 0.28))
				_mk_box(hatp, Vector3(0.34, 0.30, 0.34), Vector3(0, 0.43, 0), Color(0.20, 0.14, 0.34))
				_mk_box(hatp, Vector3(0.36, 0.06, 0.36), Vector3(0, 0.31, 0), Color(0.90, 0.72, 0.26))
			else:
				_mk_box(holder, Vector3(0.54, 0.05, 0.54), Vector3(0, 0.99, 0), Color(0.16, 0.11, 0.28))
				_mk_box(holder, Vector3(0.34, 0.30, 0.34), Vector3(0, 1.15, 0), Color(0.20, 0.14, 0.34))
				_mk_box(holder, Vector3(0.36, 0.06, 0.36), Vector3(0, 1.03, 0), Color(0.90, 0.72, 0.26))

static func apply_to_rig(rig: Dictionary, race_id: String, appearance: Dictionary = {}) -> void:
	if rig.is_empty() or not rig.has("root"):
		return
	var root = rig["root"]
	if not (root is Node3D):
		return
	var rn := root as Node3D
	if appearance.is_empty():
		appearance = get_appearance()
	# 1) Color de pelo
	var fur_id := str(appearance.get("fur", "original"))
	if fur_id != "original" and FUR_COLORS.has(fur_id):
		var fc: Color = FUR_COLORS[fur_id]["color"]
		_tint_fur(rn, race_id, fc)
		# Magos/Catknight usan materiales propios: teñir por metadatos.
		if rig.has("fur_mat"):
			var old = rig["fur_mat"]
			var d := _copy_mat(old)
			if d is BaseMaterial3D:
				(d as BaseMaterial3D).albedo_color = fc
			_recolor_shared(rn, old, d)
			rig["fur_mat"] = d
	# 2) Color de ojos
	var eye_id := str(appearance.get("eyes", "original"))
	if eye_id != "original" and EYE_COLORS.has(eye_id):
		var ec: Color = EYE_COLORS[eye_id]["color"]
		_tint_eyes(rn, race_id, ec, rig)
		if rig.has("eye_mats"):
			for old in rig["eye_mats"]:
				var d := _copy_mat(old)
				if d is BaseMaterial3D:
					(d as BaseMaterial3D).albedo_color = ec
				_recolor_shared(rn, old, d)
	# 3) Orejas
	_apply_ears(rig, str(appearance.get("ears", "normales")))
	# 4) Ropa
	var outfit := str(appearance.get("outfit", "auto"))
	if outfit != "auto":
		_hide_default_outfit(rn, race_id)
	_add_generic_outfit(rig, outfit)

# ==============================================================================
# NODOS DE CLASE QUE PUEDEN FALTAR EN OTRAS RAZAS
# ==============================================================================

static func ensure_class_nodes(rig: Dictionary, class_id: String) -> void:
	if rig.is_empty() or not rig.has("root"):
		return
	var root: Node3D = rig["root"]
	var body = rig.get("body")
	# Orejas como array para animaciones de Catknight.
	if not rig.has("ears") or not (rig["ears"] is Array) or rig["ears"].size() < 2:
		var el = rig.get("ear_l")
		var er = rig.get("ear_r")
		rig["ears"] = [el if el != null else Node3D.new(), er if er != null else Node3D.new()]
	if class_id == "catknight":
		if not rig.has("neck"):
			rig["neck"] = body
		if not rig.has("eyes_n"):
			rig["eyes_n"] = rig.get("eyes", body)
	elif class_id == "mago":
		if not rig.has("book") and body is Node3D:
			var book := Node3D.new()
			book.name = "BookPivot"
			book.position = Vector3(-0.52, 0.46, 0.16)
			book.rotation_degrees = Vector3(-35, 0, 0)
			(body as Node3D).add_child(book)
			var bl := Node3D.new(); bl.name = "BookL"; book.add_child(bl)
			var br := Node3D.new(); br.name = "BookR"; book.add_child(br)
			_mk_box(bl, Vector3(0.19, 0.05, 0.27), Vector3(-0.10, 0, 0), Color(0.28, 0.14, 0.55))
			_mk_box(bl, Vector3(0.16, 0.02, 0.23), Vector3(-0.10, 0.035, 0), Color(0.92, 0.90, 0.86))
			_mk_box(br, Vector3(0.19, 0.05, 0.27), Vector3(0.10, 0, 0), Color(0.28, 0.14, 0.55))
			_mk_box(br, Vector3(0.16, 0.02, 0.23), Vector3(0.10, 0.035, 0), Color(0.92, 0.90, 0.86))
			rig["book"] = book
			rig["book_l"] = bl
			rig["book_r"] = br
		if not rig.has("hat"):
			rig["hat"] = null
		if not rig.has("halo"):
			rig["halo"] = null
	elif class_id == "negro":
		# En razas sin garras, añadir unas garras simples a cada pata.
		for arm_k in ["arm_l", "arm_r"]:
			var arm = rig.get(arm_k)
			if not (arm is Node3D):
				continue
			var has_claws := false
			for ch in (arm as Node3D).get_children():
				if ch.name == "Claws":
					has_claws = true
			if has_claws:
				continue
			for k in 3:
				var c := MeshInstance3D.new()
				c.name = "CC_Claw"
				var bm := BoxMesh.new()
				bm.size = Vector3(0.025, 0.04, 0.11)
				c.mesh = bm
				c.material_override = PS2Materials.make_unshaded(Color(0.90, 0.92, 0.84))
				c.position = Vector3((k - 1) * 0.05, -0.50, 0.14)
				c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				(arm as Node3D).add_child(c)
	if class_id != "mago" and rig.has("book") and rig["book"] is Node3D:
		(rig["book"] as Node3D).visible = false
