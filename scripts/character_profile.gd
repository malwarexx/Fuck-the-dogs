extends RefCounted
class_name CharacterProfile

const SAVE_PATH := "user://personaje.cfg"
const CLASS_ORDER: Array[String] = ["guitar", "cannon", "furball", "claws", "magic", "stand", "sword"]
const CLASS_INFO := {
	"guitar": {"name": "Guitarra", "combat_id": "cat", "weapon": "guitar", "color": Color(0.95, 0.28, 0.30)},
	"cannon": {"name": "Cañón", "combat_id": "cat", "weapon": "crossbow", "color": Color(0.95, 0.64, 0.22)},
	"furball": {"name": "Bolas de pelo", "combat_id": "pelu", "weapon": "", "color": Color(1.0, 0.52, 0.75)},
	"claws": {"name": "Garras", "combat_id": "negro", "weapon": "", "color": Color(0.36, 0.94, 0.62)},
	"magic": {"name": "Magia", "combat_id": "mago", "weapon": "", "color": Color(0.72, 0.48, 1.0)},
	"stand": {"name": "Stand", "combat_id": "catknight", "weapon": "", "color": Color(0.45, 0.70, 1.0)},
	"sword": {"name": "Espada y escudo", "combat_id": "diamond", "weapon": "", "color": Color(0.38, 0.84, 1.0)},
}
const DEFAULT_CLASS := {
	"cat": "guitar",
	"pelu": "furball",
	"negro": "claws",
	"diamond": "sword",
	"mago": "magic",
	"catknight": "stand",
}
const DEFAULT_COSMETICS := {
	"cat": {"fur": 0, "eyes": 0, "clothes": 0},
	"pelu": {"fur": 1, "eyes": 1, "clothes": 5},
	"negro": {"fur": 2, "eyes": 2, "clothes": 4},
	"diamond": {"fur": 4, "eyes": 0, "clothes": 1},
	"mago": {"fur": 5, "eyes": 1, "clothes": 4},
	"catknight": {"fur": 1, "eyes": 2, "clothes": 2},
}
const FUR_COLORS := [
	{"name": "Índigo", "color": Color(0.27, 0.23, 0.43)},
	{"name": "Crema", "color": Color(0.92, 0.78, 0.57)},
	{"name": "Noche", "color": Color(0.22, 0.20, 0.29)},
	{"name": "Canela", "color": Color(0.76, 0.37, 0.20)},
	{"name": "Plata", "color": Color(0.64, 0.72, 0.78)},
	{"name": "Chocolate", "color": Color(0.42, 0.24, 0.16)},
]
const EYE_COLORS := [
	{"name": "Cian", "color": Color(0.25, 0.98, 1.0)},
	{"name": "Ámbar", "color": Color(1.0, 0.72, 0.18)},
	{"name": "Esmeralda", "color": Color(0.22, 0.96, 0.48)},
	{"name": "Violeta", "color": Color(0.72, 0.38, 1.0)},
	{"name": "Rosa", "color": Color(1.0, 0.38, 0.67)},
]
const CLOTH_COLORS := [
	{"name": "Carmesí", "color": Color(0.75, 0.12, 0.20)},
	{"name": "Azul", "color": Color(0.12, 0.40, 0.88)},
	{"name": "Dorado", "color": Color(0.92, 0.65, 0.16)},
	{"name": "Menta", "color": Color(0.16, 0.72, 0.54)},
	{"name": "Violeta", "color": Color(0.50, 0.20, 0.75)},
	{"name": "Rosa", "color": Color(0.90, 0.32, 0.57)},
]
const EAR_NAMES := ["Clásicas", "Redondas", "Caídas"]
const OUTFIT_NAMES := ["Original", "Capa corta", "Túnica", "Bufanda"]

static var _loaded := false
static var _profiles: Dictionary = {}
static var selected_race := "cat"

static func _defaults(race_id: String) -> Dictionary:
	var cosmetics: Dictionary = DEFAULT_COSMETICS.get(race_id, DEFAULT_COSMETICS["cat"])
	return {
		"weapon_class": String(DEFAULT_CLASS.get(race_id, "guitar")),
		"fur": int(cosmetics["fur"]),
		"eyes": int(cosmetics["eyes"]),
		"ears": 0,
		"clothes": int(cosmetics["clothes"]),
		"outfit": 0,
	}

static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	selected_race = str(cfg.get_value("selection", "race", "cat"))
	for race_id in DEFAULT_CLASS:
		var section := "race_" + str(race_id)
		var data := _defaults(str(race_id))
		var class_id := str(cfg.get_value(section, "weapon_class", data["weapon_class"]))
		if CLASS_INFO.has(class_id):
			data["weapon_class"] = class_id
		for key in ["fur", "eyes", "ears", "clothes"]:
			data[key] = int(cfg.get_value(section, key, data[key]))
		data["fur"] = posmod(int(data["fur"]), FUR_COLORS.size())
		data["eyes"] = posmod(int(data["eyes"]), EYE_COLORS.size())
		data["ears"] = posmod(int(data["ears"]), EAR_NAMES.size())
		data["clothes"] = posmod(int(data["clothes"]), CLOTH_COLORS.size())
		data["outfit"] = posmod(int(cfg.get_value(section, "outfit", 0)), OUTFIT_NAMES.size())
		_profiles[str(race_id)] = data
	if not DEFAULT_CLASS.has(selected_race):
		selected_race = "cat"

static func get_profile(race_id: String) -> Dictionary:
	_ensure_loaded()
	if not _profiles.has(race_id):
		_profiles[race_id] = _defaults(race_id)
	return _profiles[race_id]

static func set_race(race_id: String) -> void:
	_ensure_loaded()
	if not DEFAULT_CLASS.has(race_id):
		return
	selected_race = race_id
	_save()

static func set_field(race_id: String, key: String, value: Variant) -> void:
	_ensure_loaded()
	if not DEFAULT_CLASS.has(race_id):
		return
	var data := get_profile(race_id)
	if key == "weapon_class":
		if not CLASS_INFO.has(str(value)):
			return
	elif not key in ["fur", "eyes", "ears", "clothes", "outfit"]:
		return
	data[key] = value
	_profiles[race_id] = data
	_save()

static func combat_id_for(class_id: String) -> String:
	var info: Dictionary = CLASS_INFO.get(class_id, CLASS_INFO["guitar"])
	return str(info["combat_id"])

static func display_class_name(class_id: String) -> String:
	var info: Dictionary = CLASS_INFO.get(class_id, CLASS_INFO["guitar"])
	return str(info["name"])

static func weapon_level(race_id: String) -> int:
	return Progression.level_of(race_id)

static func apply_to_rig(rig: Dictionary, profile: Dictionary, race_id: String = "") -> void:
	if not rig.has("root") or not is_instance_valid(rig["root"]):
		return
	var fur: Color = FUR_COLORS[posmod(int(profile.get("fur", 0)), FUR_COLORS.size())]["color"]
	var eyes: Color = EYE_COLORS[posmod(int(profile.get("eyes", 0)), EYE_COLORS.size())]["color"]
	var clothes: Color = CLOTH_COLORS[posmod(int(profile.get("clothes", 0)), CLOTH_COLORS.size())]["color"]
	_tint_meshes(rig["root"], fur, eyes, clothes, race_id)
	_add_ear_style(rig["root"], int(profile.get("ears", 0)), fur)
	_add_outfit(rig["root"], int(profile.get("outfit", 0)), clothes)

static func _tint_meshes(node: Node, fur: Color, eyes: Color, clothes: Color, race_id: String) -> void:
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		var mesh_name := mesh_node.name.to_lower()
		var tint := Color.WHITE
		if mesh_name.contains("eye") or mesh_name.contains("ojo"):
			tint = eyes
		elif mesh_name.contains("fur") or mesh_name.contains("calico") or mesh_name.contains("tail"):
			tint = fur
		elif mesh_name.contains("scarf") or mesh_name.contains("cape") or mesh_name.contains("chest") or mesh_name.contains("collar") or mesh_name.contains("armor") or mesh_name.contains("robe"):
			tint = clothes
		if mesh_node.material_override is StandardMaterial3D:
			var source := mesh_node.material_override as StandardMaterial3D
			if race_id == "mago" and source.albedo_color.is_equal_approx(Color(0.40, 0.24, 0.13)):
				tint = fur
			if tint != Color.WHITE:
				var material := source.duplicate() as StandardMaterial3D
				material.albedo_color = tint
				mesh_node.material_override = material
	for child in node.get_children():
		_tint_meshes(child, fur, eyes, clothes, race_id)

static func _add_ear_style(root: Node3D, style: int, fur: Color) -> void:
	if style == 0:
		return
	var group := Node3D.new()
	group.name = "CreatorEarStyle"
	root.add_child(group)
	var material := PS2Materials.make_unshaded(fur)
	for side in [-1.0, 1.0]:
		var ear := MeshInstance3D.new()
		if style == 1:
			var sphere := SphereMesh.new()
			sphere.radius = 0.12
			sphere.height = 0.20
			ear.mesh = sphere
			ear.position = Vector3(side * 0.18, 1.52, 0.02)
		else:
			var prism := PrismMesh.new()
			prism.size = Vector3(0.15, 0.32, 0.10)
			ear.mesh = prism
			ear.position = Vector3(side * 0.22, 1.43, 0.01)
			ear.rotation.z = side * deg_to_rad(38.0)
		ear.material_override = material
		ear.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		group.add_child(ear)

static func _add_outfit(root: Node3D, style: int, color: Color) -> void:
	if style <= 0:
		return
	var group := Node3D.new()
	group.name = "CreatorOutfit"
	root.add_child(group)
	var material := PS2Materials.make_unshaded(color)
	if style == 1:
		for side in [-1.0, 1.0]:
			var panel := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(0.24, 0.46, 0.055)
			panel.mesh = mesh
			panel.position = Vector3(side * 0.14, 0.78, -0.20)
			panel.rotation.x = deg_to_rad(-12.0)
			panel.material_override = material
			panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			group.add_child(panel)
	elif style == 2:
		var tunic := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.39, 0.43, 0.30)
		tunic.mesh = mesh
		tunic.position = Vector3(0.0, 0.83, 0.02)
		tunic.material_override = material
		tunic.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		group.add_child(tunic)
	else:
		var scarf := MeshInstance3D.new()
		var mesh := TorusMesh.new()
		mesh.inner_radius = 0.15
		mesh.outer_radius = 0.23
		mesh.rings = 8
		mesh.ring_segments = 10
		scarf.mesh = mesh
		scarf.position = Vector3(0.0, 1.12, 0.0)
		scarf.material_override = material
		scarf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		group.add_child(scarf)

static func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("selection", "race", selected_race)
	for race_id in _profiles:
		var data: Dictionary = _profiles[race_id]
		var section := "race_" + str(race_id)
		for key in data:
			cfg.set_value(section, str(key), data[key])
	var err := cfg.save(SAVE_PATH)
	if err != OK:
		push_error("CharacterProfile: no se pudo guardar el personaje (%s)" % error_string(err))
