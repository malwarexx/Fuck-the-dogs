extends Node3D
class_name Main

# ==============================================================================
# CONTROLADOR PRINCIPAL 3D — ESTILO BINDING OF ISAAC (DARK FANTASY PS2)
# - Mapa de cuartos conectados (Inicio, Combate, Tesoro de Armas, Altar, Jefe)
# - Minimapa en vivo arriba-derecha + barra de armas abajo-izquierda
# - 5 tipos de enemigos perros + Jefe The Ar-CANgel en el Limbo ampliado
# ==============================================================================

@export var enemy_archer_scene: PackedScene = preload("res://scenes/enemy_archer.tscn")
@export var enemy_sword_scene: PackedScene = preload("res://scenes/enemy_sword.tscn")
@export var enemy_charger_scene: PackedScene = preload("res://scenes/enemy_charger.tscn")
@export var enemy_mage_scene: PackedScene = preload("res://scenes/enemy_mage.tscn")
@export var enemy_bomber_scene: PackedScene = preload("res://scenes/enemy_bomber.tscn")

const BossAngelClass = preload("res://scripts/boss_angel.gd")
const RoomDeco = preload("res://scripts/room_deco.gd")
const RoomAmbience = preload("res://scripts/room_ambience.gd")
const PeluEffectsClass = preload("res://scripts/pelu_effects.gd")

var score: int = 0
var is_game_over: bool = false
var is_victory: bool = false
var is_paused: bool = false
var fps_timer: float = 0.0

# Mapa de cuartos estilo Binding of Isaac: Vector2i -> Dictionary
var rooms: Dictionary = {}
var current_coord: Vector2i = Vector2i.ZERO
var _is_transitioning_room: bool = false
var _door_grace_timer: float = 0.0
var is_boss_wave: bool = false
var has_skipped_to_boss: bool = false
var _boss_ref: Node3D = null
var _room_props: Node3D = null
var _deco_seed: int = 0
var _obstacle_nodes: Array[Node3D] = []   # obstáculos activos en la sala
var _active_pedestals: Array[Dictionary] = []

static var player_ref: Node3D = null

@onready var player: Player = $Player
@onready var enemies_container: Node3D = $Enemies
@onready var bullets_container: Node3D = $Bullets
@onready var spawn_timer: Timer = $SpawnTimer
@onready var arena: Arena = $Arena

@onready var hp_label: Label = $UI/HUD/HPLabel
@onready var hp_bar: ProgressBar = $UI/HUD/HPBar
@onready var wave_label: Label = $UI/HUD/WaveLabel
@onready var enemies_left_label: Label = $UI/HUD/EnemiesLeftLabel
@onready var score_label: Label = $UI/HUD/ScoreLabel
@onready var fps_label: Label = $UI/HUD/FPSLabel
@onready var controls_label: Label = $UI/HUD/ControlsLabel

@onready var boss_hp_container: VBoxContainer = $UI/HUD/BossHPContainer
@onready var boss_phase_label: Label = $UI/HUD/BossHPContainer/BossPhaseLabel
@onready var boss_bar: ProgressBar = $UI/HUD/BossHPContainer/BossBar

@onready var wave_banner: Label = $UI/WaveBanner
@onready var upgrade_panel: Control = $UI/UpgradePanel

@onready var game_over_panel: Control = $UI/GameOverPanel
@onready var btn_restart: Button = $UI/GameOverPanel/VBox/BtnRestart
@onready var btn_menu: Button = $UI/GameOverPanel/VBox/BtnMenu

@onready var pause_panel: Control = $UI/PausePanel
@onready var btn_resume: Button = $UI/PausePanel/VBox/BtnResume
@onready var btn_pause_menu: Button = $UI/PausePanel/VBox/BtnPauseMenu

@onready var victory_panel: Control = $UI/VictoryPanel
@onready var victory_stats: Label = $UI/VictoryPanel/VBox/VictoryStats
@onready var btn_victory_restart: Button = $UI/VictoryPanel/VBox/BtnVictoryRestart
@onready var btn_victory_menu: Button = $UI/VictoryPanel/VBox/BtnVictoryMenu

var _minimap: DungeonMinimap = null
var _level_label: Label = null
var _weapon_label: Label = null
var _pelu_charge_label: Label = null
var _room_fade: ColorRect = null
var _boss_door_warn_cd: float = 0.0
var _iris_overlay: Control = null
var _iris_radius: float = 0.0
var _interact_prompt: Label = null
var _interact_prompt_world_pos: Vector3 = Vector3.ZERO
var _enemies_pending_spawn: int = 0   # cuántos enemigos faltan por spawnear
var _card_anim_active: bool = false
var _floating_cards: Array[Control] = []
var _cards_time: float = 0.0
var _card_layer: CanvasLayer = null   # pre-creado en _ready, evita spike al abrir
var _card_prev_3d_scale: float = 0.55

# Experiencia, subidas de nivel y optimización de render
var _exp_orbs: Array[Dictionary] = []
var _pending_stat_picks: int = 0
var _stat_panel: CanvasLayer = null
var _run_ready: bool = false
var _intro: CanvasLayer = null
var _ambient_on: bool = false
var _cull_timer: float = 0.0
static var _exp_orb_mesh: Mesh = null
static var _exp_orb_mat: StandardMaterial3D = null

static var _sign_wood_mesh: Mesh = null
static var _sign_iron_mesh: Mesh = null
static var _sign_gold_mesh: Mesh = null
# Materiales de pedestales cacheados (evita compilar shaders al spawnar)
static var _ped_gem_mat: StandardMaterial3D = null
static var _ped_halo_mats: Dictionary = {}

# Estilos cacheados para las cartas (evita crear StyleBoxFlat por carta)


const DIR_VEC = {
	"N": Vector2i(0, -1),
	"S": Vector2i(0, 1),
	"E": Vector2i(1, 0),
	"W": Vector2i(-1, 0),
}
const OPP_DIR = {"N": "S", "S": "N", "E": "W", "W": "E"}

# Obstáculos y decoraciones procedurales
const OBS_TNT_DMG_PLAYER: int   = 2
const OBS_TNT_DMG_ENEMY: int    = 5
const OBS_TNT_RADIUS: float     = 3.5
const OBS_SPIKE_DMG: int        = 1
const OBS_SPIKE_CD: float       = 1.2   # daño cada 1.2s
const OBS_BOX_HEAL: int         = 1
const OBS_BOX_HEAL_CHANCE: float = 0.40  # 40% de soltar comida

func _ready() -> void:
	# Inicializar Controls si no fue creado en el menú
	if not Controls._instance:
		var c = Controls.new()
		add_child(c)

	game_over_panel.visible = false
	pause_panel.visible = false
	_boton_opciones()
	victory_panel.visible = false
	upgrade_panel.visible = false
	boss_hp_container.visible = false
	wave_banner.visible = false

	add_to_group("box_manager")
	RoomDeco.clear_cache()
	_deco_seed = randi() % 100000
	btn_restart.pressed.connect(_on_restart_pressed)
	btn_menu.pressed.connect(_on_menu_pressed)
	btn_resume.pressed.connect(_on_resume_pressed)
	btn_pause_menu.pressed.connect(_on_menu_pressed)
	btn_victory_restart.pressed.connect(_on_restart_pressed)
	btn_victory_menu.pressed.connect(_on_menu_pressed)
	upgrade_panel.upgrade_selected.connect(_on_upgrade_selected)

	# Pre-calentar todos los caches (0 tirones al disparar o spawnear)
	for tex_id in ["cobble", "dead_grass", "stone_wall", "limbo_marble", "mandala", "shadow_blob", "bark", "wood_sign", "fur_cat", "fur_golden", "fur_dalmatian", "fur_boxer", "fur_husky", "scarf_cloth", "boss_armor", "boss_wing", "rust_iron", "ps2_vignette"]:
		PS2Materials.get_texture(tex_id)
	# Pre-calentar materiales de enemigos para evitar tirón al spawnar
	for mat_key in ["fur_golden", "fur_dalmatian", "fur_boxer", "fur_husky", "iron", "bark", "limbo_gold"]:
		PS2Materials.get_mat(mat_key)
	for icon_id in ["icon_faster_attack", "icon_more_damage", "icon_multishot", "icon_move_speed", "icon_heal_and_hp", "icon_pogo_shield"]:
		UpgradePanel.get_icon_tex(icon_id)
	Bullet._ensure_cache()
	SonicBlast.warm_up()
	# Pre-poblar pool de SonicBlast — warm_up() debe correr primero
	for _i in range(SonicBlast._pool_size):
		var sb = SonicBlast.new()
		add_child(sb)   # hijo directo de main para que no se mueva
		var ring = MeshInstance3D.new(); ring.name = "Ring"
		ring.mesh = SonicBlast._ring_mesh
		ring.material_override = SonicBlast._ring_mat_cyan
		ring.rotation_degrees.x = 90.0
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sb.add_child(ring)
		sb.visible = false
		SonicBlast._pool.push_back(sb)
	PeluEffectsClass.warm_up()
	GoreEffect.warm_up()
	DogBase.warm_up_hp_bar()
	MeshFactory3D.warm_up_enemies()
	EnemySword.warm_up()
	_warm_up_floor_sign()
	# Forzar compilación de shaders en el primer frame (elimina el tirón al disparar)
	_warm_up_bullet_shaders()

	var vig = get_node_or_null("PS2PostProcess/VignetteRect") as TextureRect
	if vig:
		vig.texture = PS2Materials.get_texture("ps2_vignette")

	_room_props = Node3D.new()
	_room_props.name = "RoomProps"
	add_child(_room_props)

	_setup_dungeon_hud()

	if is_instance_valid(player):
		Main.player_ref = player
		player.set_bullets_node(bullets_container)
		player.hp_changed.connect(_on_player_hp_changed)
		player.hp_precise_changed.connect(_on_player_hp_precise_changed)
		player.player_died.connect(_on_player_died)
		player.weapon_changed.connect(_on_player_weapon_changed)
		player.pelu_state_changed.connect(_on_pelu_state_changed)
		player.cat_laser_charge_changed.connect(_on_cat_laser_charge_changed)
		player.negro_state_changed.connect(_on_negro_state_changed)
		player.warm_up_invuln_overlay()
		_on_player_hp_changed(player.current_hp, player.max_hp)
		_on_player_hp_precise_changed(player.hp_exact, player.max_hp)
		_on_player_weapon_changed(player.current_weapon, player.unlocked_weapons)
		if player.character_id == "pelu":
			_on_pelu_state_changed(0, Player.PELU_CHARGE_MAX, false, 0.0)

	if controls_label:
		controls_label.text = "WASD: Mover | Click: Atacar | Espacio: Dash | Click Der/F: Especial | Shift: Bloquear | M: Mapa | Esc: Pausa"

	if is_instance_valid(player):
		_pending_stat_picks = Progression.pending(player.race_id)
	_refresh_progress_hud()

	_generate_dungeon()
	UpgradePanel.reset_run_history()
	_enter_room(Vector2i.ZERO, "")
	# la cinemática tapa la pantalla desde el primer frame
	_intro = preload("res://scripts/intro_cinematic.gd").new()
	add_child(_intro)
	_boot_warmup_and_open()

func _setup_dungeon_hud() -> void:
	var hud = get_node("UI/HUD")

	_minimap = DungeonMinimap.new()
	_minimap.main = self
	_minimap.anchor_left = 1.0
	_minimap.anchor_right = 1.0
	_minimap.anchor_top = 0.0
	_minimap.anchor_bottom = 0.0
	_minimap.offset_left = -178.0
	_minimap.offset_right = -18.0
	_minimap.offset_top = 18.0
	_minimap.offset_bottom = 146.0
	hud.add_child(_minimap)

	# Nivel / experiencia / estadísticas debajo del minimapa
	_level_label = Label.new()
	_level_label.anchor_left = 1.0
	_level_label.anchor_right = 1.0
	_level_label.anchor_top = 0.0
	_level_label.anchor_bottom = 0.0
	_level_label.offset_left = -258.0
	_level_label.offset_right = -18.0
	_level_label.offset_top = 184.0
	_level_label.offset_bottom = 222.0
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_level_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_level_label.add_theme_font_size_override("font_size", 13)
	_level_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.50))
	_level_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	_level_label.add_theme_constant_override("shadow_offset_y", 2)
	hud.add_child(_level_label)

	_weapon_label = Label.new()
	_weapon_label.anchor_left = 0.0
	_weapon_label.anchor_right = 0.0
	_weapon_label.anchor_top = 1.0
	_weapon_label.anchor_bottom = 1.0
	_weapon_label.offset_left = 24.0
	_weapon_label.offset_right = 560.0
	_weapon_label.offset_top = -76.0
	_weapon_label.offset_bottom = -34.0
	_weapon_label.add_theme_color_override("font_color", Color(0.95, 0.86, 0.56))
	_weapon_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	_weapon_label.add_theme_constant_override("shadow_offset_y", 2)
	_weapon_label.add_theme_font_size_override("font_size", 13)
	hud.add_child(_weapon_label)

	if is_instance_valid(player) and player.character_id == "pelu":
		_pelu_charge_label = Label.new()
		_pelu_charge_label.anchor_left = 0.0
		_pelu_charge_label.anchor_right = 0.0
		_pelu_charge_label.anchor_top = 1.0
		_pelu_charge_label.anchor_bottom = 1.0
		_pelu_charge_label.offset_left = 24.0
		_pelu_charge_label.offset_right = 720.0
		_pelu_charge_label.offset_top = -102.0
		_pelu_charge_label.offset_bottom = -80.0
		_pelu_charge_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.86))
		_pelu_charge_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
		_pelu_charge_label.add_theme_constant_override("shadow_offset_y", 2)
		_pelu_charge_label.add_theme_font_size_override("font_size", 13)
		hud.add_child(_pelu_charge_label)
	elif is_instance_valid(player) and player.character_id == "cat":
		_pelu_charge_label = Label.new()  # reusar el slot para el laser del gato
		_pelu_charge_label.anchor_left = 0.0
		_pelu_charge_label.anchor_right = 0.0
		_pelu_charge_label.anchor_top = 1.0
		_pelu_charge_label.anchor_bottom = 1.0
		_pelu_charge_label.offset_left = 24.0
		_pelu_charge_label.offset_right = 720.0
		_pelu_charge_label.offset_top = -102.0
		_pelu_charge_label.offset_bottom = -80.0
		_pelu_charge_label.add_theme_color_override("font_color", Color(0.3, 0.98, 1.0))
		_pelu_charge_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
		_pelu_charge_label.add_theme_constant_override("shadow_offset_y", 2)
		_pelu_charge_label.add_theme_font_size_override("font_size", 13)
		_pelu_charge_label.text = "LASER  0 / 45  •  Impacta 45 enemigos y usa [CLICK DERECHO]"
		hud.add_child(_pelu_charge_label)
	elif is_instance_valid(player) and player.character_id == "negro":
		_pelu_charge_label = Label.new()
		_pelu_charge_label.anchor_left = 0.0; _pelu_charge_label.anchor_right = 0.0
		_pelu_charge_label.anchor_top = 1.0; _pelu_charge_label.anchor_bottom = 1.0
		_pelu_charge_label.offset_left = 24.0; _pelu_charge_label.offset_right = 720.0
		_pelu_charge_label.offset_top = -102.0; _pelu_charge_label.offset_bottom = -80.0
		_pelu_charge_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45))
		_pelu_charge_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
		_pelu_charge_label.add_theme_constant_override("shadow_offset_y", 2)
		_pelu_charge_label.add_theme_font_size_override("font_size", 13)
		_pelu_charge_label.text = "HAKAI  0 / 50  •  Golpea 50 veces y usa [CLICK DERECHO]"
		hud.add_child(_pelu_charge_label)
	# Retrato + barra del especial (reemplaza el texto viejo de carga)
	if _pelu_charge_label:
		_pelu_charge_label.visible = false
	var ult_hud = preload("res://scripts/ult_hud.gd").new()
	ult_hud.player = player
	hud.add_child(ult_hud)
	var game_hud = preload("res://scripts/game_hud.gd").new()
	game_hud.main = self
	game_hud.ready.connect(func():
		ult_hud.offset_top = -120.0
		ult_hud.offset_bottom = -20.0)
	hud.add_child.call_deferred(game_hud)

	_room_fade = ColorRect.new()
	_room_fade.color = Color(0.02, 0.015, 0.03, 0.0)
	_room_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_room_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_node("UI").add_child(_room_fade)

	# Iris de transición — círculo que se abre/cierra como una cámara
	_iris_overlay = _IrisOverlay.new()
	_iris_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_iris_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_node("UI").add_child(_iris_overlay)
	# Arranca cerrado; _boot_warmup_and_open() lo abre cuando termina el precalentado
	_iris_radius = 0.0

	# Prompt de interacción flotante
	_interact_prompt = Label.new()
	_interact_prompt.add_theme_font_size_override("font_size", 15)
	_interact_prompt.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))
	_interact_prompt.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	_interact_prompt.add_theme_constant_override("shadow_offset_x", 1)
	_interact_prompt.add_theme_constant_override("shadow_offset_y", 2)
	_interact_prompt.text = "[E] Interactuar"
	_interact_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interact_prompt.custom_minimum_size = Vector2(160, 24)
	_interact_prompt.visible = false
	get_node("UI/HUD").add_child(_interact_prompt)

	# Pre-crear CanvasLayer de cartas para evitar spike al primer uso
	_card_layer = CanvasLayer.new()
	_card_layer.name = "CardAnimLayer"
	_card_layer.layer = 50
	_card_layer.visible = false
	add_child(_card_layer)
	var card_bg_pre = ColorRect.new()
	card_bg_pre.name = "CardBG"
	card_bg_pre.color = Color(0.0, 0.0, 0.0, 0.0)
	card_bg_pre.set_anchors_preset(Control.PRESET_FULL_RECT)
	card_bg_pre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_layer.add_child(card_bg_pre)

func _on_player_hp_precise_changed(exact_hp: float, maximum: int) -> void:
	if is_instance_valid(player) and (player.character_id == "pelu" or player.character_id == "negro"):
		hp_label.text = "VIDA %s: %.1f / %d" % [player.character_id.to_upper(), exact_hp, maximum]
		hp_bar.value = exact_hp
func _on_pelu_state_changed(charge: int, max_charge: int, is_sleeping: bool, sleep_left: float) -> void:
	if not _pelu_charge_label:
		return
	if is_sleeping:
		_pelu_charge_label.text = "Zzz... SIESTA %.1fs — Absorbiendo básicos (+0.1 vida c/u)" % sleep_left
	elif charge >= max_charge:
		_pelu_charge_label.text = "✦ ¡CARGA COMPLETA! [CLICK DERECHO]: SIESTA + MORDIDAZO ENORME ✦"
	else:
		_pelu_charge_label.text = "ACERTADOS %d / %d  •  Cada 3º básico: mordida fuerte + onda" % [charge, max_charge]

func _on_cat_laser_charge_changed(charge: int, max_charge: int, is_active: bool) -> void:
	if not _pelu_charge_label: return
	if is_active:
		_pelu_charge_label.add_theme_color_override("font_color", Color(0.1, 1.0, 1.0))
		_pelu_charge_label.text = "⚡ LASER ACTIVO — 3 segundos de destrucción ⚡"
	elif charge >= max_charge:
		_pelu_charge_label.add_theme_color_override("font_color", Color(0.1, 1.0, 1.0))
		_pelu_charge_label.text = "⚡ ¡LASER CARGADO! [CLICK DERECHO]: RAYO DESDE LA GUITARRA ⚡"
	else:
		_pelu_charge_label.add_theme_color_override("font_color", Color(0.3, 0.98, 1.0))
		_pelu_charge_label.text = "LASER  %d / %d  •  Impacta 45 enemigos y usa [CLICK DERECHO]" % [charge, max_charge]

func _on_negro_state_changed(charge: int, max_charge: int, is_active: bool) -> void:
	if not _pelu_charge_label: return
	if is_active:
		_pelu_charge_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45))
		_pelu_charge_label.text = "☄ HAKAI ACTIVO — 2 segundos de destrucción total ☄"
	elif charge >= max_charge:
		_pelu_charge_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45))
		_pelu_charge_label.text = "☄ ¡HAKAI CARGADO! [CLICK DERECHO]: RAYO VERDE DEVASTADOR ☄"
	else:
		_pelu_charge_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45))
		_pelu_charge_label.text = "HAKAI  %d / %d  •  Golpea 50 veces y usa [CLICK DERECHO]" % [charge, max_charge]

func _on_player_weapon_changed(weapon_id: String, unlocked: Array) -> void:
	if not _weapon_label: return
	var class_header := "%s  NIVEL %d" % [
		CharacterProfile.display_class_name(player.weapon_class_id).to_upper(), player.weapon_level
	] if is_instance_valid(player) else "ARMA"
	if is_instance_valid(player) and player.character_id == "pelu":
		_weapon_label.text = "%s  •  45 ACERTADOS + [CLICK DERECHO] = MORDIDAZO ENORME" % class_header
		return
	if is_instance_valid(player) and player.character_id == "mago":
		_weapon_label.text = "%s  •  Grimorio: dibuja y combina runas" % class_header
		return
	if is_instance_valid(player) and player.character_id == "negro":
		_weapon_label.text = "%s  •  Cada 3er golpe: ONDA MEDIA LUNA  •  50 hits + [CLICK DERECHO] = HAKAI" % class_header
		return
	var def = Player.WEAPON_DEFS.get(weapon_id, {"name": weapon_id})
	var slots: Array[String] = []
	for i in range(Player.WEAPON_ORDER.size()):
		var wid = Player.WEAPON_ORDER[i]
		if wid in unlocked:
			var mark = "►" if wid == weapon_id else ""
			var short_name = "Cañón" if is_instance_valid(player) and player.weapon_class_id == "cannon" else Player.WEAPON_DEFS[wid]["name"]
			slots.append("[%d]%s %s" % [i + 1, mark, short_name])
	var weapon_name := "CAÑÓN" if is_instance_valid(player) and player.weapon_class_id == "cannon" else str(def["name"]).to_upper()
	_weapon_label.text = "%s  •  %s    %s    [Q] Cambiar" % [class_header, weapon_name, "  ".join(slots)]

# ==============================================================================
# GENERADOR PROCEDURAL ESTILO BINDING OF ISAAC (~15 CUARTOS + COFRE ÚNICO)
# ==============================================================================
const COMBAT_NAMES = [
	"JARDÍN DE HUESOS", "CRIPTA DEL ASEDIO", "PATIO DE CENIZA", "ATRIO NIGROMANTE",
	"FOSA DE LOS CANES", "CLAUSTRO SANGRIENTO", "OSARIO OLVIDADO", "NAVE DE LAMENTO",
	"PASILLO DEL VERDUGO", "SEPULCRO DE HIERRO", "ANTESALA DEL JUICIO", "GALERÍA PROFANA"
]

func _generate_dungeon() -> void:
	var best_rooms: Dictionary = {}
	var best_dist_map: Dictionary = {}
	var best_max_dist: int = 0

	for _attempt in range(30):
		var cand: Dictionary = {}
		cand[Vector2i.ZERO] = true
		var frontier: Array[Vector2i] = [Vector2i.ZERO]
		var target_count: int = 15

		while cand.size() < target_count and frontier.size() > 0:
			var base_c: Vector2i = frontier[randi() % frontier.size()]
			var dirs = DIR_VEC.values()
			dirs.shuffle()
			var added = false
			for dv in dirs:
				var nc: Vector2i = base_c + dv
				if nc.x < 0 or cand.has(nc):
					continue
				# Contar vecinos ya ocupados para evitar bloques compactos y forzar ramas estilo Isaac
				var n_count = 0
				for dv2 in DIR_VEC.values():
					if cand.has(nc + dv2):
						n_count += 1
				if n_count == 1 or (n_count == 2 and randf() < 0.14):
					cand[nc] = true
					frontier.append(nc)
					added = true
					break
			if not added and frontier.size() > 1 and randf() < 0.4:
				frontier.erase(base_c)

		# Calcular distancias BFS desde (0, 0)
		var dist_map: Dictionary = {Vector2i.ZERO: 0}
		var queue: Array[Vector2i] = [Vector2i.ZERO]
		var q_idx = 0
		var max_d = 0
		while q_idx < queue.size():
			var cur = queue[q_idx]; q_idx += 1
			var cd = int(dist_map[cur])
			for dv in DIR_VEC.values():
				var nb = cur + dv
				if cand.has(nb) and not dist_map.has(nb):
					dist_map[nb] = cd + 1
					max_d = maxi(max_d, cd + 1)
					queue.append(nb)

		if cand.size() >= 13 and max_d > best_max_dist:
			best_max_dist = max_d
			best_rooms = cand
			best_dist_map = dist_map
		if cand.size() >= 14 and max_d >= 5:
			break

	rooms.clear()
	var dead_ends: Array[Vector2i] = []
	var all_non_start: Array[Vector2i] = []
	for c in best_rooms.keys():
		if c == Vector2i.ZERO:
			continue
		all_non_start.append(c)
		var deg = 0
		for dv in DIR_VEC.values():
			if best_rooms.has(c + dv):
				deg += 1
		if deg == 1:
			dead_ends.append(c)

	# Ordenar por distancia descendente para elegir el Jefe lo más lejos posible
	all_non_start.sort_custom(func(a, b): return int(best_dist_map[a]) > int(best_dist_map[b]))
	dead_ends.sort_custom(func(a, b): return int(best_dist_map[a]) > int(best_dist_map[b]))

	var boss_coord: Vector2i = dead_ends[0] if dead_ends.size() > 0 else all_non_start[0]

	# Elegir 1 única sala del Cofre (Treasure) con 1 sola arma por partida
	var treasure_coord: Vector2i = Vector2i(999, 999)
	for de in dead_ends:
		if de != boss_coord:
			treasure_coord = de
			break
	if treasure_coord == Vector2i(999, 999):
		for c in all_non_start:
			if c != boss_coord and int(best_dist_map[c]) >= 2:
				treasure_coord = c
				break
	if treasure_coord == Vector2i(999, 999) and all_non_start.size() > 1:
		treasure_coord = all_non_start[1]

	# Elegir 1-2 Altares de Reliquias
	var shrine_coords: Array[Vector2i] = []
	for de in dead_ends:
		if de != boss_coord and de != treasure_coord and shrine_coords.size() < 2:
			shrine_coords.append(de)
	if shrine_coords.is_empty():
		for c in all_non_start:
			if c != boss_coord and c != treasure_coord and int(best_dist_map[c]) >= 2:
				shrine_coords.append(c)
				break

	var combat_names = COMBAT_NAMES.duplicate()
	combat_names.shuffle()
	var name_idx = 0

	for c in best_rooms.keys():
		var dist = int(best_dist_map[c])
		var rtype = "combat"
		var rname = ""
		var rlayout = randi() % 4
		var rdiff = clampi(dist, 1, 5)
		if c == Vector2i.ZERO:
			rtype = "start"
			rname = "BOCA DE LA MAZMORRA"
			rlayout = 0
			rdiff = 0
		elif c == boss_coord:
			rtype = "boss"
			rname = "SANTUARIO DE The Ar-CANgel"
			rlayout = 0
			rdiff = 5
		elif c == treasure_coord:
			rtype = "treasure"
			rname = "CÁMARA DEL COFRE"
			rlayout = 0
			rdiff = 0
		elif c in shrine_coords:
			rtype = "shrine"
			rname = "ALTAR DE RELIQUIAS"
			rlayout = 0
			rdiff = 0
		else:
			rname = combat_names[name_idx % combat_names.size()]
			name_idx += 1

		var world_coord: Vector2i = c + Vector2i(2, 0)
		rooms[world_coord] = {
			"coord": world_coord,
			"type": rtype,
			"diff": rdiff,
			"layout": rlayout,
			"name": rname,
			"cleared": (rtype == "start" or rtype == "treasure" or rtype == "shrine"),
			"visited": false,
			"has_relic": (rtype == "shrine"),
			"reward_taken": false,
		}
	rooms[Vector2i(0, 0)] = {
		"coord": Vector2i(0, 0), "type": "outskirts", "diff": 0, "layout": 0,
		"name": "AFUERAS DEL PUEBLO", "cleared": true, "visited": false,
		"has_relic": false, "reward_taken": true,
	}
	rooms[Vector2i(1, 0)] = {
		"coord": Vector2i(1, 0), "type": "village", "diff": 0, "layout": 0,
		"name": "PUEBLO SUBTERRÁNEO", "cleared": true, "visited": false,
		"has_relic": false, "reward_taken": true,
	}
	_add_secret_rooms()

# Habitaciones secretas: cuelgan de una sala normal, tras una pared agrietada
func _add_secret_rooms() -> void:
	var parents: Array = rooms.keys()
	parents.shuffle()
	var made := 0
	for parent in parents:
		if made >= 2: break
		if not rooms[parent]["type"] in ["start", "combat"]: continue
		for dir in ["N", "W", "E"]:
			var c: Vector2i = parent + DIR_VEC[dir]
			if rooms.has(c): continue
			rooms[c] = {
				"coord": c, "type": "secret", "diff": 0, "layout": 0, "name": "HABITACIÓN SECRETA",
				"cleared": true, "visited": false, "has_relic": true, "reward_taken": false,
				"hidden": true, "parent": parent,
			}
			made += 1
			break

func _get_room_connections(coord: Vector2i) -> Dictionary:
	var conns: Dictionary = {}
	for dir in DIR_VEC.keys():
		var nc = coord + DIR_VEC[dir]
		if not rooms.has(nc):
			continue
		var here: Dictionary = rooms[coord]
		var there: Dictionary = rooms[nc]
		if here["type"] == "secret" and nc != here["parent"]:
			continue
		if there["type"] == "secret":
			if there["parent"] != coord:
				continue
			conns[dir] = "cracked" if there["hidden"] else "shrine"
			continue
		conns[dir] = there["type"]
	return conns

# Botón OPCIONES en la pausa, justo debajo de "continuar"
func _boton_opciones() -> void:
	var b := btn_resume.duplicate(0) as Button
	b.name = "BtnOpciones"
	b.text = "OPCIONES"
	b.pressed.connect(Ajustes.alternar)
	btn_resume.add_sibling(b)

# Cada caja, TNT, jarrón o pincho queda con una malla por material (antes: una por tabla)
func _juntar_obstaculos() -> void:
	var perf = preload("res://scripts/perf.gd")
	for node in _obstacle_nodes:
		if is_instance_valid(node) and not node.is_queued_for_deletion():
			perf.merge(node, [node.get_meta("danger")] if node.has_meta("danger") else [])

# Jarrones de la sala (los rotos no vuelven)
func _spawn_jars(room: Dictionary) -> void:
	if room["type"] in ["boss", "outskirts", "village"]: return
	if not room.has("jars"):
		var spots: Array = [Vector3(-15.5, 0, -8.5), Vector3(15.5, 0, -8.5), Vector3(-15.5, 0, 7.5), Vector3(15.5, 0, 7.5), Vector3(-7.5, 0, -10.0), Vector3(7.5, 0, -10.0)]
		spots.shuffle()
		var amount := 3 if room["type"] == "secret" else (2 if room["type"] == "start" else randi_range(1, 2))
		room["jars"] = spots.slice(0, amount)
	for pos in room["jars"]:
		var root = Node3D.new()
		root.position = pos
		root.scale = Vector3.ONE * 1.35
		add_to_group("box_manager")
		_room_props.add_child(root)
		_obstacle_nodes.append(root)
		preload("res://scripts/bombs.gd").build_jar(root)
		root.set_meta("obs_type", "box")
		root.set_meta("hp", 1)
		root.set_meta("jar", pos)

func throw_bomb(from: Vector3, to: Vector3) -> void:
	preload("res://scripts/bombs.gd").toss(_room_props, from, to, self)

func bomb_explode(pos: Vector3) -> void:
	const R := 3.4
	for e in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(e) and e.has_method("take_damage") and Vector2(e.global_position.x - pos.x, e.global_position.z - pos.z).length() < R:
			e.take_damage(10)
	for node in _obstacle_nodes.duplicate():
		if not is_instance_valid(node) or node.is_queued_for_deletion(): continue
		if Vector2(node.global_position.x - pos.x, node.global_position.z - pos.z).length() > R: continue
		var kind = node.get_meta("obs_type", "")
		if kind == "box":
			node.set_meta("hp", 1)
			node.set_meta("last_hit_time", -1.0)
			_hit_box_obstacle(node)
		elif kind == "tnt":
			_light_tnt(node)
	for i in 14:
		var bit = MeshInstance3D.new()
		var bm = BoxMesh.new(); bm.size = Vector3.ONE * randf_range(0.2, 0.55)
		bit.mesh = bm
		bit.material_override = PS2Materials.make_unshaded(Color(1.0, 0.75, 0.2) if i % 3 == 0 else (Color(1.0, 0.35, 0.08) if i % 3 == 1 else Color(0.2, 0.18, 0.22)))
		_room_props.add_child(bit)
		bit.global_position = pos + Vector3(0, 0.5, 0)
		var a := i * TAU / 14.0
		var tw = bit.create_tween().set_parallel(true)
		tw.tween_property(bit, "global_position", pos + Vector3(cos(a) * R * 0.85, randf_range(0.2, 2.0), sin(a) * R * 0.85), 0.35).set_ease(Tween.EASE_OUT)
		tw.tween_property(bit, "scale", Vector3.ONE * 0.05, 0.35)
		tw.chain().tween_callback(bit.queue_free)
	SoundManager.play_gib_explosion()
	_open_secret(pos)

func _open_secret(pos: Vector3) -> void:
	var walls := {"N": Vector3(0, 0, -Arena.HALF_Z), "W": Vector3(-Arena.HALF_X, 0, 0), "E": Vector3(Arena.HALF_X, 0, 0)}
	for dir in walls:
		var c: Vector2i = current_coord + DIR_VEC[dir]
		if not rooms.has(c) or not rooms[c].get("hidden", false) or rooms[c]["parent"] != current_coord: continue
		if Vector2(pos.x - walls[dir].x, pos.z - walls[dir].z).length() > 4.5: continue
		rooms[c]["hidden"] = false
		arena.set_doors(_get_room_connections(current_coord), not rooms[current_coord]["cleared"], _get_remaining_combat_rooms() > 0)
		if _minimap:
			_minimap.update_map(rooms, current_coord)
		_show_banner("✦ ¡HABITACIÓN SECRETA! ✦", Color(0.6, 1.0, 0.7))
		SoundManager.play_upgrade()

func _spawn_box_drop(node: Node3D) -> void:
	var room: Dictionary = rooms[current_coord]
	room["jars"].erase(node.get_meta("jar"))
	preload("res://scripts/bombs.gd").drop(_room_props, node.global_position, self)


func _get_remaining_combat_rooms() -> int:
	var rem = 0
	for r in rooms.values():
		if r["type"] == "combat" and not r["cleared"]:
			rem += 1
	return rem

func _get_cleared_combat_rooms() -> int:
	var cleared = 0
	for r in rooms.values():
		if r["type"] == "combat" and r["cleared"]:
			cleared += 1
	return cleared

func _build_entry_zone(zone_type: String) -> void:
	var floor := MeshInstance3D.new()
	floor.name = "EntryZoneFloor"
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(Arena.HALF_X * 2.0, Arena.HALF_Z * 2.0)
	floor.mesh = floor_mesh
	floor.position.y = 0.018
	floor.material_override = PS2Materials.get_mat("dead_grass" if zone_type == "outskirts" else "limbo_marble")
	floor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_room_props.add_child(floor)

	var path := MeshInstance3D.new()
	path.name = "EntryPath"
	var path_mesh := PlaneMesh.new()
	path_mesh.size = Vector2(48.0, 8.0)
	path.mesh = path_mesh
	path.position.y = 0.026
	path.material_override = PS2Materials.get_mat("cobble" if zone_type == "outskirts" else "stone_wall")
	path.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_room_props.add_child(path)

	if zone_type == "outskirts":
		var bark := PS2Materials.get_mat("bark")
		var leaves := PS2Materials.get_mat("dead_grass")
		for x in [-24.0, -16.0, -8.0, 8.0, 16.0, 24.0]:
			for side in [-1.0, 1.0]:
				var z: float = side * 14.0
				MeshFactory3D.add_cyl(_room_props, 0.20, 0.30, 2.8, Vector3(x, 1.4, z), bark, 5)
				for layer in 3:
					MeshFactory3D.add_box(_room_props, Vector3(2.2 - layer * 0.38, 1.1, 2.2 - layer * 0.38),
						Vector3(x, 2.7 + layer * 0.72, z), leaves, Vector3.ZERO, "OutskirtsTreeCanopy")
		MeshFactory3D.add_box(_room_props, Vector3(0.20, 2.8, 0.20), Vector3(24.0, 1.4, -5.3),
			bark, Vector3.ZERO, "VillageSignPost")
		MeshFactory3D.add_box(_room_props, Vector3(2.4, 0.8, 0.16), Vector3(24.0, 2.3, -5.3),
			PS2Materials.get_mat("wood_sign"), Vector3(0, 0, -4), "VillageSign")
	else:
		var stone := PS2Materials.get_mat("stone_wall")
		var wood := PS2Materials.get_mat("bark")
		var roof := PS2Materials.get_mat("rust_iron")
		for x in [-20.0, 20.0]:
			for z in [-12.0, 12.0]:
				MeshFactory3D.add_box(_room_props, Vector3(6.0, 3.4, 5.2), Vector3(x, 1.7, z),
					stone, Vector3.ZERO, "UndergroundHouse")
				MeshFactory3D.add_box(_room_props, Vector3(6.8, 0.65, 6.0), Vector3(x, 3.65, z),
					roof, Vector3(0, 0, -6), "UndergroundHouseRoof")
				MeshFactory3D.add_box(_room_props, Vector3(1.0, 1.9, 0.16),
					Vector3(x, 0.95, z + (2.68 if z < 0.0 else -2.68)), wood, Vector3.ZERO, "HouseDoor")
		var iron := PS2Materials.get_mat("iron")
		for x in [-6.0, 6.0]:
			for z in [-5.0, 5.0]:
				MeshFactory3D.add_cyl(_room_props, 0.12, 0.16, 2.4, Vector3(x, 1.2, z), iron, 6)
				MeshFactory3D.add_box(_room_props, Vector3(0.35, 0.45, 0.35), Vector3(x, 2.55, z),
					PS2Materials.get_mat("flame"), Vector3.ZERO, "VillageLantern")
		MeshFactory3D.add_box(_room_props, Vector3(0.20, 3.4, 0.20), Vector3(25.0, 1.7, 0.0),
			wood, Vector3.ZERO, "DungeonSignPost")
		MeshFactory3D.add_box(_room_props, Vector3(2.8, 0.8, 0.16), Vector3(24.8, 2.7, 0.0),
			PS2Materials.get_mat("wood_sign"), Vector3(0, 0, 4), "DungeonSign")

func _enter_room(coord: Vector2i, from_dir: String) -> void:
	if not rooms.has(coord):
		return
	current_coord = coord
	var room = rooms[coord]
	room["visited"] = true
	_door_grace_timer = 0.55

	# Recoger la experiencia que quedara flotando antes de cambiar de sala
	_flush_exp_orbs()
	# Limpiar entidades previas (solo existe la sala actual)
	for e in enemies_container.get_children(): e.queue_free()
	for b in bullets_container.get_children(): b.queue_free()
	for p in _room_props.get_children(): p.queue_free()
	_active_pedestals.clear()

	var layout: int = room["layout"]
	if room["type"] == "combat":
		layout = [0, 1, 0, 2, 3, 4, 0, 5][posmod(hash(Vector3i(coord.x, coord.y, _deco_seed)), 8)]
	# La catedral del Limbo solo se renderiza en la sala del jefe
	if room["type"] != "boss":
		arena.exit_limbo_mode()
	arena.set_room_layout(layout)
	if room["type"] not in ["boss", "outskirts", "village"]:
		var theme := posmod(coord.x * 2 + coord.y * 3 + _deco_seed, RoomDeco.THEMES)
		RoomDeco.build(_room_props, hash(Vector3i(coord.x, coord.y, _deco_seed)), theme)

	# Posicionar jugador frente a la puerta de entrada
	if is_instance_valid(player):
		var sp = Vector3.ZERO
		match from_dir:
			"N": sp = Vector3(0, 0, -(Arena.HALF_Z - 2.6))
			"S": sp = Vector3(0, 0, (Arena.HALF_Z - 2.6))
			"W": sp = Vector3(-(Arena.HALF_X - 2.6), 0, 0)
			"E": sp = Vector3((Arena.HALF_X - 2.6), 0, 0)
		player.global_position = sp
		if is_instance_valid(player.camera):
			player.snap_camera()

	var conns = _get_room_connections(coord)
	wave_label.text = room["name"]
	if _minimap:
		_minimap.update_map(rooms, current_coord)

	var boss_locked = _get_remaining_combat_rooms() > 0

	var rtype_str := str(room["type"])
	if rtype_str in ["outskirts", "village"]:
		_build_entry_zone(rtype_str)
	else:
		RoomAmbience.build(_room_props, arena, coord, rtype_str)
		var cave_script = preload("res://scripts/cave_decor.gd")
		cave_script.build(_room_props, arena, coord, rtype_str)
		if rtype_str != "boss" and cave_script.is_open(coord, rtype_str):
			var sky = preload("res://scripts/start_sky.gd").new()
			sky.show_beam = (rtype_str == "start")
			_room_props.add_child(sky)
		_spawn_room_obstacles(room)
	_spawn_jars(room)
	_juntar_obstaculos()

	match room["type"]:
		"outskirts":
			arena.set_doors(conns, false, false)
			enemies_left_label.text = "Cruza el camino hacia la entrada del pueblo"
			_show_banner("— AFUERAS DEL PUEBLO —\nSigue el camino hacia el este", Color(0.82, 0.88, 0.58))
		"village":
			arena.set_doors(conns, false, false)
			enemies_left_label.text = "El túnel del este conduce a la mazmorra"
			_show_banner("— PUEBLO SUBTERRÁNEO —\nBusca el túnel de la mazmorra", Color(0.58, 0.82, 0.92))
		"secret":
			arena.set_doors(conns, false, boss_locked)
			enemies_left_label.text = "Secreto descubierto"
			_show_banner("✦ %s ✦" % room["name"], Color(0.6, 1.0, 0.7))
			if not room["reward_taken"]:
				_spawn_relic_pedestal(Vector3.ZERO)
		"start":
			arena.set_doors(conns, false, boss_locked)
			enemies_left_label.text = "Cuartos restantes para el Jefe: %d" % _get_remaining_combat_rooms() if boss_locked else "¡Santuario del Jefe DESBLOQUEADO!"
			_show_banner("— %s —\nCruza una puerta para avanzar" % room["name"], Color(0.95, 0.84, 0.45))

		"treasure":
			arena.set_doors(conns, false, boss_locked)
			_spawn_treasure_chest(Vector3(0, 0, -2.0), room["reward_taken"])
			if not room["reward_taken"]:
				enemies_left_label.text = "Cofre Único (Camina hacia el núcleo)"
				_show_banner("✦ %s ✦\nNúcleo de mejora de clase" % room["name"], Color(0.86, 0.42, 1.0))
				_spawn_class_upgrade_pedestal(Vector3(0, 0, 0.4))
			else:
				enemies_left_label.text = "Cofre saqueado"

		"shrine":
			arena.set_doors(conns, false, boss_locked)
			enemies_left_label.text = "Altar de Reliquias" if not room["reward_taken"] else "Altar consagrado"
			_show_banner("✦ %s ✦" % room["name"], Color(1.0, 0.84, 0.30))
			if room.get("has_relic", false) and not room["reward_taken"]:
				_spawn_relic_pedestal(Vector3.ZERO)

		"combat":
			if room["cleared"]:
				arena.set_doors(conns, false, boss_locked)
				enemies_left_label.text = "Cuarto purgado (Faltan %d cuartos)" % _get_remaining_combat_rooms() if boss_locked else "¡Santuario del Jefe DESBLOQUEADO!"
				if room.get("has_relic", false) and not room["reward_taken"]:
					_spawn_relic_pedestal(Vector3(0, 0, -2.5))
			else:
				arena.set_doors(conns, true, boss_locked)
				_spawn_room_enemies(int(room["diff"]))
				_show_banner("— %s —" % room["name"], Color(0.95, 0.38, 0.42))

		"boss":
			arena.set_doors(conns, true, boss_locked)
			if not is_boss_wave:
				_start_boss_wave()

func _spawn_room_enemies(diff: int) -> void:
	var pool: Array[PackedScene] = [enemy_archer_scene, enemy_sword_scene]
	if diff >= 1: pool.append(enemy_bomber_scene)
	if diff >= 2: pool.append(enemy_charger_scene)
	if diff >= 3: pool.append(enemy_mage_scene)

	var cleared_combat = _get_cleared_combat_rooms()
	var hp_bonus = cleared_combat * 2 + maxi(0, diff - 1)
	var spd_mult = 1.0 + cleared_combat * 0.03 + (diff - 1) * 0.02

	var count = 3 + diff
	enemies_left_label.text = "Enemigos restantes: %d (Nivel +%d)" % [count, cleared_combat + 1]
	_enemies_pending_spawn = count

	# Spawn diferido: 1 enemigo por frame para evitar spike de CPU
	_spawn_enemies_deferred(pool, count, hp_bonus, spd_mult, diff, cleared_combat, 0)

func _spawn_enemies_deferred(pool: Array, count: int, hp_bonus: int, spd_mult: float, diff: int, cleared: int, idx: int) -> void:
	if idx >= count or not is_instance_valid(enemies_container):
		return
	var sc: PackedScene = pool[randi() % pool.size()]
	var enemy = sc.instantiate() as DogBase
	var spawn_pos = Vector3.ZERO
	for _a in range(40):
		# toda la sala grande, sin caer dentro de pilares, muros o estatuas
		var cand = Vector3(randf_range(-26.0, 26.0), 0.0, randf_range(-15.0, 15.0))
		if RoomAmbience.blocked(arena, cand, 1.0):
			continue
		if not is_instance_valid(player) or (cand.distance_to(player.global_position) > 7.0 and cand.distance_to(player.global_position) < 26.0):
			spawn_pos = cand
			break
	enemy.set_meta("bullets_node", bullets_container)
	enemy.died.connect(_on_enemy_died)
	enemies_container.add_child(enemy)
	enemy.global_position = spawn_pos
	enemy.apply_wave_scaling(hp_bonus, spd_mult)
	if (diff >= 4 or cleared >= 6) and idx == 0:
		enemy.make_elite()
	# Siguiente enemigo al próximo frame
	if idx + 1 < count:
		call_deferred("_spawn_enemies_deferred", pool, count, hp_bonus, spd_mult, diff, cleared, idx + 1)
	else:
		_enemies_pending_spawn = 0   # todos spawneados

func _spawn_treasure_chest(pos: Vector3, is_opened: bool) -> void:
	var chest = Node3D.new()
	chest.position = pos
	_room_props.add_child(chest)
	var wood_mat = PS2Materials.get_mat("wood_sign")
	var gold_mat = PS2Materials.get_mat("limbo_gold")
	# Base del cofre
	MeshFactory3D.add_box(chest, Vector3(2.2, 1.0, 1.4), Vector3(0, 0.5, 0), wood_mat)
	MeshFactory3D.add_box(chest, Vector3(2.3, 0.16, 1.48), Vector3(0, 0.92, 0), gold_mat)
	MeshFactory3D.add_box(chest, Vector3(0.32, 0.42, 0.14), Vector3(0, 0.72, 0.74), gold_mat)
	# Tapa (abierta hacia atrás o cerrada)
	var lid = Node3D.new()
	lid.position = Vector3(0, 1.0, -0.7)
	lid.rotation.x = -1.15 if is_opened else -0.35
	chest.add_child(lid)
	MeshFactory3D.add_box(lid, Vector3(2.24, 0.45, 1.44), Vector3(0, 0.22, 0.7), wood_mat)
	MeshFactory3D.add_box(lid, Vector3(2.32, 0.14, 1.50), Vector3(0, 0.08, 0.7), gold_mat)

func _spawn_class_upgrade_pedestal(pos: Vector3) -> void:
	var class_info: Dictionary = CharacterProfile.CLASS_INFO.get(player.weapon_class_id, CharacterProfile.CLASS_INFO["guitar"])
	var color: Color = class_info["color"]
	var root := Node3D.new()
	root.position = pos
	_room_props.add_child(root)
	MeshFactory3D.add_cyl(root, 0.85, 1.0, 0.75, Vector3(0, 0.37, 0), PS2Materials.get_mat("stone_pillar"), 8)
	MeshFactory3D.add_cyl(root, 0.92, 0.92, 0.14, Vector3(0, 0.78, 0), PS2Materials.get_mat("limbo_gold"), 8)
	var core_material := PS2Materials.make_unshaded(color, true)
	var core := MeshFactory3D.add_octa(root, 0.58, 1.25, Vector3(0, 1.75, 0), core_material)
	_active_pedestals.append({"kind": "class_upgrade", "node": root, "item": core, "pos": pos})

func _spawn_relic_pedestal(pos: Vector3) -> void:
	var root = Node3D.new(); root.position = pos; _room_props.add_child(root)
	MeshFactory3D.add_cyl(root, 0.95, 1.15, 0.85, Vector3(0, 0.42, 0), PS2Materials.get_mat("stone_pillar"), 8)
	MeshFactory3D.add_cyl(root, 1.02, 1.02, 0.16, Vector3(0, 0.88, 0), PS2Materials.get_mat("limbo_gold"), 8)
	if _ped_gem_mat == null:
		_ped_gem_mat = PS2Materials.make_unshaded(Color(1.0, 0.82, 0.25))
	var gem = MeshFactory3D.add_octa(root, 0.45, 0.9, Vector3(0, 1.75, 0), _ped_gem_mat)
	_active_pedestals.append({"kind": "relic", "id": "relic", "node": root, "item": gem, "pos": pos})

func _transition_to_dir(dir: String) -> void:
	if _is_transitioning_room or is_boss_wave: return
	var next_c = current_coord + DIR_VEC[dir]
	if not rooms.has(next_c): return
	_is_transitioning_room = true
	if is_instance_valid(player): player.is_cinematic_frozen = true

	# Cierra el iris, cambia de cuarto, abre el iris
	_do_iris_close_then(func():
		_enter_room(next_c, OPP_DIR[dir])
		_do_iris_open()
		if is_instance_valid(player) and not is_boss_wave:
			player.is_cinematic_frozen = false
		_is_transitioning_room = false
	)

func _spawn_room_obstacles(room: Dictionary) -> void:
	# Limpiar lista de obstáculos — los nodos ya fueron liberados por _enter_room
	_obstacle_nodes.clear()

	if room["type"] != "combat" or room["cleared"]:
		return

	var rng = RandomNumberGenerator.new()
	rng.seed = hash(str(current_coord))

	var candidates: Array[Vector3] = []
	for _i in range(60):
		var x = rng.randf_range(-26.0, 26.0)
		var z = rng.randf_range(-15.0, 15.0)
		var pos = Vector3(x, 0.0, z)
		if pos.length() < 4.0: continue
		if absf(x) > 23.0 and absf(z) < 3.0: continue
		if absf(z) > 13.0 and absf(x) < 3.0: continue
		if RoomAmbience.blocked(arena, pos, 0.9): continue
		candidates.append(pos)

	for i in range(candidates.size() - 1, 0, -1):
		var j = rng.randi_range(0, i)
		var tmp = candidates[i]; candidates[i] = candidates[j]; candidates[j] = tmp

	var placed = 0
	var max_obs = 4 + int(room.get("diff", 1))   # sala más grande, más objetos

	for pos in candidates:
		if placed >= max_obs: break
		# Separación mínima — usar pos directamente porque los nodos recién spawneados
		# aún no tienen global_position válida
		var too_close = false
		for n in _obstacle_nodes:
			if is_instance_valid(n) and n.position.distance_to(pos) < 2.5:
				too_close = true; break
		if arena.pillar_spots.any(func(p): return p.distance_to(pos) < 2.4): too_close = true
		if too_close: continue

		var roll = rng.randf()
		if roll < 0.35:
			_spawn_tnt(pos)
		elif roll < 0.65:
			_spawn_spikes(pos)
		else:
			_spawn_box(pos)
		placed += 1
	_spawn_traps(candidates, rng)

func _spawn_tnt(pos: Vector3) -> void:
	var root = Node3D.new()
	root.name = "TNT"
	root.position = pos
	_room_props.add_child(root)
	_obstacle_nodes.append(root)

	# Visual: bloque de dinamita con franja, letras, cartuchos y mecha con chispa
	root.scale = Vector3.ONE * 1.5
	var red = PS2Materials.make_flat_mat(Color(0.75, 0.08, 0.07), 0.7)
	var dark = PS2Materials.make_flat_mat(Color(0.35, 0.03, 0.03), 0.8)
	var white = PS2Materials.make_flat_mat(Color(0.92, 0.88, 0.78), 0.9)
	var rope = PS2Materials.make_flat_mat(Color(0.18, 0.14, 0.10), 0.9)

	_add_box_part(root, Vector3(0.56, 0.52, 0.56), Vector3(0, 0.29, 0), red)
	_add_box_part(root, Vector3(0.60, 0.07, 0.60), Vector3(0, 0.04, 0), dark)
	_add_box_part(root, Vector3(0.60, 0.07, 0.60), Vector3(0, 0.53, 0), dark)
	_add_box_part(root, Vector3(0.58, 0.22, 0.58), Vector3(0, 0.29, 0), white)

	# Letras en las 4 caras
	for i in range(4):
		var label = Label3D.new()
		label.text = "TNT"
		label.font_size = 64
		label.pixel_size = 0.003
		label.outline_size = 0   # el borde era del mismo color y costaba un dibujo extra
		label.modulate = Color(0.08, 0.05, 0.05)
		label.outline_modulate = Color(0.08, 0.05, 0.05)
		var ang = i * TAU / 4.0
		label.position = Vector3(sin(ang) * 0.297, 0.29, cos(ang) * 0.297)
		label.rotation.y = ang
		root.add_child(label)

	# Puntas de los cartuchos arriba
	for x in [-0.15, 0.15]:
		for z in [-0.15, 0.15]:
			_add_box_part(root, Vector3(0.17, 0.09, 0.17), Vector3(x, 0.60, z), red)
			_add_box_part(root, Vector3(0.07, 0.02, 0.07), Vector3(x, 0.655, z), white)

	# Mecha doblada
	_add_box_part(root, Vector3(0.05, 0.18, 0.05), Vector3(0, 0.65, 0), rope)
	_add_box_part(root, Vector3(0.12, 0.05, 0.05), Vector3(0.05, 0.75, 0), rope)

	# Chispa que parpadea
	var spark = _add_box_part(root, Vector3(0.09, 0.09, 0.09), Vector3(0.13, 0.76, 0),
		PS2Materials.make_unshaded_unique(Color(1.0, 0.75, 0.15), false))
	var tw = spark.create_tween().set_loops()
	tw.tween_property(spark, "scale", Vector3.ONE * 1.6, 0.12)
	tw.parallel().tween_property(spark, "rotation:y", PI / 2.0, 0.12)
	tw.tween_property(spark, "scale", Vector3.ONE * 0.6, 0.12)
	tw.parallel().tween_property(spark, "rotation:y", 0.0, 0.12)

	# Metadata para identificarlo
	root.set_meta("obs_type", "tnt")
	root.set_meta("exploded", false)

func _spawn_traps(candidates: Array[Vector3], rng: RandomNumberGenerator) -> void:
	var amount := rng.randi_range(0, 3)
	for pos in candidates:
		if amount <= 0: break
		if arena.pillar_spots.any(func(p): return p.distance_to(pos) < 2.8): continue
		if _obstacle_nodes.any(func(n): return n.position.distance_to(pos) < 2.8): continue
		_spawn_trap(pos, rng.randf() < 0.5, rng.randf() * 2.8)
		amount -= 1

# Trampa de piso con ciclo: pinchos que salen o rejilla de fuego
func _spawn_trap(pos: Vector3, fire: bool, offset: float) -> void:
	var root = Node3D.new()
	root.position = pos
	_room_props.add_child(root)
	_obstacle_nodes.append(root)
	var plate = MeshInstance3D.new()
	var pm = BoxMesh.new(); pm.size = Vector3(1.8, 0.05, 1.8)
	plate.mesh = pm
	plate.material_override = PS2Materials.make_flat_mat(Color(0.20, 0.08, 0.06) if fire else Color(0.16, 0.16, 0.20))
	plate.position.y = 0.03
	root.add_child(plate)
	var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cone = CylinderMesh.new()
	cone.top_radius = 0.0; cone.bottom_radius = 0.2 if fire else 0.12; cone.height = 0.9 if fire else 0.55
	cone.radial_segments = 4; cone.rings = 1
	for x in [-0.55, 0.0, 0.55]:
		for z in [-0.55, 0.0, 0.55]:
			st.append_from(cone, 0, Transform3D(Basis(), Vector3(x, cone.height * 0.5, z)))
	var danger = MeshInstance3D.new()
	danger.mesh = st.commit()
	danger.material_override = PS2Materials.make_flat_mat(Color(1.0, 0.45, 0.05), 0.8, 0.0, Color(1.0, 0.4, 0.0), 1.4) if fire else PS2Materials.make_flat_mat(Color(0.7, 0.7, 0.76), 0.5)
	root.add_child(danger)
	root.set_meta("obs_type", "trap")
	root.set_meta("t", offset)
	root.set_meta("danger", danger)

# Flechas de Diamond: devuelve true si el tramo golpeó una caja o TNT
func arrow_hit(from: Vector3, to: Vector3) -> bool:
	for node in _obstacle_nodes.duplicate():
		if not is_instance_valid(node) or node.is_queued_for_deletion(): continue
		var kind = node.get_meta("obs_type", "")
		if kind != "box" and kind != "tnt": continue
		var p: Vector3 = node.global_position
		p.y = from.y
		if Geometry3D.get_closest_point_to_segment(p, from, to).distance_to(p) > 0.8: continue
		if kind == "box":
			_hit_box_obstacle(node)
		elif not node.get_meta("exploded", false):
			node.set_meta("exploded", true)
			_explode_tnt(node)
		return true
	return false

func _spawn_spikes(pos: Vector3) -> void:
	var root = Node3D.new()
	root.name = "Spikes"
	root.position = pos
	_room_props.add_child(root)
	_obstacle_nodes.append(root)

	# 3 pinchos en triángulo
	for i in range(3):
		var ang = i * TAU / 3.0
		var spike_mi = MeshInstance3D.new()
		var pm = PrismMesh.new(); pm.size = Vector3(0.18, 0.40, 0.18)
		spike_mi.mesh = pm
		spike_mi.material_override = PS2Materials.make_flat_mat(Color(0.55, 0.55, 0.60), 0.5)
		spike_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spike_mi.position = Vector3(sin(ang) * 0.25, 0.20, cos(ang) * 0.25)
		root.add_child(spike_mi)

	root.set_meta("obs_type", "spikes")
	root.set_meta("spike_timer", 0.0)

func _spawn_box(pos: Vector3) -> void:
	var root = Node3D.new()
	root.name = "Box"
	root.position = pos
	root.scale = Vector3.ONE * 1.8   # tamaño de la caja
	add_to_group("box_manager")     # para que el player pueda pegarles
	_room_props.add_child(root)
	_obstacle_nodes.append(root)

	var wood = PS2Materials.make_flat_mat(Color(0.55, 0.36, 0.15), 0.85)
	var frame = PS2Materials.make_flat_mat(Color(0.30, 0.17, 0.06), 0.9)
	var center = Vector3(0, 0.25, 0)

	# Centro de la caja (un poco hundido respecto al marco)
	_add_box_part(root, Vector3(0.46, 0.46, 0.46), center, wood)

	# Marco: 12 listones en los bordes
	for a in [-0.215, 0.215]:
		for b in [-0.215, 0.215]:
			_add_box_part(root, Vector3(0.50, 0.07, 0.07), center + Vector3(0, a, b), frame)
			_add_box_part(root, Vector3(0.07, 0.50, 0.07), center + Vector3(a, 0, b), frame)
			_add_box_part(root, Vector3(0.07, 0.07, 0.50), center + Vector3(a, b, 0), frame)

	# Tabla diagonal en las 4 caras laterales
	for side in [-0.235, 0.235]:
		var front = _add_box_part(root, Vector3(0.48, 0.06, 0.02), center + Vector3(0, 0, side), frame)
		front.rotation_degrees.z = 45.0
		var lateral = _add_box_part(root, Vector3(0.02, 0.06, 0.48), center + Vector3(side, 0, 0), frame)
		lateral.rotation_degrees.x = 45.0

	root.set_meta("obs_type", "box")
	root.set_meta("hp", 2)

func _add_box_part(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	parent.add_child(mi)
	return mi

func _process_obstacles(delta: float) -> void:
	if not is_instance_valid(player) or player.current_hp <= 0: return
	var ppos = player.global_position

	# Iterar una copia: los handlers pueden eliminar nodos de la lista.
	for node in _obstacle_nodes.duplicate():
		if not is_instance_valid(node) or node.is_queued_for_deletion(): continue
		var obs_type = node.get_meta("obs_type", "")

		match obs_type:
			"tnt":
				if node.get_meta("exploded", false): continue
				# Explotar si una bala pasa cerca
				if is_instance_valid(bullets_container):
					for b in bullets_container.get_children():
						# Distancia solo en el piso: las balas vuelan a 0.78 de altura
						if b is Bullet and Vector2(b.global_position.x - node.global_position.x, b.global_position.z - node.global_position.z).length() < 0.65:
							node.set_meta("exploded", true)
							_explode_tnt(node)
							break

			"trap":
				var t: float = node.get_meta("t") + delta
				node.set_meta("t", t)
				var phase := fmod(t, 2.8)
				var danger: MeshInstance3D = node.get_meta("danger")
				var active := phase > 1.8
				danger.visible = phase > 1.2   # aviso antes de dañar
				danger.scale.y = 1.0 if active else 0.2
				var off: Vector3 = ppos - node.global_position
				if active and absf(off.x) < 0.9 and absf(off.z) < 0.9 and player.visuals.position.y < 0.3:
					player.take_damage(OBS_SPIKE_DMG)
			"spikes":
				var timer = node.get_meta("spike_timer", 0.0) + delta
				node.set_meta("spike_timer", timer)
				if timer >= OBS_SPIKE_CD:
					node.set_meta("spike_timer", 0.0)
					if ppos.distance_to(node.global_position) < 0.9:
						player.take_damage(OBS_SPIKE_DMG)
						SoundManager.play_hit()

			"box":
				# Las cajas se rompen al recibir balas
				if is_instance_valid(bullets_container):
					for b in bullets_container.get_children():
						if not (b is Bullet) or b.is_enemy or b.is_popping: continue
						if Vector2(b.global_position.x - node.global_position.x, b.global_position.z - node.global_position.z).length() < 0.65:
							_hit_box_obstacle(node)
							if b.pierce_left <= 0:
								b.despawn()
							break

			"food":
				if ppos.distance_to(node.global_position) < 0.9:
					# Siempre recoger, curar solo si no está al máximo
					if player.current_hp < player.max_hp:
						player.current_hp = mini(player.max_hp, player.current_hp + OBS_BOX_HEAL)
						player.hp_changed.emit(player.current_hp, player.max_hp)
						SoundManager.play_upgrade()
					node.queue_free()
					_obstacle_nodes.erase(node)

func _explode_tnt(node: Node3D) -> void:
	var epos = node.global_position

	# Daño al jugador
	if is_instance_valid(player) and player.global_position.distance_to(epos) < OBS_TNT_RADIUS:
		player.take_damage(OBS_TNT_DMG_PLAYER)

	# Daño a enemigos
	for e in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(e) and e.has_method("take_damage"):
			if e.global_position.distance_to(epos) < OBS_TNT_RADIUS:
				e.take_damage(OBS_TNT_DMG_ENEMY)

	# Efecto visual: flash naranja expandiéndose
	var flash = MeshInstance3D.new()
	var sm = SphereMesh.new(); sm.radius = 0.5; sm.height = 1.0
	sm.radial_segments = 8; sm.rings = 4
	flash.mesh = sm
	flash.material_override = PS2Materials.make_unshaded_unique(Color(1.0, 0.55, 0.1, 0.9), true)
	flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_room_props.add_child(flash)
	flash.global_position = epos + Vector3(0, 0.5, 0)
	var tw = flash.create_tween()
	tw.tween_property(flash, "scale", Vector3(OBS_TNT_RADIUS * 2, OBS_TNT_RADIUS * 2, OBS_TNT_RADIUS * 2), 0.22).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(flash.material_override, "albedo_color:a", 0.0, 0.22)
	tw.tween_callback(flash.queue_free)

	SoundManager.play_gib_explosion()
	node.queue_free()
	_obstacle_nodes.erase(node)

# Golpes sin bala (zarpazo, espada, mordida, rayos)
func hit_boxes(origin: Vector3, aim: Vector3, radius: float, min_dot: float, max_side: float = 1000.0) -> void:
	for node in _obstacle_nodes.duplicate():
		if not is_instance_valid(node) or node.is_queued_for_deletion(): continue
		var kind = node.get_meta("obs_type", "")
		if kind != "box" and kind != "tnt": continue
		var to_box = node.global_position - origin
		to_box.y = 0.0
		var dist = to_box.length()
		if dist > radius: continue
		if dist > 0.6:
			if aim.dot(to_box / dist) < min_dot: continue
			if (to_box - aim * aim.dot(to_box)).length() > max_side: continue
		if kind == "tnt":
			_light_tnt(node)
		else:
			_hit_box_obstacle(node)

func _light_tnt(node: Node3D) -> void:
	if node.get_meta("exploded", false): return
	node.set_meta("exploded", true)
	var base = node.scale
	var tw = node.create_tween()
	for i in range(3):
		tw.tween_property(node, "scale", base * 1.25, 0.11)
		tw.tween_property(node, "scale", base, 0.11)
	tw.tween_callback(_explode_tnt.bind(node))

func _hit_box_obstacle(node: Node3D) -> void:
	if not is_instance_valid(node): return
	# Cooldown para evitar hits múltiples en el mismo frame
	var last_hit = node.get_meta("last_hit_time", -1.0)
	if Time.get_ticks_msec() / 1000.0 - last_hit < 0.15: return
	node.set_meta("last_hit_time", Time.get_ticks_msec() / 1000.0)

	var hp = node.get_meta("hp", 2) - 1
	node.set_meta("hp", hp)

	# Shake visual usando la posición base guardada
	var base_pos = node.position
	var tw = node.create_tween()
	tw.tween_property(node, "position", base_pos + Vector3(0.08, 0, 0), 0.04)
	tw.tween_property(node, "position", base_pos, 0.04)

	preload("res://scripts/juice.gd").hit(node, node if hp > 0 else null, hp <= 0)

	# Astillas: pocas por golpe, muchas al romperse
	_spawn_splinters(node.global_position, 12 if hp <= 0 else 3)

	if hp <= 0:
		if node.has_meta("jar"):
			_spawn_box_drop(node)
		elif randf() < OBS_BOX_HEAL_CHANCE:
			_spawn_food(node.global_position)
		SoundManager.play_hit()
		node.queue_free()
		_obstacle_nodes.erase(node)
	else:
		SoundManager.play_hit()

func _spawn_splinters(pos: Vector3, amount: int) -> void:
	var wood = PS2Materials.make_flat_mat(Color(0.55, 0.36, 0.15), 0.85)
	for i in range(amount):
		var start = pos + Vector3(0, 0.3, 0)
		var chip = _add_box_part(_room_props, Vector3(randf_range(0.10, 0.22), 0.04, 0.05), start, wood)
		chip.rotation = Vector3(randf() * TAU, randf() * TAU, randf() * TAU)

		var ang = randf() * TAU
		var dist = randf_range(0.4, 1.2)
		var end = pos + Vector3(cos(ang) * dist, 0.03, sin(ang) * dist)

		# Movimiento horizontal y giro
		var tw = chip.create_tween().set_parallel(true)
		tw.tween_property(chip, "position:x", end.x, 0.45)
		tw.tween_property(chip, "position:z", end.z, 0.45)
		tw.tween_property(chip, "rotation", Vector3(0, randf() * TAU, 0), 0.45)

		# Arco: sube y cae, se queda un ratito y desaparece
		var tw_y = chip.create_tween()
		tw_y.tween_property(chip, "position:y", start.y + randf_range(0.2, 0.7), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw_y.tween_property(chip, "position:y", end.y, 0.27).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw_y.tween_interval(0.6)
		tw_y.tween_property(chip, "scale", Vector3.ZERO, 0.2)
		tw_y.tween_callback(chip.queue_free)

func _spawn_food(pos: Vector3) -> void:
	var root = Node3D.new()
	root.name = "CatFood"
	root.position = pos
	_room_props.add_child(root)

	# Visual: bolita rosa (lata de comida felina)
	var food_mi = MeshInstance3D.new()
	var cm = CylinderMesh.new(); cm.top_radius = 0.15; cm.bottom_radius = 0.15; cm.height = 0.18
	food_mi.mesh = cm
	food_mi.material_override = PS2Materials.make_unshaded_unique(Color(0.95, 0.42, 0.55), false)
	food_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	food_mi.position = Vector3(0, 0.12, 0)
	root.add_child(food_mi)

	# Bob animation
	var tw = root.create_tween().set_loops()
	tw.tween_property(food_mi, "position:y", 0.22, 0.5).set_trans(Tween.TRANS_SINE)
	tw.tween_property(food_mi, "position:y", 0.12, 0.5).set_trans(Tween.TRANS_SINE)

	root.set_meta("obs_type", "food")
	_obstacle_nodes.append(root)

func _process(delta: float) -> void:
	fps_timer += delta

	# Float de cartas en un solo _process (en vez de 3 tweens infinitos)
	if _floating_cards.size() > 0:
		_cards_time += delta
		for i in range(_floating_cards.size() - 1, -1, -1):
			var p = _floating_cards[i]
			if not is_instance_valid(p):
				_floating_cards.remove_at(i)
				continue
			var base_y: float = p.get_meta("float_base_y", p.position.y)
			var phase: float = p.get_meta("float_phase", 0.0)
			p.position.y = base_y + sin(_cards_time * 1.8 + phase) * 7.0
	if fps_timer >= 0.2:
		fps_timer = 0.0
		var fps = Engine.get_frames_per_second()
		fps_label.text = "FPS: %d" % fps
		fps_label.modulate = Color(0.25, 1.0, 0.4) if fps >= 55 else (Color(1.0, 0.85, 0.2) if fps >= 30 else Color(1.0, 0.3, 0.3))

	# Experiencia: orbes que sueltan los enemigos
	if not _exp_orbs.is_empty():
		_process_exp_orbs(delta)

	# Elección de estadística pendiente tras subir de nivel
	if _pending_stat_picks > 0 and _run_ready and not is_paused and not get_tree().paused \
			and not is_game_over and not is_victory and not _card_anim_active \
			and not upgrade_panel.visible and not _is_transitioning_room and not is_boss_wave \
			and is_instance_valid(player) and not player.is_cinematic_frozen:
		_show_stat_choice()

	# Optimización: ocultar lo que queda fuera del FOV de la cámara
	_cull_timer += delta
	if _cull_timer >= 0.1:
		_cull_timer = 0.0
		_update_render_culling()

	if _door_grace_timer > 0.0:
		_door_grace_timer -= delta
	if _boss_door_warn_cd > 0.0:
		_boss_door_warn_cd -= delta

	# Detectar entrada a puertas abiertas estilo Isaac
	if not _is_transitioning_room and not is_boss_wave and _door_grace_timer <= 0.0 and is_instance_valid(player) and not player.is_cinematic_frozen:
		var dir = arena.check_door_trigger(player.global_position)
		if dir != "":
			_transition_to_dir(dir)
		elif _boss_door_warn_cd <= 0.0 and rooms.has(current_coord) and rooms[current_coord]["cleared"]:
			var rem_c = _get_remaining_combat_rooms()
			if rem_c > 0:
				var conns_chk = _get_room_connections(current_coord)
				for d_chk in conns_chk.keys():
					if conns_chk[d_chk] == "boss":
						var near_boss_door = false
						match d_chk:
							"N": near_boss_door = absf(player.global_position.x) < 2.4 and player.global_position.z < -(Arena.HALF_Z - 2.0)
							"S": near_boss_door = absf(player.global_position.x) < 2.4 and player.global_position.z > (Arena.HALF_Z - 2.0)
							"W": near_boss_door = absf(player.global_position.z) < 2.4 and player.global_position.x < -(Arena.HALF_X - 2.0)
							"E": near_boss_door = absf(player.global_position.z) < 2.4 and player.global_position.x > (Arena.HALF_X - 2.0)
						if near_boss_door:
							_boss_door_warn_cd = 2.0
							_show_banner("¡SANTUARIO SELLADO!\nDerrota a los %d cuartos de combate restantes" % rem_c, Color(1.0, 0.35, 0.42))
							break

	# Animar y detectar proximidad de pedestales (pickup con E)
	for i in range(_active_pedestals.size() - 1, -1, -1):
		var ped = _active_pedestals[i]
		var item: Node3D = ped["item"]
		if is_instance_valid(item):
			item.rotation.y += delta * 1.5
			item.position.y = 1.68 + sin(Time.get_ticks_msec() * 0.004 + i) * 0.12
		if is_instance_valid(player) and player.global_position.distance_to(ped["pos"]) < 2.4:
			# Mostrar prompt "E" flotante si no está ya visible
			if not ped.get("prompt_shown", false):
				ped["prompt_shown"] = true
				_show_interact_prompt(ped["pos"])
		else:
			if ped.get("prompt_shown", false):
				ped["prompt_shown"] = false
				_hide_interact_prompt()

	# Mover el prompt de interacción a la posición en pantalla del pedestal
	if is_instance_valid(_interact_prompt) and _interact_prompt.visible and is_instance_valid(player) and is_instance_valid(player.camera):
		var screen_pos = player.camera.unproject_position(_interact_prompt_world_pos + Vector3(0, 1.0, 0))
		_interact_prompt.position = screen_pos - Vector2(80.0, 0.0)

	# Procesar obstáculos activos
	_process_obstacles(delta)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed): return
	if is_game_over or is_victory:
		if event.keycode == KEY_R:
			Main.player_ref = null; get_tree().reload_current_scene()
		elif event.keycode == KEY_ESCAPE or event.keycode == KEY_M:
			_go_to_menu()
	else:
		if event.keycode == KEY_ESCAPE:
			_toggle_pause()
		# Tecla M — ampliar / reducir el minimapa
		elif event.keycode == KEY_M:
			_toggle_minimap_big()
		# Tecla E — interactuar con pedestal cercano
		elif (event.keycode == KEY_E or Controls.matches_event("interact", event)) and not _card_anim_active and not upgrade_panel.visible:
			_try_interact()
		elif (event.keycode == KEY_BAR or event.unicode == 124) and not is_boss_wave and not upgrade_panel.visible and not has_skipped_to_boss:
			_skip_to_boss()

func _skip_to_boss() -> void:
	if has_skipped_to_boss or is_boss_wave: return
	has_skipped_to_boss = true
	if is_instance_valid(player):
		if player.character_id == "negro":
			for _i in range(2): player.apply_upgrade("negro_longer_claws")
			player.apply_upgrade("negro_poison_claws")
			for _i in range(2): player.apply_upgrade("negro_wave_power")
			player.apply_upgrade("negro_double_swipe")
			for _i in range(2): player.apply_upgrade("move_speed")
			for _i in range(2): player.apply_upgrade("heal_and_hp")
			player.apply_upgrade("pogo_shield")
		else:
			for _i in range(2): player.apply_upgrade("faster_attack")
			for _i in range(2): player.apply_upgrade("more_damage")
			for _i in range(2): player.apply_upgrade("multishot")
			for _i in range(2): player.apply_upgrade("move_speed")
			for _i in range(2): player.apply_upgrade("heal_and_hp")
			player.apply_upgrade("pogo_shield")
		player.restore_full_hp()
	var boss_c = Vector2i.ZERO
	for c in rooms.keys():
		if rooms[c]["type"] == "boss":
			boss_c = c
			break
	_enter_room(boss_c, "S")

func _toggle_pause() -> void:
	if upgrade_panel.visible: return
	if _stat_panel != null and _stat_panel.visible: return
	is_paused = !is_paused
	pause_panel.visible = is_paused
	get_tree().paused = is_paused

func _on_resume_pressed() -> void:
	is_paused = false; pause_panel.visible = false; get_tree().paused = false

func _go_to_menu() -> void:
	SoundManager.stop_music(); get_tree().paused = false; Main.player_ref = null
	get_tree().change_scene_to_file("res://scenes/start_menu.tscn")

func _on_enemy_died(_enemy: Node3D) -> void:
	score += 1
	score_label.text = "Perros derrotados: %d" % score
	if is_instance_valid(player):
		player.on_enemy_killed()
	_drop_enemy_exp(_enemy)
	if not is_boss_wave:
		var living = 0
		for e in enemies_container.get_children():
			if not is_instance_valid(e) or e.is_queued_for_deletion() or not e.is_in_group("enemies"):
				continue   # solo enemigos, no efectos
			# Contar solo enemigos que siguen vivos
			var is_dead = ("is_dead" in e and e.is_dead) or ("is_dying" in e and e.is_dying)
			if not is_dead:
				living += 1
		enemies_left_label.text = "Enemigos restantes: %d" % living
		if living == 0 and _enemies_pending_spawn == 0:
			call_deferred("_on_room_cleared")

func _on_room_cleared() -> void:
	var room = rooms.get(current_coord)
	if not room or room["cleared"]: return
	room["cleared"] = true
	if is_instance_valid(player) and player.perks.has("room_heal"):
		player.heal(1)
	room["has_relic"] = true
	room["reward_taken"] = false
	for b in bullets_container.get_children():
		if b.has_method("despawn"): b.despawn()
		else: b.queue_free()
	var rem_combat = _get_remaining_combat_rooms()
	# Diferir operaciones costosas al siguiente frame para no spikear al matar el último enemigo
	call_deferred("_on_room_cleared_deferred", rem_combat)

func _on_room_cleared_deferred(rem_combat: int) -> void:
	arena.set_doors(_get_room_connections(current_coord), false, rem_combat > 0)
	if _minimap: _minimap.update_map(rooms, current_coord)
	if rem_combat == 0:
		enemies_left_label.text = "¡TODOS LOS CUARTOS PURGADOS! Santuario del Jefe abierto"
		SoundManager.play_upgrade()
		_show_banner("¡SANTUARIO DEL JEFE DESBLOQUEADO!\nDirígete al Santuario de The Ar-CANgel", Color(1.0, 0.30, 0.38))
	else:
		enemies_left_label.text = "¡Cuarto purgado! Faltan %d cuartos de combate" % rem_combat
		SoundManager.play_upgrade()
		_show_banner("¡CUARTO PURGADO! (%d restantes)" % rem_combat, Color(1.0, 0.85, 0.25))
	_spawn_relic_pedestal(Vector3(0, 0, -2.5))

func _on_upgrade_selected(upgrade_id: String) -> void:
	if is_instance_valid(player):
		player.apply_upgrade(upgrade_id)

# ==============================================================================
# JEFE FINAL: The Ar-CANgel (CINEMÁTICA 3D EN EL LIMBO AMPLIADO)
# ==============================================================================
func _start_boss_wave() -> void:
	is_boss_wave = true
	enemies_left_label.visible = false
	for e in enemies_container.get_children(): e.queue_free()
	for b in bullets_container.get_children(): b.queue_free()

	SoundManager.play_boss_music()
	var boss = BossAngelClass.new()
	_boss_ref = boss
	boss.is_cinematic = true
	boss.set_meta("bullets_node", bullets_container)
	boss.hp_changed.connect(_on_boss_hp_changed)
	boss.boss_defeat_started.connect(_on_boss_defeat_started)
	boss.phase_transition_started.connect(_on_boss_phase_transition)
	enemies_container.add_child(boss)
	boss.global_position = Vector3(0.0, 18.0, -5.5)
	boss.scale = Vector3.ONE * 0.35

	if is_instance_valid(player): player.is_cinematic_frozen = true
	_run_boss_cinematic(boss)

func _run_boss_cinematic(boss: Node3D) -> void:
	var vp = get_viewport().get_visible_rect().size
	var screen_w = vp.x; var screen_h = vp.y
	var cin_layer = CanvasLayer.new(); cin_layer.name = "CinematicLayer"; cin_layer.layer = 40; add_child(cin_layer)
	var bar_h = 80.0
	var bar_top = ColorRect.new(); bar_top.color = Color(0.015, 0.012, 0.02, 1.0); bar_top.size = Vector2(screen_w, bar_h); bar_top.position = Vector2(0, -bar_h); cin_layer.add_child(bar_top)
	var bar_bottom = ColorRect.new(); bar_bottom.color = Color(0.015, 0.012, 0.02, 1.0); bar_bottom.size = Vector2(screen_w, bar_h); bar_bottom.position = Vector2(0, screen_h); cin_layer.add_child(bar_bottom)

	var name_container = Control.new(); name_container.position = Vector2(0, screen_h - 225); name_container.size = Vector2(screen_w, 130); name_container.modulate.a = 0.0; cin_layer.add_child(name_container)
	var lbl_tag = Label.new(); lbl_tag.text = "// AMENAZA CELESTIAL • SANTUARIO FINAL //"; lbl_tag.size = Vector2(screen_w, 20); lbl_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; lbl_tag.add_theme_color_override("font_color", Color(1.0, 0.82, 0.2, 0.95)); lbl_tag.add_theme_font_size_override("font_size", 14); name_container.add_child(lbl_tag)
	var lbl_name = Label.new(); lbl_name.text = "The Ar-CANgel"; lbl_name.position = Vector2(0, 20); lbl_name.size = Vector2(screen_w, 56); lbl_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; lbl_name.add_theme_color_override("font_color", Color(1.0, 0.96, 0.88)); lbl_name.add_theme_color_override("font_shadow_color", Color(0.85, 0.1, 0.2, 0.9)); lbl_name.add_theme_constant_override("shadow_offset_x", 4); lbl_name.add_theme_constant_override("shadow_offset_y", 4); lbl_name.add_theme_font_size_override("font_size", 50); name_container.add_child(lbl_name)
	var lbl_sub = Label.new(); lbl_sub.text = "EL AR-CÁNGEL CANINO • PRIMER JUICIO"; lbl_sub.position = Vector2(0, 78); lbl_sub.size = Vector2(screen_w, 24); lbl_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; lbl_sub.add_theme_color_override("font_color", Color(1.0, 0.35, 0.48, 0.95)); lbl_sub.add_theme_font_size_override("font_size", 16); name_container.add_child(lbl_sub)
	var line_accent = ColorRect.new(); line_accent.color = Color(0.95, 0.78, 0.28, 0.9); line_accent.size = Vector2(380, 3); line_accent.position = Vector2((screen_w - 380) * 0.5, 108); name_container.add_child(line_accent)

	var hud = get_node_or_null("UI/HUD")
	if hud: create_tween().tween_property(hud, "modulate:a", 0.0, 0.4)
	var cam: Camera3D = player.camera if is_instance_valid(player) else null
	if is_instance_valid(arena): arena.prepare_limbo()

	var enter_tw = create_tween(); enter_tw.set_parallel(true)
	enter_tw.tween_property(bar_top, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	enter_tw.tween_property(bar_bottom, "position:y", screen_h - bar_h, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	enter_tw.tween_property(boss, "global_position", Vector3(0.0, 0.0, -5.5), 2.3).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	enter_tw.tween_property(boss, "scale", Vector3.ONE, 2.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_instance_valid(cam):
		enter_tw.tween_property(cam, "global_position", Vector3(0.0, 4.4, 5.4), 2.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		enter_tw.tween_method(func(_v): if is_instance_valid(cam): cam.look_at(Vector3(0, 2.0, -5.5), Vector3.UP), 0.0, 1.0, 2.3)

	await get_tree().create_timer(0.6).timeout
	var name_tw = create_tween(); name_tw.set_parallel(true)
	name_tw.tween_property(name_container, "position:y", screen_h - 235.0, 0.8)
	name_tw.tween_property(name_container, "modulate:a", 1.0, 0.4)
	SoundManager.play_laser()
	await get_tree().create_timer(2.9).timeout
	create_tween().tween_property(name_container, "modulate:a", 0.0, 0.35)
	await get_tree().create_timer(0.4).timeout

	var dialog = _make_dialog_box(cin_layer, screen_w, screen_h, bar_h)
	create_tween().tween_property(dialog["box"], "modulate:a", 1.0, 0.25)
	await get_tree().create_timer(0.3).timeout
	await _typewrite_to_label(dialog["rtl"], "¿En serio entraste a mi patio y mataste a mis amigos sabiendo que hay un cartel que dice 'CUIDADO CON EL PERRO'?", 0.035, false, cam)
	await get_tree().create_timer(0.8).timeout

	if is_instance_valid(boss): boss.set_angry_eyes(true)
	if is_instance_valid(cam):
		var ztw = create_tween(); ztw.set_parallel(true)
		ztw.tween_property(cam, "global_position", Vector3(0.0, 3.2, -0.4), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		ztw.tween_method(func(_v): if is_instance_valid(cam): cam.look_at(Vector3(0, 2.8, -5.5), Vector3.UP), 0.0, 1.0, 0.22)
	SoundManager.play_hit(); SoundManager.play_laser()
	await _typewrite_to_label(dialog["rtl"], "¡¡TU!! ¡¡MERECES MORIR!!", 0.048, true, cam)
	await get_tree().create_timer(1.2).timeout

	var flash_rect = ColorRect.new(); flash_rect.color = Color(1.0, 0.90, 0.35, 1.0); flash_rect.modulate.a = 0.0; flash_rect.size = Vector2(screen_w, screen_h); cin_layer.add_child(flash_rect)
	var pre_tw = create_tween(); pre_tw.set_parallel(true)
	pre_tw.tween_property(dialog["box"], "modulate:a", 0.0, 0.18)
	pre_tw.tween_property(bar_top, "position:y", -bar_h - 10, 0.22)
	pre_tw.tween_property(bar_bottom, "position:y", screen_h + 10, 0.22)
	await get_tree().create_timer(0.18).timeout
	create_tween().tween_property(flash_rect, "modulate:a", 1.0, 0.10)
	SoundManager.play_laser()
	await get_tree().create_timer(0.10).timeout

	if is_instance_valid(cin_layer): cin_layer.queue_free()
	if is_instance_valid(player):
		player.is_cinematic_frozen = false
		player.global_position = Vector3(0, 0, 7.0)
		if is_instance_valid(cam):
			cam.h_offset = 0.0; cam.v_offset = 0.0
			cam.global_position = player.global_position + player.cam_offset()
			cam.look_at(player.global_position + Vector3(0, 0.55, 0), Vector3.UP)
	if is_instance_valid(boss):
		boss.is_cinematic = false; boss.set_angry_eyes(false)

	boss_hp_container.visible = true; boss_bar.max_value = 120.0; boss_bar.value = 120.0
	if is_instance_valid(arena): arena.enter_limbo_mode()
	var ui_flash = ColorRect.new(); ui_flash.color = Color(1.0, 0.94, 0.45, 1.0); ui_flash.size = Vector2(screen_w, screen_h); get_node("UI").add_child(ui_flash)
	if hud: hud.modulate.a = 1.0
	var fo = create_tween(); fo.tween_property(ui_flash, "modulate:a", 0.0, 0.52).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN); fo.tween_callback(ui_flash.queue_free)

func _make_dialog_box(parent_layer: CanvasLayer, screen_w: float, screen_h: float, bar_h: float) -> Dictionary:
	var box_w = 840.0; var box_h = 130.0
	var dialog_box = Panel.new()
	var sbox = StyleBoxFlat.new()
	sbox.bg_color = Color(0.045, 0.032, 0.052, 0.96)
	sbox.border_color = Color(0.90, 0.82, 0.64, 1.0)
	sbox.set_border_width_all(3); sbox.set_corner_radius_all(2); sbox.set_content_margin_all(16)
	dialog_box.add_theme_stylebox_override("panel", sbox)
	dialog_box.size = Vector2(box_w, box_h)
	dialog_box.position = Vector2((screen_w - box_w) * 0.5, screen_h - bar_h - 145.0)
	dialog_box.modulate.a = 0.0
	parent_layer.add_child(dialog_box)
	var rtl = RichTextLabel.new()
	rtl.bbcode_enabled = true; rtl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rtl.fit_content = false; rtl.scroll_active = false
	rtl.add_theme_font_size_override("normal_font_size", 19)
	rtl.add_theme_font_size_override("bold_font_size", 23)
	rtl.add_theme_color_override("default_color", Color.WHITE)
	rtl.position = Vector2(24, 18); rtl.size = Vector2(box_w - 48, box_h - 36)
	dialog_box.add_child(rtl)
	return {"box": dialog_box, "rtl": rtl}

func _typewrite_to_label(label: RichTextLabel, text_to_type: String, delay: float = 0.038, is_red: bool = false, cam: Camera3D = null) -> void:
	var prefix = "[center][color=#ff2844][b]" if is_red else "[center]"
	var suffix = "[/b][/color][/center]" if is_red else "[/center]"
	var cur = ""
	for i in range(text_to_type.length()):
		var ch = text_to_type[i]; cur += ch; label.text = prefix + cur + suffix
		if ch != " " and ch != "'" and ch != "¿" and ch != "¡" and ch != ".":
			SoundManager.play_boss_voice()
			if is_red and is_instance_valid(cam):
				cam.h_offset = randf_range(-0.14, 0.14); cam.v_offset = randf_range(-0.14, 0.14)
		await get_tree().create_timer(0.22 if ch in [".", ",", "?", "!"] else delay).timeout
	if is_instance_valid(cam): cam.h_offset = 0.0; cam.v_offset = 0.0

func _on_boss_phase_transition(next_phase: int) -> void:
	_show_banner("// FASE 2: MANDALA SAGRADA //" if next_phase == 2 else "// FASE 3: FURIA DEL JUICIO FINAL //", Color(1.0, 0.85, 0.2) if next_phase == 2 else Color(1.0, 0.2, 0.3))
	SoundManager.play_laser()

func _on_boss_hp_changed(cur_hp: int, m_hp: int, phase: int) -> void:
	boss_bar.max_value = m_hp; boss_bar.value = cur_hp
	boss_phase_label.text = "FASE 1: CHUPAME LA CHOTA JAJA!" if phase == 1 else ("FASE 2: MANDALA SAGRADA" if phase == 2 else "FASE 3: FURIA DEL JUICIO FINAL")

func _on_boss_defeat_started(boss: Node3D) -> void:
	is_victory = true; boss_hp_container.visible = false
	if is_instance_valid(player):
		# Gran recompensa de experiencia por derrotar al jefe final
		Progression.add_exp(player.race_id, 150 + 40 * Progression.level_of(player.race_id))
		player.sync_weapon_level()
		_pending_stat_picks = Progression.pending(player.race_id)
		_refresh_progress_hud()
	if is_instance_valid(player): player.is_cinematic_frozen = true
	for b in bullets_container.get_children():
		if b.has_method("despawn"): b.despawn()
		else: b.queue_free()
	var hud = get_node_or_null("UI/HUD")
	if hud: create_tween().tween_property(hud, "modulate:a", 0.0, 0.35)
	if is_instance_valid(boss) and boss.has_method("enter_defeat_pose"): boss.enter_defeat_pose()

	var vp = get_viewport().get_visible_rect().size
	var screen_w = vp.x; var screen_h = vp.y
	var cam: Camera3D = player.camera if is_instance_valid(player) else null

	var sparkle_layer = CanvasLayer.new(); sparkle_layer.layer = 35; add_child(sparkle_layer)
	var glow_rect = ColorRect.new(); glow_rect.color = Color(1.0, 0.94, 0.5, 0.14); glow_rect.size = Vector2(screen_w, screen_h); sparkle_layer.add_child(glow_rect)
	var glow_tw = create_tween().set_loops()
	glow_tw.tween_property(glow_rect, "color:a", 0.28, 0.45)
	glow_tw.tween_property(glow_rect, "color:a", 0.10, 0.45)

	if is_instance_valid(cam) and is_instance_valid(boss):
		var ctw = create_tween(); ctw.set_parallel(true)
		ctw.tween_property(cam, "global_position", boss.global_position + Vector3(0.0, 4.6, 8.8), 0.7)
		ctw.tween_method(func(_v): if is_instance_valid(cam) and is_instance_valid(boss): cam.look_at(boss.global_position + Vector3(0, 1.5, 0), Vector3.UP), 0.0, 1.0, 0.7)

	var max_wait = SoundManager.get_boss_music_loop_remaining_time() + 0.35
	SoundManager.release_boss_music_loop()
	var elapsed = 0.0
	while elapsed < max_wait and SoundManager.get_boss_music_state() == 2:
		await get_tree().create_timer(0.12).timeout; elapsed += 0.12
		if not is_instance_valid(sparkle_layer): break
		var spk = DefeatSparkleStar.new(Color("#fffbe6") if randf() < 0.45 else Color("#ffd700"), randf_range(12.0, 24.0))
		spk.position = Vector2(randf_range(screen_w * 0.22, screen_w * 0.78), randf_range(screen_h * 0.16, screen_h * 0.72)); spk.scale = Vector2(0.1, 0.1)
		sparkle_layer.add_child(spk)
		var stw = spk.create_tween(); stw.set_parallel(true)
		stw.tween_property(spk, "scale", Vector2(1.25, 1.25), 0.20)
		stw.tween_property(spk, "rotation", randf_range(-1.0, 1.0), 0.48)
		stw.chain().tween_property(spk, "scale", Vector2.ZERO, 0.20)
		stw.chain().tween_callback(spk.queue_free)

	glow_tw.kill()
	if is_instance_valid(sparkle_layer): sparkle_layer.queue_free()

	var cin_layer = CanvasLayer.new(); cin_layer.layer = 40; add_child(cin_layer)
	var bar_h = 80.0
	var bar_top = ColorRect.new(); bar_top.color = Color(0.015, 0.012, 0.02, 1.0); bar_top.size = Vector2(screen_w, bar_h); bar_top.position = Vector2(0, -bar_h); cin_layer.add_child(bar_top)
	var bar_bottom = ColorRect.new(); bar_bottom.color = Color(0.015, 0.012, 0.02, 1.0); bar_bottom.size = Vector2(screen_w, bar_h); bar_bottom.position = Vector2(0, screen_h); cin_layer.add_child(bar_bottom)
	var dialog = _make_dialog_box(cin_layer, screen_w, screen_h, bar_h)
	var boss_pos = boss.global_position if is_instance_valid(boss) else Vector3.ZERO
	var enter_tw = create_tween(); enter_tw.set_parallel(true)
	enter_tw.tween_property(bar_top, "position:y", 0.0, 0.35)
	enter_tw.tween_property(bar_bottom, "position:y", screen_h - bar_h, 0.35)
	enter_tw.tween_property(dialog["box"], "modulate:a", 1.0, 0.35)
	if is_instance_valid(cam):
		var look_pos = boss_pos + Vector3(0.0, 0.6, 0.0)
		enter_tw.tween_property(cam, "global_position", boss_pos + Vector3(0.0, 3.8, 7.6), 0.38)
		enter_tw.tween_method(func(_v): if is_instance_valid(cam): cam.look_at(look_pos, Vector3.UP), 0.0, 1.0, 0.38)
	await enter_tw.finished
	await _typewrite_to_label(dialog["rtl"], "T- tu ganas... Solo esta vez, ¿oíste?", 0.045, false, cam)
	await get_tree().create_timer(0.7).timeout
	await _typewrite_to_label(dialog["rtl"], "Escúchame, gato... te prometo, que te mataré...", 0.045, false, cam)
	await get_tree().create_timer(0.8).timeout
	await _typewrite_to_label(dialog["rtl"], "Hijo de puta.", 0.07, true, cam)
	await get_tree().create_timer(1.2).timeout

	create_tween().tween_property(dialog["box"], "modulate:a", 0.0, 0.2)
	await get_tree().create_timer(0.22).timeout
	for _i in range(14):
		if is_instance_valid(boss): boss.global_position = boss_pos + Vector3(randf_range(-0.22, 0.22), randf_range(-0.1, 0.15), randf_range(-0.22, 0.22))
		if is_instance_valid(cam): cam.h_offset = randf_range(-0.15, 0.15); cam.v_offset = randf_range(-0.15, 0.15)
		SoundManager.play_hit(); await get_tree().create_timer(0.05).timeout

	var death_flash = ColorRect.new(); death_flash.color = Color(1.0, 0.12, 0.22, 0.95); death_flash.size = Vector2(screen_w, screen_h); cin_layer.add_child(death_flash)
	SoundManager.play_gib_explosion(); GoreEffect.spawn_boss_gore(self, boss_pos)
	if is_instance_valid(boss): boss.queue_free()
	for i in range(16):
		if is_instance_valid(cam):
			var trauma = (16 - i) * 0.035; cam.h_offset = randf_range(-trauma, trauma); cam.v_offset = randf_range(-trauma, trauma)
		await get_tree().create_timer(0.03).timeout
	if is_instance_valid(cam): cam.h_offset = 0.0; cam.v_offset = 0.0
	var df_tw = create_tween()
	df_tw.tween_property(death_flash, "modulate:a", 0.0, 0.45)
	df_tw.tween_callback(death_flash.queue_free)
	await get_tree().create_timer(2.4).timeout

	if is_instance_valid(cin_layer): cin_layer.queue_free()
	if is_instance_valid(player):
		var back_pos = player.global_position + player.cam_offset()
		if is_instance_valid(cam):
			cam.global_position = back_pos
			cam.look_at(player.global_position + Vector3(0, 0.55, 0), Vector3.UP)
		player.is_cinematic_frozen = false
	if hud: create_tween().tween_property(hud, "modulate:a", 1.0, 0.3)
	_show_banner("// The Ar-CANgel MASACRADO //", Color(1.0, 0.25, 0.3))
	SoundManager.play_victory()
	await get_tree().create_timer(2.0).timeout
	var char_name = Player.CHARACTERS[player.race_id]["name"] if is_instance_valid(player) and Player.CHARACTERS.has(player.race_id) else "GATO GUERRERO"
	var char_level: int = Progression.level_of(player.race_id) if is_instance_valid(player) else 1
	victory_stats.text = "Personaje: %s  (Nivel %d)\nClase: %s · arma nivel %d\nPerros masacrados: %d\nEl santuario ha sido purificado en sangre." % [
		char_name, char_level, CharacterProfile.display_class_name(player.weapon_class_id) if is_instance_valid(player) else "Guitarra",
		player.weapon_level if is_instance_valid(player) else 1, score]
	victory_panel.visible = true

func _show_banner(text: String, col: Color = Color.WHITE) -> void:
	wave_banner.text = text; wave_banner.modulate = col; wave_banner.visible = true
	wave_banner.pivot_offset = wave_banner.size * 0.5; wave_banner.scale = Vector2(0.85, 0.85)
	var tw = create_tween(); tw.set_parallel(true)
	tw.tween_property(wave_banner, "scale", Vector2(1.08, 1.08), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(1.0)
	tw.chain().tween_property(wave_banner, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(func(): wave_banner.visible = false; wave_banner.modulate.a = 1.0)

func _on_player_hp_changed(current: int, maximum: int) -> void:
	hp_label.text = "VIDA GATITO: %d / %d" % [current, maximum]
	hp_bar.max_value = maximum; hp_bar.value = current

func _on_player_died() -> void:
	is_game_over = true; game_over_panel.visible = true

func _on_restart_pressed() -> void:
	SoundManager.stop_music(); Main.player_ref = null; get_tree().reload_current_scene()

func _on_menu_pressed() -> void:
	_go_to_menu()

# ==============================================================================
# CARTEL 3D DE PANTALLA COMPLETA COLGADO DE CADENAS ("PISO 1: SUPERFICIE")
# ==============================================================================
func _warm_up_floor_sign() -> void:
	if _sign_wood_mesh != null:
		return
	var st_wood = SurfaceTool.new(); st_wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	var plank = BoxMesh.new(); plank.size = Vector3(4.65, 1.48, 0.16)
	st_wood.append_from(plank, 0, Transform3D())
	_sign_wood_mesh = st_wood.commit()

	var st_iron = SurfaceTool.new(); st_iron.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top_b = BoxMesh.new(); top_b.size = Vector3(4.82, 0.12, 0.22)
	st_iron.append_from(top_b, 0, Transform3D(Basis(), Vector3(0, 0.74, 0)))
	st_iron.append_from(top_b, 0, Transform3D(Basis(), Vector3(0, -0.74, 0)))
	var side_b = BoxMesh.new(); side_b.size = Vector3(0.14, 1.60, 0.22)
	st_iron.append_from(side_b, 0, Transform3D(Basis(), Vector3(-2.34, 0, 0)))
	st_iron.append_from(side_b, 0, Transform3D(Basis(), Vector3(2.34, 0, 0)))
	# Dos cadenas 3D gruesas subiendo desde las esquinas superiores
	var link_v = BoxMesh.new(); link_v.size = Vector3(0.11, 0.22, 0.11)
	var link_h = BoxMesh.new(); link_h.size = Vector3(0.08, 0.18, 0.14)
	for cx in [-1.85, 1.85]:
		for step_i in range(14):
			var ly = 0.86 + step_i * 0.24
			st_iron.append_from(link_v if step_i % 2 == 0 else link_h, 0, Transform3D(Basis(), Vector3(cx, ly, 0)))
	_sign_iron_mesh = st_iron.commit()

	var st_gold = SurfaceTool.new(); st_gold.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rivet = BoxMesh.new(); rivet.size = Vector3(0.14, 0.14, 0.26)
	for rx in [-2.18, 2.18]:
		for ry in [-0.58, 0.58]:
			st_gold.append_from(rivet, 0, Transform3D(Basis(), Vector3(rx, ry, 0)))
	var inner_bar = BoxMesh.new(); inner_bar.size = Vector3(4.2, 0.04, 0.19)
	st_gold.append_from(inner_bar, 0, Transform3D(Basis(), Vector3(0, 0.56, 0)))
	st_gold.append_from(inner_bar, 0, Transform3D(Basis(), Vector3(0, -0.56, 0)))
	_sign_gold_mesh = st_gold.commit()

func _warm_up_bullet_shaders() -> void:
	Bullet._ensure_cache()
	var dummy_root = Node3D.new()
	dummy_root.name = "_ShaderWarmup"
	add_child(dummy_root)
	var bullet_scene_ref: PackedScene = load("res://scenes/bullet.tscn")
	var types = ["note", "hairball", "pelu_shockwave", "bone_bolt", "arcane_orb", "bell_pellet",
				 "holy_orb", "holy_orb_crimson", "holy_feather", "plague_orb", "mage_orb", "arrow"]
	for t in types:
		var b: Bullet = bullet_scene_ref.instantiate()
		dummy_root.add_child(b)
		b.scale = Vector3.ZERO
		b.setup(Vector3.FORWARD, t in ["holy_orb","holy_feather","plague_orb","mage_orb","arrow","holy_orb_crimson"], 1.0, 1, t, 0.0, 0, 1.0, false)
	# Pre-calentar materiales de pedestales
	if _ped_gem_mat == null:
		_ped_gem_mat = PS2Materials.make_unshaded(Color(1.0, 0.82, 0.25))
	for ped_col in [Color(0.96, 0.90, 0.72), Color(0.86, 0.36, 1.0), Color(1.0, 0.42, 0.24), Color(1.0, 0.85, 0.35)]:
		var key = ped_col.to_html()
		var m = PS2Materials.make_unshaded(Color(ped_col.r, ped_col.g, ped_col.b, 0.42), true)
		m.albedo_texture = PS2Materials.get_texture("shadow_blob")
		_ped_halo_mats[key] = m
	# Precalentar el shader del iris también (evita tirón la primera vez)
	var iris_warmup = ColorRect.new()
	iris_warmup.set_anchors_preset(Control.PRESET_FULL_RECT)
	iris_warmup.scale = Vector2.ZERO  # invisible
	var iris_mat = ShaderMaterial.new()
	iris_mat.shader = load("res://shaders/iris_wipe.gdshader")
	iris_warmup.material = iris_mat
	get_node("UI").add_child(iris_warmup)
	# Destruir al siguiente frame
	var t2 = get_tree().create_timer(0.05)
	t2.timeout.connect(dummy_root.queue_free)
	t2.timeout.connect(iris_warmup.queue_free)

func _show_floor_chain_sign(title_text: String, subtitle_text: String) -> void:
	_warm_up_floor_sign()
	if not is_instance_valid(player) or not is_instance_valid(player.camera):
		return

	var sign_root = Node3D.new()
	sign_root.name = "FloorSign3D"
	sign_root.position = Vector3(0.0, 4.2, -4.15)
	sign_root.scale = Vector3.ONE * 0.55   # más pequeño y arriba, sin tapar la mira
	sign_root.rotation = Vector3(-0.20, 0.0, -0.04)
	player.camera.add_child(sign_root)

	var m_wood = MeshInstance3D.new()
	m_wood.mesh = _sign_wood_mesh
	m_wood.material_override = PS2Materials.get_mat("wood_sign")
	m_wood.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sign_root.add_child(m_wood)

	var m_iron = MeshInstance3D.new()
	m_iron.mesh = _sign_iron_mesh
	m_iron.material_override = PS2Materials.get_mat("rust_iron")
	m_iron.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sign_root.add_child(m_iron)

	var m_gold = MeshInstance3D.new()
	m_gold.mesh = _sign_gold_mesh
	m_gold.material_override = PS2Materials.get_mat("limbo_gold")
	m_gold.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sign_root.add_child(m_gold)

	var lbl_title = Label3D.new()
	lbl_title.text = title_text
	lbl_title.font_size = 84
	lbl_title.pixel_size = 0.0046
	lbl_title.outline_size = 16
	lbl_title.modulate = Color(0.98, 0.89, 0.65)
	lbl_title.outline_modulate = Color(0.05, 0.03, 0.04)
	lbl_title.position = Vector3(0.0, 0.14, 0.11)
	lbl_title.no_depth_test = false
	sign_root.add_child(lbl_title)

	var lbl_sub = Label3D.new()
	lbl_sub.text = "— %s —" % subtitle_text
	lbl_sub.font_size = 42
	lbl_sub.pixel_size = 0.0046
	lbl_sub.outline_size = 10
	lbl_sub.modulate = Color(0.90, 0.56, 0.48)
	lbl_sub.outline_modulate = Color(0.05, 0.03, 0.04)
	lbl_sub.position = Vector3(0.0, -0.28, 0.11)
	sign_root.add_child(lbl_sub)

	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(sign_root, "position:y", 1.45, 0.62).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_property(sign_root, "rotation:x", 0.08, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(sign_root, "rotation:z", 0.025, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.chain().tween_property(sign_root, "rotation", Vector3(-0.03, 0.0, -0.012), 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.chain().tween_property(sign_root, "rotation", Vector3.ZERO, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.chain().tween_interval(1.35)
	tw.chain().tween_property(sign_root, "position:y", 4.6, 0.48).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(sign_root.queue_free)

# ==============================================================================
# PROGRESO POR PERSONAJE: NIVEL, EXPERIENCIA Y ESTADÍSTICAS
# ==============================================================================
func _refresh_progress_hud() -> void:
	if not is_instance_valid(_level_label) or not is_instance_valid(player):
		return
	var cid: String = player.race_id
	var d: Dictionary = Progression.get_data(cid)
	var lv: int = Progression.level_of(cid)
	_level_label.text = "Nv %d  ·  Arma Nv %d\nXP %d/%d  ·  Daño %d  Energía %d  Resist. %d" % [
		lv, player.weapon_level, int(d["xp"]), Progression.xp_needed(lv),
		int(d["dmg"]), int(d["energy"]), int(d["res"])]

func _toggle_minimap_big() -> void:
	if not is_instance_valid(_minimap):
		return
	_minimap.toggle_big()
	if is_instance_valid(_level_label):
		if _minimap.big:
			_level_label.offset_top = 424.0
			_level_label.offset_bottom = 462.0
		else:
			_level_label.offset_top = 184.0
			_level_label.offset_bottom = 222.0

func _setup_stat_panel() -> void:
	if _stat_panel != null:
		return
	var panel: CanvasLayer = preload("res://scripts/stat_choice.gd").new()
	panel.name = "StatChoicePanel"
	add_child(panel)
	panel.stat_chosen.connect(_on_stat_chosen)
	_stat_panel = panel

func _show_stat_choice() -> void:
	if _pending_stat_picks <= 0 or not is_instance_valid(player):
		return
	if get_tree().paused:
		return
	_setup_stat_panel()
	var cid: String = player.race_id
	var cname: String = str(Player.CHARACTERS.get(cid, {}).get("name", cid.to_upper()))
	var show_level: int = Progression.level_of(cid) - (_pending_stat_picks - 1)
	_stat_panel.open(cname, show_level, Progression.get_data(cid).duplicate())
	get_tree().paused = true

func _on_stat_chosen(kind: String) -> void:
	if is_instance_valid(player):
		Progression.choose_stat(player.race_id, kind)
		_pending_stat_picks = Progression.pending(player.race_id)
		player.on_stat_chosen(kind)
		_refresh_progress_hud()
	get_tree().paused = false
	if _pending_stat_picks > 0:
		call_deferred("_show_stat_choice")

# --- Experiencia: los enemigos sueltan orbes que vuelan hacia el jugador ---
func _drop_enemy_exp(enemy: Node3D) -> void:
	if not is_instance_valid(enemy) or not is_instance_valid(player):
		return
	var base := 6
	var scr = enemy.get_script()
	if scr != null:
		match String(scr.resource_path).get_file():
			"enemy_archer.gd": base = 6
			"enemy_sword.gd": base = 7
			"enemy_bomber.gd": base = 8
			"enemy_mage.gd": base = 10
			"enemy_charger.gd": base = 12
	var elite: bool = bool(enemy.get("_is_elite"))
	var room: Dictionary = rooms.get(current_coord, {})
	var diff := int(room.get("diff", 1))
	var total: int = Progression.exp_for_enemy(base, diff, _get_cleared_combat_rooms(), elite)
	_spawn_exp_orbs(enemy.global_position, total)

func _spawn_exp_orbs(pos: Vector3, total: int) -> void:
	if total <= 0 or not is_instance_valid(player):
		return
	if _exp_orb_mesh == null:
		var sm := SphereMesh.new()
		sm.radius = 0.17; sm.height = 0.34; sm.radial_segments = 6; sm.rings = 3
		_exp_orb_mesh = sm
	if _exp_orb_mat == null:
		_exp_orb_mat = PS2Materials.make_unshaded(Color(1.0, 0.86, 0.32))
	var count: int = clampi(int(ceil(float(total) / 4.0)), 1, 5)
	var remaining := total
	for i in range(count):
		var value: int = remaining / (count - i)
		remaining -= value
		var mi := MeshInstance3D.new()
		mi.mesh = _exp_orb_mesh
		mi.material_override = _exp_orb_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = pos + Vector3(randf_range(-0.35, 0.35), 0.78 + randf_range(-0.1, 0.3), randf_range(-0.35, 0.35))
		mi.scale = Vector3.ONE * clampf(0.75 + float(value) * 0.05, 0.75, 1.6)
		add_child(mi)
		var ang := randf() * TAU
		var spd := randf_range(2.2, 4.2)
		_exp_orbs.append({
			"node": mi,
			"vel": Vector3(cos(ang) * spd, randf_range(1.5, 3.2), sin(ang) * spd),
			"value": value,
			"age": 0.0,
		})

func _process_exp_orbs(delta: float) -> void:
	for i in range(_exp_orbs.size() - 1, -1, -1):
		var orb: Dictionary = _exp_orbs[i]
		var node = orb["node"]
		if not is_instance_valid(node) or not is_instance_valid(player):
			_exp_orbs.remove_at(i)
			continue
		var age: float = float(orb["age"]) + delta
		orb["age"] = age
		var ppos: Vector3 = player.global_position + Vector3(0, 0.75, 0)
		if age < 0.28:
			var vel: Vector3 = orb["vel"]
			vel.y -= 9.0 * delta
			node.position += vel * delta
			if node.position.y < 0.35:
				node.position.y = 0.35
				vel.y = absf(vel.y) * 0.35
			orb["vel"] = vel
		else:
			var to_p: Vector3 = ppos - node.position
			var dist := to_p.length()
			if dist <= 0.85 or age > 14.0:
				_collect_exp_orb(int(orb["value"]))
				node.queue_free()
				_exp_orbs.remove_at(i)
				continue
			var spd: float = minf(22.0, 5.0 + age * 14.0)
			node.position += to_p / maxf(dist, 0.001) * spd * delta
			node.rotation.y += delta * 7.0

func _collect_exp_orb(value: int) -> void:
	if not is_instance_valid(player):
		return
	var res: Dictionary = Progression.add_exp(player.race_id, value)
	player.sync_weapon_level()
	_pending_stat_picks = Progression.pending(player.race_id)
	_refresh_progress_hud()
	if int(res.get("levels", 0)) > 0:
		_show_banner("¡SUBISTE AL NIVEL %d!" % int(res["level"]), Color(1.0, 0.88, 0.35))
		SoundManager.play_upgrade()

func _flush_exp_orbs() -> void:
	if _exp_orbs.is_empty():
		return
	var total := 0
	for orb in _exp_orbs:
		var node = orb["node"]
		if is_instance_valid(node):
			node.queue_free()
		total += int(orb["value"])
	_exp_orbs.clear()
	if total > 0 and is_instance_valid(player):
		_collect_exp_orb(total)

# ==============================================================================
# OPTIMIZACIÓN DE RENDER: SOLO LO QUE ESTÁ DENTRO DEL FOV DE LA CÁMARA
# ==============================================================================
func _in_frustum_cull(point: Vector3, radius: float, planes: Array[Plane]) -> bool:
	# Los planos de Camera3D.get_frustum() miran hacia dentro: negativo = dentro.
	# Se deja un margen de `radius` para no ocultar objetos que rocen el borde.
	for pl in planes:
		if pl.distance_to(point) > radius:
			return false
	return true

func _update_render_culling() -> void:
	if not is_instance_valid(player) or not is_instance_valid(player.camera):
		return
	var cam: Camera3D = player.camera
	if not cam.is_inside_tree():
		return
	var planes: Array[Plane] = cam.get_frustum()
	if planes.size() < 6:
		return
	# Enemigos (el jefe incluido)
	for e in enemies_container.get_children():
		if e is Node3D and is_instance_valid(e):
			e.visible = _in_frustum_cull(e.global_position + Vector3(0, 0.9, 0), 2.0, planes)
	# Proyectiles
	for b in bullets_container.get_children():
		if b is Node3D and is_instance_valid(b):
			b.visible = _in_frustum_cull(b.global_position, 1.2, planes)
	# Obstáculos, TNT, jarrones, trampas, comida
	for n in _obstacle_nodes:
		if is_instance_valid(n):
			n.visible = _in_frustum_cull(n.global_position + Vector3(0, 0.5, 0), 1.8, planes)
	# Pedestales
	for ped in _active_pedestals:
		var pn: Node3D = ped.get("node")
		if is_instance_valid(pn):
			pn.visible = _in_frustum_cull(pn.global_position + Vector3(0, 1.2, 0), 2.8, planes)
	# Orbes de experiencia
	for orb in _exp_orbs:
		var on: Node3D = orb.get("node")
		if is_instance_valid(on):
			on.visible = _in_frustum_cull(on.global_position, 0.6, planes)
	# Decoración fusionada de la sala (caja envolvente)
	for n in _room_props.get_children():
		if n is VisualInstance3D and is_instance_valid(n):
			var aabb: AABB = n.get_aabb()
			var xf: Transform3D = n.global_transform
			var center_w: Vector3 = xf * aabb.get_center()
			var sc: Vector3 = xf.basis.get_scale()
			var rad: float = aabb.size.length() * 0.5 * maxf(sc.x, maxf(sc.y, sc.z))
			n.visible = _in_frustum_cull(center_w, rad, planes)
	# Pilares de la arena
	if is_instance_valid(arena) and is_instance_valid(arena._obstacles_group):
		for p in arena._obstacles_group.get_children():
			if p is Node3D and is_instance_valid(p):
				p.visible = _in_frustum_cull(p.global_position + Vector3(0, 1.4, 0), 2.3, planes)

# ==============================================================================
# MINIMAPA ESTILO BINDING OF ISAAC — ROTA CON LA CÁMARA, RADAR DE SALA Y [M]
# ==============================================================================
class DungeonMinimap extends Control:
	const NORMAL_SIZE := Vector2(160.0, 128.0)
	const BIG_SIZE := Vector2(420.0, 400.0)
	const BASE_CELL := Vector2(22.0, 16.0)
	const BIG_CELL := Vector2(30.0, 22.0)
	const GAP := 3.0
	const WALL_PAD := 8.0
	var main: Node = null
	var big: bool = false
	var _rooms: Dictionary = {}
	var _cur: Vector2i = Vector2i.ZERO
	var _last_heading: Vector2 = Vector2(0.0, 1.0)
	var _clock: float = 0.0
	var _pulse: float = 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 4
		clip_contents = true

	func update_map(rooms: Dictionary, cur: Vector2i) -> void:
		_rooms = rooms; _cur = cur
		queue_redraw()

	func toggle_big() -> void:
		big = not big
		var s: Vector2 = BIG_SIZE if big else NORMAL_SIZE
		anchor_left = 1.0; anchor_right = 1.0; anchor_top = 0.0; anchor_bottom = 0.0
		offset_right = -18.0
		offset_left = -18.0 - s.x
		offset_top = 18.0
		offset_bottom = 18.0 + s.y
		queue_redraw()

	func _process(delta: float) -> void:
		_clock += delta
		_pulse += delta
		if _clock >= 0.05:
			_clock = 0.0
			queue_redraw()

	func _room_color(r: Dictionary) -> Color:
		var col := Color(0.24, 0.21, 0.28, 0.9)
		match r["type"]:
			"outskirts": col = Color(0.35, 0.62, 0.34, 0.95)
			"village": col = Color(0.26, 0.58, 0.72, 0.95)
			"start": col = Color(0.32, 0.44, 0.50, 0.95)
			"treasure": col = Color(0.76, 0.34, 0.94, 0.95)
			"shrine": col = Color(0.92, 0.72, 0.24, 0.95)
			"boss": col = Color(0.86, 0.14, 0.22, 0.95)
			"secret": col = Color(0.35, 0.9, 0.55, 0.95)
			"combat":
				col = Color(0.36, 0.34, 0.40, 0.9) if r["cleared"] else Color(0.62, 0.16, 0.22, 0.92)
		return col

	func _draw() -> void:
		var w := size.x; var h := size.y
		draw_rect(Rect2(0, 0, w, h), Color(0.05, 0.035, 0.06, 0.92 if big else 0.86))
		draw_rect(Rect2(0, 0, w, h), Color(0.76, 0.58, 0.24, 0.9), false, 2.0)
		if _rooms.is_empty():
			return
		var yaw := 0.0
		if main != null and is_instance_valid(main.player):
			yaw = float(main.player.cam_yaw)
		var cos_y := cos(yaw)
		var sin_y := sin(yaw)

		# Salas descubiertas (visitadas o adyacentes a una visitada)
		var discovered: Dictionary = {}
		for coord in _rooms.keys():
			if _rooms[coord]["visited"]:
				discovered[coord] = true
				for dv in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0)]:
					if _rooms.has(coord + dv):
						discovered[coord + dv] = true
		for k in discovered.keys():
			if not _rooms.has(k) or _rooms[k].get("hidden", false):
				discovered.erase(k)

		var area := Rect2(WALL_PAD, WALL_PAD, w - WALL_PAD * 2.0, (h * 0.62 - WALL_PAD - 4.0) if big else (h - WALL_PAD * 2.0))
		var map_center := area.get_center()
		var cell: Vector2 = BIG_CELL if big else BASE_CELL

		# Offsets rotados (con la cámara) y radio máximo para un encuadre estable
		var rotated: Dictionary = {}
		var max_r := 1.0
		var half_diag: float = 0.5 * sqrt(cell.x * cell.x + cell.y * cell.y)
		for coord in discovered.keys():
			var d: Vector2i = coord - _cur
			var ux := float(d.x * (cell.x + GAP))
			var uy := float(d.y * (cell.y + GAP))
			rotated[coord] = Vector2(ux * cos_y - uy * sin_y, ux * sin_y + uy * cos_y)
			max_r = maxf(max_r, sqrt(ux * ux + uy * uy) + half_diag)
		var fit: float = clampf(minf(area.size.x * 0.5, area.size.y * 0.5) / max_r, 0.5, 1.0)
		var cw: float = cell.x * fit
		var ch: float = cell.y * fit
		var pos: Dictionary = {}
		for coord in rotated.keys():
			pos[coord] = map_center + rotated[coord] * fit

		# Conexiones entre salas
		for coord in discovered.keys():
			for dv in [Vector2i(1, 0), Vector2i(0, 1)]:
				var nb: Vector2i = coord + dv
				if discovered.has(nb):
					draw_line(pos[coord], pos[nb], Color(0.55, 0.45, 0.35, 0.85), 2.0)

		# Salas (la actual se mantiene legible aunque el plano se encoja)
		for coord in discovered.keys():
			var r: Dictionary = _rooms[coord]
			var p: Vector2 = pos[coord]
			var rw := cw
			var rh := ch
			if coord == _cur and not big:
				rw = maxf(cw, 26.0)
				rh = maxf(ch, 18.0)
			var rect := Rect2(p - Vector2(rw, rh) * 0.5, Vector2(rw, rh))
			var col := _room_color(r)
			if not r["visited"]:
				col = col.darkened(0.45); col.a = 0.72
			draw_rect(rect, col)
			if coord == _cur:
				draw_rect(rect, Color(1.0, 0.92, 0.58, 1.0), false, 3.0 if big else 2.5)
			else:
				draw_rect(rect, Color(0.06, 0.04, 0.08, 0.9), false, 1.0)

		if big:
			# Radar dedicado de la sala actual (rotado con la cámara)
			var radar := Rect2((w - 196.0) * 0.5, area.end.y + 6.0, 196.0, 128.0)
			draw_rect(radar, Color(0.07, 0.055, 0.085, 0.96))
			draw_rect(radar, Color(0.62, 0.48, 0.26, 0.9), false, 1.5)
			draw_line(radar.get_center() - Vector2(radar.size.x * 0.5 - 5.0, 0), radar.get_center() + Vector2(radar.size.x * 0.5 - 5.0, 0), Color(0.5, 0.42, 0.3, 0.18), 1.0)
			draw_line(radar.get_center() - Vector2(0, radar.size.y * 0.5 - 5.0), radar.get_center() + Vector2(0, radar.size.y * 0.5 - 5.0), Color(0.5, 0.42, 0.3, 0.18), 1.0)
			_draw_room_radar(radar.get_center(), radar.size * 0.5 - Vector2(5.0, 5.0), 1.45, cos_y, sin_y)
			_draw_legend()
		else:
			var rs := Vector2(maxf(cw, 26.0), maxf(ch, 18.0))
			_draw_room_radar(pos[_cur], rs * 0.5 - Vector2(1.5, 1.5), 0.78, cos_y, sin_y)

	func _draw_room_radar(center: Vector2, half: Vector2, marker_scale: float, cos_y: float, sin_y: float) -> void:
		if main == null or not is_instance_valid(main.player):
			return
		var p = main.player
		var half_w: float = maxf(half.x, 3.0)
		var half_h: float = maxf(half.y, 3.0)
		var to_screen := func(wx: float, wz: float) -> Vector2:
			var sx: float = (wx * cos_y - wz * sin_y) * (half_w / Arena.HALF_X)
			var sy: float = (wx * sin_y + wz * cos_y) * (half_h / Arena.HALF_Z)
			return center + Vector2(sx, sy)
		# Enemigos
		for e in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(e) or not (e is Node3D):
				continue
			if e.get("is_dead") == true or e.get("is_dying") == true:
				continue
			var ep: Vector2 = to_screen.call(e.global_position.x, e.global_position.z)
			if ep.distance_to(center) > maxf(half_w, half_h) * 2.4:
				continue
			var is_boss: bool = e is BossAngel
			var rr: float = (3.4 if is_boss else 2.3) * marker_scale
			draw_circle(ep, rr + 0.9, Color(0.06, 0.0, 0.0, 0.9))
			draw_circle(ep, rr, Color(1.0, 0.26, 0.28) if is_boss else Color(1.0, 0.36, 0.30))
		# TNT y jarrones
		for n in main._obstacle_nodes:
			if not is_instance_valid(n) or n.is_queued_for_deletion():
				continue
			var kind: String = str(n.get_meta("obs_type", ""))
			if kind == "tnt":
				var tp: Vector2 = to_screen.call(n.global_position.x, n.global_position.z)
				var r: float = 2.2 * marker_scale
				draw_rect(Rect2(tp - Vector2(r + 0.9, r + 0.9), Vector2(r * 2.0 + 1.8, r * 2.0 + 1.8)), Color(0.06, 0.03, 0.0, 0.9))
				draw_rect(Rect2(tp - Vector2(r, r), Vector2(r * 2.0, r * 2.0)), Color(1.0, 0.56, 0.12))
			elif kind == "box" and n.has_meta("jar"):
				var jp: Vector2 = to_screen.call(n.global_position.x, n.global_position.z)
				draw_circle(jp, 2.4 * marker_scale + 0.8, Color(0.03, 0.07, 0.09, 0.9))
				draw_circle(jp, 1.8 * marker_scale, Color(0.30, 0.88, 0.95))
		# Pedestales / reliquias
		for ped in main._active_pedestals:
			var pp: Vector2 = to_screen.call(float(ped["pos"].x), float(ped["pos"].z))
			var dr: float = 2.6 * marker_scale
			draw_colored_polygon(PackedVector2Array([
				pp + Vector2(0, -dr - 0.8), pp + Vector2(dr + 0.8, 0), pp + Vector2(0, dr + 0.8), pp + Vector2(-dr - 0.8, 0)]), Color(0.08, 0.05, 0.02, 0.9))
			draw_colored_polygon(PackedVector2Array([
				pp + Vector2(0, -dr), pp + Vector2(dr, 0), pp + Vector2(0, dr), pp + Vector2(-dr, 0)]), Color(1.0, 0.86, 0.30))
		# Jugador: punto + flecha en la dirección en la que va / mira
		var ppos: Vector2 = to_screen.call(p.global_position.x, p.global_position.z)
		var heading: Vector2 = _last_heading
		var vel: Vector3 = p.velocity
		if Vector2(vel.x, vel.z).length() > 0.6:
			heading = Vector2(vel.x, vel.z).normalized()
		elif is_instance_valid(p.visuals):
			var vy: float = p.visuals.rotation.y
			heading = Vector2(sin(vy), cos(vy))
		if heading.length_squared() > 0.0001:
			_last_heading = heading.normalized()
		else:
			heading = _last_heading
		# Rotar la dirección al mismo espacio de pantalla que el mapa
		var hdir := Vector2(heading.x * cos_y - heading.y * sin_y, heading.x * sin_y + heading.y * cos_y)
		if hdir.length_squared() < 0.0001:
			hdir = Vector2(0.0, 1.0)
		hdir = hdir.normalized()
		var side := Vector2(-hdir.y, hdir.x)
		var pr: float = 3.2 * marker_scale
		var tip: Vector2 = ppos + hdir * pr * 1.85
		var bl: Vector2 = ppos - hdir * pr * 0.70 + side * pr * 0.85
		var br: Vector2 = ppos - hdir * pr * 0.70 - side * pr * 0.85
		draw_colored_polygon(PackedVector2Array([tip, bl, br]), Color(0.10, 0.06, 0.02, 0.95))
		var tip2: Vector2 = ppos + hdir * pr * 1.45
		var bl2: Vector2 = ppos - hdir * pr * 0.40 + side * pr * 0.55
		var br2: Vector2 = ppos - hdir * pr * 0.40 - side * pr * 0.55
		draw_colored_polygon(PackedVector2Array([tip2, bl2, br2]), Color(1.0, 0.95, 0.66))
		draw_circle(ppos, pr * 0.52, Color(1.0, 0.98, 0.86))
		if big:
			draw_arc(ppos, pr * (2.1 + sin(_pulse * 4.0) * 0.35), 0.0, TAU, 18, Color(1.0, 0.92, 0.58, 0.45), 1.5)

	func _draw_legend() -> void:
		var font := ThemeDB.fallback_font
		var y := size.y - 10.0
		var x := 16.0
		var txt_col := Color(0.90, 0.86, 0.76)
		draw_circle(Vector2(x + 4.0, y - 4.0), 4.0, Color(1.0, 0.36, 0.30))
		draw_string(font, Vector2(x + 12.0, y), "ENEMIGO", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, txt_col)
		x += 88.0
		draw_rect(Rect2(x, y - 8.0, 7.0, 7.0), Color(1.0, 0.56, 0.12))
		draw_string(font, Vector2(x + 11.0, y), "TNT", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, txt_col)
		x += 48.0
		draw_circle(Vector2(x + 4.0, y - 4.0), 3.6, Color(0.30, 0.88, 0.95))
		draw_string(font, Vector2(x + 12.0, y), "JARRÓN", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, txt_col)
		x += 70.0
		draw_colored_polygon(PackedVector2Array([Vector2(x + 4.0, y - 10.0), Vector2(x + 9.0, y - 4.5), Vector2(x + 4.0, y + 1.0), Vector2(x - 1.0, y - 4.5)]), Color(1.0, 0.86, 0.30))
		draw_string(font, Vector2(x + 12.0, y), "RELIQUIA", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, txt_col)
		x += 82.0
		draw_colored_polygon(PackedVector2Array([Vector2(x + 5.0, y - 11.0), Vector2(x + 10.0, y + 0.5), Vector2(x, y + 0.5)]), Color(1.0, 0.95, 0.66))
		draw_string(font, Vector2(x + 13.0, y), "TÚ  [M] Cerrar", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, txt_col)

class DefeatSparkleStar extends Node2D:
	var color: Color; var size: float
	func _init(c: Color = Color.WHITE, s: float = 16.0) -> void:
		color = c; size = s
	func _draw() -> void:
		var arm = size * 0.5
		draw_line(Vector2(-arm, 0), Vector2(arm, 0), color, 2.2)
		draw_line(Vector2(0, -arm), Vector2(0, arm), color, 2.2)
		var diag = arm * 0.45
		draw_line(Vector2(-diag, -diag), Vector2(diag, diag), color * 0.8, 1.4)
		draw_line(Vector2(-diag, diag), Vector2(diag, -diag), color * 0.8, 1.4)
		draw_rect(Rect2(-1.5, -1.5, 3, 3), Color.WHITE)

# ==============================================================================
# IRIS OVERLAY — obturador circular usando shader
# ==============================================================================
class _IrisOverlay extends ColorRect:
	# fundido a negro: radio 0 = negro, 0.8 = transparente
	func _ready() -> void:
		color = Color(0, 0, 0, 1)
	func set_radius(r: float) -> void:
		color.a = 1.0 - clampf(r / 0.8, 0.0, 1.0)

# ==============================================================================
# INTERACCIÓN CON PEDESTALES (tecla E) + ANIMACIÓN DE CARTAS
# ==============================================================================

func _show_interact_prompt(world_pos: Vector3) -> void:
	_interact_prompt_world_pos = world_pos
	_interact_prompt.visible = true

func _hide_interact_prompt() -> void:
	if is_instance_valid(_interact_prompt):
		_interact_prompt.visible = false

func _try_interact() -> void:
	if not is_instance_valid(player): return
	for i in range(_active_pedestals.size() - 1, -1, -1):
		var ped = _active_pedestals[i]
		if player.global_position.distance_to(ped["pos"]) < 2.4:
			_hide_interact_prompt()
			if ped["kind"] == "class_upgrade":
				_pickup_class_upgrade_pedestal(ped, i)
			elif ped["kind"] == "relic":
				_pickup_relic_pedestal(ped, i)
			break

func _pickup_class_upgrade_pedestal(ped: Dictionary, idx: int) -> void:
	rooms[current_coord]["reward_taken"] = true
	if is_instance_valid(ped["node"]):
		ped["node"].queue_free()
	_active_pedestals.remove_at(idx)
	player.apply_upgrade("more_damage")
	SoundManager.play_upgrade()
	var class_label := CharacterProfile.display_class_name(player.weapon_class_id).to_upper()
	_show_banner("✦ %s MEJORADA: +1 DAÑO ✦" % class_label, Color(0.96, 0.78, 0.38))
	enemies_left_label.text = "Cofre saqueado"

func _pickup_relic_pedestal(ped: Dictionary, idx: int) -> void:
	rooms[current_coord]["has_relic"] = false
	rooms[current_coord]["reward_taken"] = true
	if is_instance_valid(ped["node"]): ped["node"].queue_free()
	_active_pedestals.remove_at(idx)
	# Animación de cartas y luego mostrar el panel
	_show_card_animation()

func _show_card_animation() -> void:
	if _card_anim_active: return
	_card_anim_active = true
	if is_instance_valid(player): player.is_cinematic_frozen = true

	# Preparar las cartas (3) con variedad real y sin repetir las recién vistas
	var special: bool = str(rooms[current_coord]["type"]) in ["shrine", "secret"]
	var cards_data = UpgradePanel.pick_cards(player, 4, special)

	# Reusar el CanvasLayer pre-creado — solo limpiar cartas viejas y mostrar
	var cl = _card_layer
	# Limpiar pivots de cartas anteriores (mantener el CardBG)
	for child in cl.get_children():
		if child.name != "CardBG":
			child.queue_free()
	cl.visible = true
	# Mientras las cartas cubren y oscurecen la escena, bajar la resolución 3D
	# (0.55 -> 0.35) libera ~3 ms de GPU por frame y mantiene los 60 fps.
	var vp_win = get_viewport()
	_card_prev_3d_scale = vp_win.scaling_3d_scale
	if _card_prev_3d_scale > 0.36:
		vp_win.scaling_3d_scale = 0.35

	var bg = cl.get_node("CardBG") as ColorRect
	bg.color = Color(0.0, 0.0, 0.0, 0.0)
	var bg_tw = bg.create_tween()
	bg_tw.tween_property(bg, "color:a", 0.72, 0.22)

	var vp = get_viewport().get_visible_rect().size
	var card_w = 240.0; var card_h = 320.0
	var spacing = 12.0
	var total_w = card_w * 4 + spacing * 3
	var start_x = (vp.x - total_w) * 0.5
	var card_y = (vp.y - card_h) * 0.5

	# Título
	var title = Label.new()
	title.text = "★ RELIQUIA LEGENDARIA ★" if special else "— ELIGE TU RELIQUIA —"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.95, 0.84, 0.46))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	title.add_theme_constant_override("shadow_offset_y", 2)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2((vp.x - 500) * 0.5, card_y - 52)
	title.size = Vector2(500, 36)
	title.modulate.a = 0.0
	# z_index alto: dibuja el título DESPUÉS de las cartas. Si se dibuja antes que
	# las cartas sobre esta CanvasLayer, el renderer 2D en ANGLE pierde el batch y
	# el frame pasa de ~20 ms a ~29 ms (fps 31). Con z_index=10 se mantiene fluido.
	title.z_index = 10
	cl.add_child(title)
	var ttw = title.create_tween()
	ttw.tween_interval(0.18)
	ttw.tween_property(title, "modulate:a", 1.0, 0.20)

	# Crear cada carta en un frame separado para no spikear el CPU de golpe
	for ci in range(cards_data.size()):
		var data = cards_data[ci]
		var cx = start_x + ci * (card_w + spacing)
		_spawn_card_3d(cl, data, Vector2(cx, card_y), card_w, card_h, ci * 0.14)
		await get_tree().process_frame

func _spawn_card_3d(parent: CanvasLayer, data: Dictionary, pos: Vector2, w: float, h: float, delay: float) -> void:
	# PIVOT: solo para animación de escala/posición
	var pivot = Control.new()
	pivot.position = pos + Vector2(w * 0.5, h * 0.5)
	pivot.size = Vector2.ZERO
	parent.add_child(pivot)

	var number := int(round(delay / 0.14)) + 1
	var card: Control = preload("res://scripts/card_art.gd").make(data, number, _on_card_chosen.bind(data["id"], parent))
	card.position = Vector2(-w * 0.5, -h * 0.5)
	card.modulate.a = 0.0
	pivot.add_child(card)

	# Animación bounce-in
	pivot.scale = Vector2(0.0, 0.0)
	pivot.position.y += 55.0
	var target_y = pos.y + h * 0.5
	var tw = pivot.create_tween()
	tw.tween_interval(delay)
	tw.tween_property(card, "modulate:a", 1.0, 0.04)
	tw.parallel().tween_property(pivot, "scale",      Vector2(1.0, 1.0), 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(pivot, "position:y", target_y,          0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		pivot.set_meta("float_base_y", target_y)
		pivot.set_meta("float_phase", delay * 2.0)
		_floating_cards.append(pivot))

func _start_card_float(_pivot: Control, _base_y: float, _phase_offset: float) -> void:
	pass  # reemplazado por _process_cards

func _on_card_chosen(upgrade_id: String, card_layer: CanvasLayer) -> void:
	SoundManager.play_upgrade()
	if is_instance_valid(player):
		player.apply_upgrade(upgrade_id)
	# La carta elegida hace un bounce-out antes de que todo desaparezca
	var tw = create_tween()
	tw.set_parallel(true)
	for child in card_layer.get_children():
		if child is CanvasItem:
			# Escala a cero con bounce-out
			tw.tween_property(child, "scale", Vector2(0.0, 0.0), 0.28)\
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			tw.tween_property(child, "modulate:a", 0.0, 0.20)\
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func():
		# Limpiar pivots pero mantener el layer para la próxima vez
		for child in card_layer.get_children():
			if child.name != "CardBG":
				child.queue_free()
		card_layer.visible = false
		get_viewport().scaling_3d_scale = _card_prev_3d_scale
		var bg2 = card_layer.get_node_or_null("CardBG") as ColorRect
		if bg2: bg2.color = Color(0, 0, 0, 0)
		_card_anim_active = false
		_floating_cards.clear()
		if is_instance_valid(player): player.is_cinematic_frozen = false)

# ==============================================================================
# PRECALENTADO DE FUENTES — la 1ª vez que un Label muestra un glifo nuevo en un
# tamaño dado, Godot lo rasteriza y sube el atlas de fuente: cuesta 50-300 ms
# (medido con _tmp_case.gd) y causaba los tirones al entrar a un cuarto, al
# mostrar banners/cartas y al actualizar el HUD. Se calienta todo tras el iris
# cerrado durante el arranque.
# ==============================================================================
const _FONT_WARM_SIZES := [10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 22, 23, 26, 28, 30, 36, 42, 50]

func _build_font_warm_chars() -> String:
	var s := ""
	for c in range(32, 127):
		s += char(c)
	s += "¡¿ÁÉÍÓÚÜÑáéíóúüñ—–·•×≈«»←→─►☄⚙⚡✦°º"
	return s

func _boot_warmup_and_open() -> void:
	var hud = get_node_or_null("UI/HUD")
	var load_lbl: Label = null
	if hud:
		load_lbl = Label.new()
		load_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		load_lbl.text = "CARGANDO CALABOZO..."
		load_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		load_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		load_lbl.set_anchors_preset(Control.PRESET_CENTER)
		load_lbl.offset_left = -200; load_lbl.offset_right = 200
		load_lbl.offset_top = -30; load_lbl.offset_bottom = 30
		load_lbl.add_theme_font_size_override("font_size", 22)
		load_lbl.add_theme_color_override("font_color", Color(0.95, 0.84, 0.45))
		hud.add_child(load_lbl)

		var warm_chars := _build_font_warm_chars()
		var scratch := Label.new()
		scratch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		scratch.position = Vector2(0, 380)
		scratch.size = Vector2(1024, 80)
		scratch.text = ""
		hud.add_child(scratch)
		for sz in _FONT_WARM_SIZES:
			if not is_inside_tree(): return
			scratch.add_theme_font_size_override("font_size", int(sz))
			scratch.text = warm_chars
			await get_tree().process_frame
			if not is_inside_tree(): return
			await get_tree().process_frame
			if not is_inside_tree(): return
			scratch.text = ""
		scratch.queue_free()

	# Precalentar materiales 3D críticos
	var warmup_3d = Node3D.new()
	warmup_3d.name = "Warmup3D"
	add_child(warmup_3d)
	var beacon_mi = MeshInstance3D.new()
	var bm = BoxMesh.new(); bm.size = Vector3(1, 1, 1)
	beacon_mi.mesh = bm
	beacon_mi.material_override = PS2Materials.make_unshaded_unique(Color(0.95, 0.78, 0.28, 0.55), true)
	warmup_3d.add_child(beacon_mi)
	if is_instance_valid(player) and is_instance_valid(player.camera):
		beacon_mi.global_position = player.camera.global_position + player.camera.global_transform.basis.z * -3.0

	await get_tree().process_frame
	if not is_inside_tree(): return
	await get_tree().process_frame
	if not is_inside_tree(): return
	warmup_3d.queue_free()

	if is_instance_valid(load_lbl):
		load_lbl.queue_free()

	await get_tree().process_frame
	if not is_inside_tree(): return
	await get_tree().process_frame
	if not is_inside_tree(): return
	preload("res://scripts/perf.gd").merge_character(player)
	_do_iris_open()
	_play_intro()

func _play_intro() -> void:
	if is_instance_valid(_intro) and is_instance_valid(player) and player.visuals != null:
		_intro.player = player
		_intro.hud = get_node("UI")
		_ambient_on = SoundManager.play_ambient(4.0)
		_intro.start()
		await _intro.finished
	elif is_instance_valid(_intro):
		_intro.queue_free()
	# ya se puede jugar: cartel del piso, música y mejoras pendientes
	_show_floor_chain_sign("PISO 1: SUPERFICIE", "EL PATIO EXTERIOR")
	if not _ambient_on and not SoundManager.play_ambient(3.0) and SoundManager.play_dungeon_music():
		get_node("UI").add_child(preload("res://scripts/now_playing.gd").new())
	_run_ready = true

func _do_iris_open() -> void:
	set_meta("booted", true)   # avisa a la pantalla de carga que ya puede irse
	if not is_instance_valid(_iris_overlay): return
	var tw = create_tween()
	tw.tween_method(func(r: float): _iris_overlay.set_radius(r),
		0.0, 0.80, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _do_iris_close_then(callback: Callable) -> void:
	if not is_instance_valid(_iris_overlay):
		callback.call(); return
	var tw = create_tween()
	tw.tween_method(func(r: float): _iris_overlay.set_radius(r),
		0.80, 0.0, 0.40).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(callback)
