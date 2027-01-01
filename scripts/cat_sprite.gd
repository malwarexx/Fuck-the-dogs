extends Node3D
# El gatito como sprite 2D: 8 direcciones y 7 poses sacadas de su propio modelo.
# En cinemáticas, siesta o escenas especiales vuelve solo al modelo 3D.

const Bake = preload("res://scripts/sprite_bake.gd")
const DIRS := 8
const POSES := 7        # 0 quieto, 1-4 caminando, 5 atacando, 6 bloqueando
const CELL := 128
const WORLD := 2.6
const FEET := 0.95

static var _sheets: Dictionary = {}

var player: Node3D = null
var _sprite: Sprite3D
var _hidden := {}          # malla -> capas originales
var _walk := 0.0
var _scan := 0.0

func _ready() -> void:
	_sprite = Sprite3D.new()
	_sprite.hframes = DIRS
	_sprite.vframes = POSES
	_sprite.pixel_size = WORLD / CELL
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_sprite.offset = Vector2(0, FEET / WORLD * CELL)
	_sprite.visible = false
	add_child(_sprite)
	MeshFactory3D.add_shadow_blob(self, 0.6)

# Ruta por índices: sirve para encontrar la misma pieza en la copia
func _path(node: Node) -> Array:
	var out: Array = []
	while node != player.visuals and node != null:
		out.push_front(node.get_index())
		node = node.get_parent()
	return out

func _copy(pose: int) -> Node3D:
	var rig: Dictionary = player._cat_rig
	var dup: Node3D = player.visuals.duplicate(0)
	var part := {}
	for key in ["body", "arm_l", "arm_r", "leg_l", "leg_r"]:
		var n: Node = dup
		for i in _path(rig[key]):
			n = n.get_child(i)
		part[key] = n
		n.rotation = Vector3.ZERO
	for mi in dup.find_children("*", "VisualInstance3D", true, false):
		mi.layers = 1
		mi.visible = true
	var swing := sin((pose - 1) * TAU / 4.0 + PI / 4.0) * 0.6 if pose >= 1 and pose <= 4 else 0.0
	part["leg_l"].rotation.x = swing
	part["leg_r"].rotation.x = -swing
	part["arm_l"].rotation.x = -swing * 0.7
	part["arm_r"].rotation.x = swing * 0.7
	if pose == 5:
		part["arm_r"].rotation.x = -1.5
		part["body"].rotation.x = 0.10
	elif pose == 6:
		part["arm_r"].rotation = Vector3(-1.4, 0, -0.55)
		part["arm_l"].rotation = Vector3(-1.4, 0, 0.55)
	dup.visible = true
	return dup

func _bake(key: String) -> void:
	_sheets[key] = null
	var cells: Array = []
	for pose in POSES:
		var base := _copy(pose)
		for d in DIRS:
			var model: Node3D = base if d == 0 else base.duplicate(0)
			model.rotation = Vector3(0, d * TAU / DIRS, 0)
			model.scale = Vector3.ONE
			cells.append({"node": model, "col": d, "row": pose, "feet": FEET})
	var tex: ImageTexture = await Bake.render(get_tree(), cells, DIRS, POSES, CELL, WORLD, -20.0)
	if tex != null:
		_sheets[key] = tex

func _show_3d() -> void:
	_sprite.visible = false
	for mi in _hidden:
		if is_instance_valid(mi):
			mi.layers = _hidden[mi]
	_hidden.clear()

func _hide_3d() -> void:
	for mi in player.visuals.find_children("*", "VisualInstance3D", true, false):
		if mi.layers != 0:
			_hidden[mi] = mi.layers
			mi.layers = 0

func _special() -> bool:
	if player.is_cinematic_frozen or player._pelu_sleeping or player.current_hp <= 0:
		return true
	return player._knight != null and player._knight._cine >= 0.0

func _process(delta: float) -> void:
	if not is_instance_valid(player) or not is_instance_valid(player.visuals):
		return
	if _special():
		_show_3d()
		return
	var key := "%s_%s" % [player.character_id, player.current_weapon]
	if not _sheets.has(key):
		_show_3d()
		_bake(key)
		return
	var tex: Texture2D = _sheets[key]
	var cam := get_viewport().get_camera_3d()
	if tex == null or cam == null:
		return
	_scan -= delta
	if _hidden.is_empty() or _scan <= 0.0:   # piezas nuevas (armas, mejoras) también se ocultan
		_scan = 0.5
		_hide_3d()
	_sprite.texture = tex
	var pose := 0
	var moving: bool = Vector2(player.velocity.x, player.velocity.z).length() > 0.5
	if moving:
		_walk += delta * 9.0
		pose = 1 + int(_walk) % 4
	var just_shot: bool = not player.shoot_timer.is_stopped() and player.shoot_timer.time_left > player.shoot_timer.wait_time - 0.18
	if just_shot or player.mage_force_time > 0.0 or (player._knight != null and player._knight._busy > 0.0):
		pose = 5
	if Controls.is_focus() and player.character_id in ["negro", "catknight", "diamond"]:
		pose = 6
	var dir := posmod(roundi((player.visuals.global_rotation.y - cam.global_rotation.y) / (TAU / DIRS)), DIRS)
	_sprite.frame = pose * DIRS + dir
	var s: Vector3 = player.visuals.scale
	_sprite.scale = Vector3(s.x, s.y, 1.0)
	# parpadeo de invulnerabilidad igual que en 3D
	var blink: bool = player._visuals_meshes.is_empty() or player._visuals_meshes[0].visible
	_sprite.visible = player.visuals.visible and blink
