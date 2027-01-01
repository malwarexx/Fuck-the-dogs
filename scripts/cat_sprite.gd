extends Node3D
# El gatito como sprite 2D en pantalla (no baja de resolución con la opción de 3D).
# 8 direcciones; poses: 0-3 respira, 4 parpadea, 5-12 camina, 13 ataca, 14 bloquea, 15-16 mira a los lados
# En cinemáticas, siesta o escenas especiales vuelve solo al modelo 3D.

const Bake = preload("res://scripts/sprite_bake.gd")
const DIRS := 8
const POSES := 17
const Eyes = preload("res://scripts/cat_eyes.gd")
const CELL := 128
const WORLD := 2.6
const FEET := 0.95

static var _sheets: Dictionary = {}

var player: Node3D = null
var _sprite: Sprite2D
var _stand: Sprite2D
var _idle := 0.0
var _hidden := {}          # malla -> capas originales
var _walk := 0.0
var _scan := 0.0

func _ready() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 0   # encima del 3D, debajo del HUD
	add_child(capa)
	_stand = _sprite2d(capa, 2)
	_sprite = _sprite2d(capa, POSES)
	MeshFactory3D.add_shadow_blob(self, 0.6)

func _sprite2d(capa: CanvasLayer, poses: int) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.hframes = DIRS
	sp.vframes = poses
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.offset = Vector2(0, -FEET / WORLD * CELL)
	sp.material = ShaderMaterial.new()
	sp.material.shader = preload("res://scripts/pixel_cat.gdshader")
	sp.visible = false
	capa.add_child(sp)
	return sp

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
		mi.visible = mi.name != "ShadowBlob"   # la sombra va en el piso, no en el dibujo
	var walking := pose >= 5 and pose <= 12
	var phase := (pose - 5) * TAU / 8.0 if walking else pose * TAU / 4.0
	var swing := sin(phase) * 0.6 if walking else 0.0
	part["leg_l"].rotation.x = swing
	part["leg_r"].rotation.x = -swing
	part["arm_l"].rotation.x = -swing * 0.7
	part["arm_r"].rotation.x = swing * 0.7
	# capa y cola: ondean quieto y vuelan al caminar
	var i := 0
	for key in ["cape", "cape_s2", "cape_s3", "tail"]:
		if rig.get(key) is Node3D:
			var n: Node = dup
			for idx in _path(rig[key]):
				n = n.get_child(idx)
			var wave := sin(phase - i * 1.2)
			if key == "tail":
				n.rotation.y += wave * 0.35
			else:
				n.rotation.x += (0.35 if walking else 0.06) + wave * (0.22 if walking else 0.12)
		i += 1
	if pose < 5:
		part["body"].position.y += sin(phase) * 0.015   # respiración
	if pose == 4:
		Eyes.set_open(Eyes.find(dup), 0.0)
	elif pose == 13:
		part["arm_r"].rotation.x = -1.5
		part["body"].rotation.x = 0.10
	elif pose == 14:
		part["arm_r"].rotation = Vector3(-1.4, 0, -0.55)
		part["arm_l"].rotation = Vector3(-1.4, 0, 0.55)
	elif pose >= 15:
		part["body"].rotation.y = 0.45 if pose == 15 else -0.45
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

func _bake_stand() -> void:
	_sheets["stand"] = null
	var cells: Array = []
	for pose in 2:
		for d in DIRS:
			var parts: Dictionary = load("res://scripts/catknight.gd").build_stand()
			parts["arm"].rotation.x -= 0.9 * pose
			parts["root"].rotation.y = d * TAU / DIRS
			cells.append({"node": parts["root"], "col": d, "row": pose, "feet": FEET})
	_sheets["stand"] = await Bake.render(get_tree(), cells, DIRS, 2, CELL, WORLD * 2.0, -20.0)

# Coloca un sprite 2D donde está su punto 3D, con el tamaño que le toca por distancia
func _place(sp: Sprite2D, cam: Camera3D, pos: Vector3, world: float, s: Vector3) -> bool:
	if cam.is_position_behind(pos):
		return false
	sp.position = cam.unproject_position(pos)
	var px := sp.position.distance_to(cam.unproject_position(pos + cam.global_basis.y))
	sp.scale = Vector2(s.x, s.y) * px * world / CELL
	return true

func _update_stand(cam: Camera3D) -> void:
	var knight = player._knight
	if knight == null or not is_instance_valid(knight._root_node):
		_stand.visible = false
		return
	if not _sheets.has("stand"):
		_bake_stand()
		return
	var root: Node3D = knight._root_node
	if _sheets["stand"] == null:
		return
	for mi in root.find_children("*", "VisualInstance3D", true, false):
		if mi.layers != 0:
			_hidden[mi] = mi.layers
			mi.layers = 0
	_stand.texture = _sheets["stand"]
	var dir := posmod(roundi((root.global_rotation.y - cam.global_rotation.y) / (TAU / DIRS)), DIRS)
	_stand.frame = (DIRS if knight._busy > 0.0 else 0) + dir
	var float_y := sin(Time.get_ticks_msec() * 0.004) * 0.06
	_stand.visible = _place(_stand, cam, root.global_position + Vector3(0, float_y, 0), WORLD * 2.0, root.scale) and root.is_visible_in_tree()

func _show_3d() -> void:
	_sprite.visible = false
	_stand.visible = false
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
		_idle = 0.0
		_walk += delta * 16.0
		pose = 5 + int(_walk) % 8
	else:
		_idle += delta
		pose = int(_idle * 5.0) % 4
		if fmod(_idle, 2.7) > 2.55:
			pose = 4   # parpadeo
		elif fmod(_idle, 9.0) > 6.5:
			pose = 15 if fmod(_idle, 9.0) < 7.7 else 16   # mira a los lados
	var just_shot: bool = not player.shoot_timer.is_stopped() and player.shoot_timer.time_left > player.shoot_timer.wait_time - 0.18
	if just_shot or player.mage_force_time > 0.0 or (player._knight != null and player._knight._busy > 0.0):
		pose = 13
	if Controls.is_focus() and player.character_id in ["negro", "catknight", "diamond"]:
		pose = 14
	var dir := posmod(roundi((player.visuals.global_rotation.y - cam.global_rotation.y) / (TAU / DIRS)), DIRS)
	_sprite.frame = pose * DIRS + dir
	var feet: Vector3 = player.get_global_transform_interpolated().origin
	feet.y += player.visuals.position.y
	var ok := _place(_sprite, cam, feet, WORLD, player.visuals.scale)
	# parpadeo de invulnerabilidad igual que en 3D
	var blink: bool = player._visuals_meshes.is_empty() or player._visuals_meshes[0].visible
	_sprite.visible = ok and player.visuals.visible and blink
	_update_stand(cam)
