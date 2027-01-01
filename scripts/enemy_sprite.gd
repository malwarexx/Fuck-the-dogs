extends Node3D
# Dibuja a un enemigo como sprite 2D. La primera vez "fotografía" su modelo 3D en
# 8 direcciones y 7 poses (una sola hoja por tipo, con la luz ya pintada) y luego
# el modelo queda oculto: un enemigo = un solo dibujado.

const DIRS := 8
const POSES := 7        # 0 quieto, 1-4 caminando, 5 preparando, 6 atacando
const CELL := 96        # píxeles por cuadro
const WORLD := 2.6      # metros que abarca cada cuadro
const FEET := 0.95      # de los pies al centro del cuadro

static var _sheets: Dictionary = {}   # tipo -> ImageTexture (o null mientras se crea)

var enemy: Node3D = null
var kind := ""
var _sprite: Sprite3D = null
var _attack_t := 0.0
var _last_cast := 0.0

func setup(owner_enemy: Node3D) -> void:
	enemy = owner_enemy
	kind = enemy.get_script().resource_path.get_file().get_basename()

func _ready() -> void:
	MeshFactory3D.add_shadow_blob(self, 0.75)
	if not _sheets.has(kind):
		_sheets[kind] = null
		_bake.call_deferred(kind, enemy.skin_index, get_tree())

static func _pose_rig(which: String, rig: Dictionary, pose: int) -> void:
	var body: Node3D = rig["body"]
	var phase := (pose - 1) * TAU / 4.0 + PI / 4.0
	var walking := pose >= 1 and pose <= 4
	body.position.y = 0.58 + (absf(sin(phase)) * 0.10 if walking else 0.0)
	var swing := sin(phase) * 0.65 if walking else 0.0
	rig["leg_fl"].rotation.x = swing
	rig["leg_br"].rotation.x = swing
	rig["leg_fr"].rotation.x = -swing
	rig["leg_bl"].rotation.x = -swing
	rig["tail"].rotation.y = swing * 0.7
	if pose == 5:
		body.rotation.x = -0.28 if which == "enemy_charger" else 0.16
	elif pose == 6:
		body.rotation.x = -0.20
		rig["leg_fl"].rotation.x = 0.8
		rig["leg_fr"].rotation.x = 0.8

static func _model(which: String, skin: int, pose: int) -> Node3D:
	var rig: Dictionary = MeshFactory3D.build_dog_rig(DogBase.SKIN_IDS[skin])
	preload("res://scripts/monster_skins.gd").apply(which, rig)
	var body: Node3D = rig["body"]
	match which:
		"enemy_sword":
			var sword: Node3D = MeshFactory3D.build_sword_mesh()
			sword.rotation_degrees = Vector3(68, 0, -25) if pose == 5 else (Vector3(-10, 75, 0) if pose == 6 else Vector3(14, 0, 0))
			rig["weapon_mount"].add_child(sword)
		"enemy_archer":
			var bow: Node3D = MeshFactory3D.build_bow_mesh()
			bow.position.z = -0.24 if pose == 5 else (0.14 if pose == 6 else 0.0)
			rig["weapon_mount"].add_child(bow)
		"enemy_bomber":
			var sack: Node3D = MeshFactory3D.build_bomber_sack_mesh()
			sack.position = Vector3(0, 0.42, 0.08)
			sack.scale = Vector3.ONE * (1.45 if pose >= 5 else 1.0)
			body.add_child(sack)
		"enemy_charger":
			body.add_child(MeshFactory3D.build_charger_armor_mesh())
		"enemy_mage":
			var staff: Node3D = MeshFactory3D.build_mage_staff_mesh()
			staff.rotation_degrees.x = 45.0 if pose == 5 else (-40.0 if pose == 6 else 0.0)
			rig["weapon_mount"].add_child(staff)
			var hat: Node3D = MeshFactory3D.build_mage_hat_mesh()
			hat.position = Vector3(0.0, 0.56, -0.52)
			body.add_child(hat)
	_pose_rig(which, rig, pose)
	return rig["root"]

static func _bake(which: String, skin: int, tree: SceneTree) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(CELL * DIRS, CELL * POSES)
	view.own_world_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	tree.root.add_child(view)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.62, 0.60, 0.82)
	env.environment.ambient_light_energy = 0.95
	view.add_child(env)
	# luz principal cálida arriba-izquierda y contraluz azul: queda pintada en el sprite
	for l in [[Vector3(-40, -35, 0), Color(1.0, 0.90, 0.75), 1.05], [Vector3(-15, 140, 0), Color(0.40, 0.65, 1.0), 0.90]]:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = l[0]
		sun.light_color = l[1]
		sun.light_energy = l[2]
		view.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = WORLD * POSES
	view.add_child(cam)
	cam.rotation_degrees.x = -20.0
	cam.position = cam.basis.z * 40.0
	cam.current = true
	for pose in POSES:
		for d in DIRS:
			var model := _model(which, skin, pose)
			var center := cam.basis.x * ((d - (DIRS - 1) * 0.5) * WORLD) + cam.basis.y * (((POSES - 1) * 0.5 - pose) * WORLD)
			model.position = center - Vector3(0, FEET, 0)
			model.rotation.y = d * TAU / DIRS
			view.add_child(model)
	for i in 3:
		await tree.process_frame
	await RenderingServer.frame_post_draw
	var img := view.get_texture().get_image()
	view.queue_free()
	if img != null and not img.is_empty() and not img.get_used_rect().size == Vector2i.ZERO:
		_sheets[which] = ImageTexture.create_from_image(img)

func _make_sprite(tex: Texture2D) -> void:
	_sprite = Sprite3D.new()
	_sprite.texture = tex
	_sprite.hframes = DIRS
	_sprite.vframes = POSES
	_sprite.pixel_size = WORLD / CELL
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_sprite.shaded = false
	_sprite.offset = Vector2(0, FEET / WORLD * CELL)   # apoya los pies en el suelo
	add_child(_sprite)
	enemy.visuals.visible = false

func _attack_pose(delta: float) -> int:
	_attack_t = maxf(0.0, _attack_t - delta)
	match kind:
		"enemy_sword":
			var s: int = enemy.state
			if s == 1: return 5
			if s == 2 or s == 3: return 6
		"enemy_archer":
			if enemy.is_aiming:
				_attack_t = 0.18
				return 5
		"enemy_bomber":
			if enemy._fusing: return 5 if fmod(enemy._fuse_timer, 0.16) > 0.08 else 6
		"enemy_charger":
			var s: int = enemy.state
			if s == 1: return 5
			if s == 2: return 6
		"enemy_mage":
			var left: float = enemy._cast_timer
			if left > _last_cast + 0.5:
				_attack_t = 0.28
			_last_cast = left
			if left < 0.45: return 5
	return 6 if _attack_t > 0.0 else -1

func _process(delta: float) -> void:
	if not is_instance_valid(enemy) or not is_instance_valid(enemy.visuals):
		return
	if _sprite == null:
		var tex: Texture2D = _sheets.get(kind)
		if tex == null:
			return   # mientras se crea la hoja se ve el modelo 3D
		_make_sprite(tex)
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var view_yaw := cam.global_rotation.y
	var dir := posmod(roundi((enemy.visuals.global_rotation.y - view_yaw) / (TAU / DIRS)), DIRS)
	var pose := _attack_pose(delta)
	if pose < 0:
		var moving: bool = enemy.velocity.length() > 0.3
		pose = 1 + posmod(int(enemy.walk_time / (PI / 2.0)), 4) if moving else 0
	_sprite.frame = pose * DIRS + dir
	# respeta los aplastones del golpe y el tamaño de los élite
	var s: Vector3 = enemy.visuals.scale
	_sprite.scale = Vector3(s.x, s.y, 1.0)
	_sprite.modulate = Color(3.5, 3.5, 3.5) if enemy.flash_time > 0.0 else Color.WHITE
