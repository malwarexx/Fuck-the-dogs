extends Node3D
# Zona de buff: cualquier gato (grupo "player") que entre recibe los efectos.

const Runes = preload("res://scripts/rune_magic.gd")

var buffs: Array[String] = []
var radius: float = 2.6
var duration: float = 6.0
var _age: float = 0.0
var _heal_timer: float = 0.0
var _shielded: Array = []
var _spin: Node3D

func _ready() -> void:
	_spin = Node3D.new()
	add_child(_spin)
	var dot = BoxMesh.new()
	dot.size = Vector3(0.22, 0.05, 0.22)
	for i in 36:
		var id = buffs[i % buffs.size()]
		var mi = MeshInstance3D.new()
		mi.mesh = dot
		mi.material_override = PS2Materials.make_unshaded(Runes.INFO[id]["color"])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(cos(i * TAU / 36.0), 0, sin(i * TAU / 36.0)) * radius
		_spin.add_child(mi)
	for i in buffs.size():
		var label = Label3D.new()
		label.text = "+ " + Runes.INFO[buffs[i]]["name"]
		label.modulate = Runes.INFO[buffs[i]]["color"]
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 48
		label.pixel_size = 0.006
		label.position = Vector3(0, 2.3 + i * 0.35, 0)
		add_child(label)

func _process(delta: float) -> void:
	_age += delta
	_spin.rotation.y += delta * 1.5
	if _age >= duration:
		queue_free()
		return
	_heal_timer -= delta
	var heal_now = _heal_timer <= 0.0
	if heal_now:
		_heal_timer = 2.0
	for cat in get_tree().get_nodes_in_group("player"):
		if not cat.has_method("mage_buff"):
			continue
		var d = cat.global_position - global_position
		if Vector2(d.x, d.z).length() > radius:
			continue
		if "heal" in buffs and heal_now:
			cat.mage_buff("heal")
		if "shield" in buffs and not cat in _shielded:
			_shielded.append(cat)
			cat.mage_buff("shield")
		if "force" in buffs:
			cat.mage_buff("force")
