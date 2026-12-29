extends Control
class_name UpgradePanel

# ==============================================================================
# 12 RELIQUIAS / MODIFICADORES DARK FANTASY PS2 (Iconos 3D PNG pre-horneados)
# ==============================================================================

signal upgrade_selected(upgrade_id: String)

const ALL_UPGRADES = [
	{"id": "faster_attack", "tex_id": "icon_faster_attack", "tint": Color.WHITE, "category": "CADENCIA MALDITA", "color": Color("#88c4d8"), "title": "RITUAL RÁPIDO", "desc": "+16% Cadencia de Fuego.\nTus ataques azotan la oscuridad más rápido."},
	{"id": "more_damage", "tex_id": "icon_more_damage", "tint": Color.WHITE, "category": "SANGRE Y ACERO", "color": Color("#c8263b"), "title": "FURIA CARMESÍ", "desc": "+1 Daño por proyectil.\nDesgarra la carne de la jauría con más fuerza."},
	{"id": "multishot", "tex_id": "icon_multishot", "tint": Color.WHITE, "category": "PACTO TRIPLE", "color": Color("#a864b8"), "title": "TRÍADA PROFANA", "desc": "+1 Proyectil en abanico.\nLibera ráfagas malditas más amplias."},
	{"id": "move_speed", "tex_id": "icon_move_speed", "tint": Color.WHITE, "category": "AGILIDAD SOMBRÍA", "color": Color("#d49b38"), "title": "PASO ESPECTRAL", "desc": "+15% Velocidad de movimiento.\nEsquiva el juicio como una sombra."},
	{"id": "heal_and_hp", "tex_id": "icon_heal_and_hp", "tint": Color.WHITE, "category": "VITALIDAD ANTIGUA", "color": Color("#5aa469"), "title": "ELIXIR DE SANGRE", "desc": "+3 Vida Máxima y restaura +5 Salud.\nRenueva el vigor de tu alma."},
	{"id": "pogo_shield", "tex_id": "icon_pogo_shield", "tint": Color.WHITE, "category": "RELIQUIA SAGRADA", "color": Color("#dec07a"), "title": "ÉGIDA DE CENIZA", "desc": "+0.38s de Invulnerabilidad.\nVelo protector tras recibir castigo."},
	{"id": "homing_shots", "tex_id": "icon_multishot", "tint": Color(1.0, 0.72, 1.0), "category": "BRUJERÍA", "color": Color("#d66ef2"), "title": "SELLO BUSCADOR", "desc": "Tus proyectiles curvan levemente hacia enemigos cercanos.\n(+Teledirigido suave, -35% Daño)"},
	{"id": "piercing_shots", "tex_id": "icon_more_damage", "tint": Color(0.85, 0.92, 1.0), "category": "ACERO MALDITO", "color": Color("#9ec4e8"), "title": "LANZA MALDITA", "desc": "+1 Perforación.\nTus disparos atraviesan a un enemigo extra."},
	{"id": "vampiric_fang", "tex_id": "icon_heal_and_hp", "tint": Color(1.0, 0.45, 0.55), "category": "PACTO DE SANGRE", "color": Color("#e0405a"), "title": "COLMILLO VAMPÍRICO", "desc": "Cada 6 perros abatidos recuperas +1 de Salud.\nAliméntate de la jauría."},
	{"id": "dash_nova", "tex_id": "icon_move_speed", "tint": Color(0.55, 0.95, 1.0), "category": "TORMENTA", "color": Color("#46e6ff"), "title": "ESTALLIDO DE DASH", "desc": "Al esquivar liberas un anillo de 6 notas malditas.\nConvierte tu defensa en ataque."},
	{"id": "bullet_size", "tex_id": "icon_pogo_shield", "tint": Color(1.0, 0.78, 0.42), "category": "COLOSO", "color": Color("#f0a83a"), "title": "ECOS GIGANTES", "desc": "+32% Tamaño de proyectil y +1 Daño.\nImpactos mucho más fáciles de conectar."},
	{"id": "crit_pact", "tex_id": "icon_faster_attack", "tint": Color(1.0, 0.88, 0.35), "category": "FORTUNA OSCURA", "color": Color("#ffd146"), "title": "PACTO CRÍTICO", "desc": "+22% Probabilidad de golpe crítico (2× daño).\nProyectiles dorados devastadores."},
	# Modificadores específicos por arma
	{"id": "guitar_chord_echo", "weapon": "guitar", "tex_id": "icon_faster_attack", "tint": Color(0.45, 0.95, 1.0), "category": "MOD. GUITARRA", "color": Color("#38e8ff"), "title": "ACORDE ECO", "desc": "+1 Nota extra por rasgueo y +12% Cadencia.\n(Solo Guitarra Profana)"},
	{"id": "guitar_amp_wave", "weapon": "guitar", "tex_id": "icon_more_damage", "tint": Color(0.55, 0.90, 1.0), "category": "MOD. GUITARRA", "color": Color("#38e8ff"), "title": "AMPLIFICADOR ABISAL", "desc": "+1 Daño y +25% Tamaño en tus notas.\n(Solo Guitarra Profana)"},
	{"id": "crossbow_heavy_bolt", "weapon": "crossbow", "tex_id": "icon_more_damage", "tint": Color(0.95, 0.88, 0.72), "category": "MOD. BALLESTA", "color": Color("#f0dec0"), "title": "VIROTE DE PLOMO", "desc": "+2 Daño y +1 Perforación en tus virotes.\n(Solo Ballesta de Hueso)"},
	{"id": "crossbow_double_string", "weapon": "crossbow", "tex_id": "icon_multishot", "tint": Color(0.95, 0.88, 0.72), "category": "MOD. BALLESTA", "color": Color("#f0dec0"), "title": "DOBLE CUERDA", "desc": "Dispara +1 virote paralelo adicional.\n(Solo Ballesta de Hueso)"},
	{"id": "staff_arcane_burst", "weapon": "staff", "tex_id": "icon_multishot", "tint": Color(0.88, 0.45, 1.0), "category": "MOD. BÁCULO", "color": Color("#d66ef2"), "title": "SALVA DE CENIZA", "desc": "+2 Orbes arcanos en abanico por lanzamiento.\n(Solo Báculo de Ceniza)"},
	{"id": "staff_curse_siphon", "weapon": "staff", "tex_id": "icon_faster_attack", "tint": Color(0.92, 0.50, 1.0), "category": "MOD. BÁCULO", "color": Color("#d66ef2"), "title": "SIFÓN MALDITO", "desc": "+18% Crítico y +20% Velocidad de orbe.\n(Solo Báculo de Ceniza)"},
	{"id": "shotgun_choke", "weapon": "bell_shotgun", "tex_id": "icon_multishot", "tint": Color(1.0, 0.52, 0.30), "category": "MOD. ESCOPETA", "color": Color("#ff6838"), "title": "ESTRANGULADOR", "desc": "+3 Perdigones y dispersión más cerrada.\n(Solo Escopeta de Campana)"},
	{"id": "shotgun_shrapnel", "weapon": "bell_shotgun", "tex_id": "icon_more_damage", "tint": Color(1.0, 0.52, 0.30), "category": "MOD. ESCOPETA", "color": Color("#ff6838"), "title": "METRALLA CONSAGRADA", "desc": "+1 Perforación y +45% alcance de disparo.\n(Solo Escopeta de Campana)"},
	# Reliquias de NEGRO (cuerpo a cuerpo)
	{"id": "negro_longer_claws", "negro": true, "tex_id": "icon_more_damage", "tint": Color(0.4, 1.0, 0.5), "category": "MOD. NEGRO", "color": Color("#22cc44"), "title": "GARRAS LARGAS", "desc": "+0.6 Rango de zarpazo.\nTus garras alcanzan más lejos."},
	{"id": "negro_poison_claws", "negro": true, "tex_id": "icon_heal_and_hp", "tint": Color(0.3, 1.0, 0.4), "category": "MOD. NEGRO", "color": Color("#22cc44"), "title": "VENENO SOMBRÍO", "desc": "Zarpazos envenenan: 3 ticks de 1 daño.\nEl veneno corroe desde adentro."},
	{"id": "negro_wave_power", "negro": true, "tex_id": "icon_multishot", "tint": Color(0.3, 1.0, 0.4), "category": "MOD. NEGRO", "color": Color("#22cc44"), "title": "ONDA DEVASTADORA", "desc": "+2 Daño a la onda de media luna.\nLa oscuridad se expande con más fuerza."},
	{"id": "negro_double_swipe", "negro": true, "tex_id": "icon_faster_attack", "tint": Color(0.4, 1.0, 0.5), "category": "MOD. NEGRO", "color": Color("#22cc44"), "title": "ZARPAZO DOBLE", "desc": "Cada ataque golpea dos veces.\nDoble hitbox, doble carnicería."},
	{"id": "negro_vamp_claws", "negro": true, "tex_id": "icon_heal_and_hp", "tint": Color(0.5, 1.0, 0.6), "category": "MOD. NEGRO", "color": Color("#22cc44"), "title": "GARRAS VAMPÍRICAS", "desc": "Mata 6 perros = +1 Vida.\nAbsorbe la esencia de tus víctimas."},
	{"id": "negro_faster_slash", "negro": true, "tex_id": "icon_faster_attack", "tint": Color(0.4, 1.0, 0.5), "category": "MOD. NEGRO", "color": Color("#22cc44"), "title": "FURIA SOMBRÍA", "desc": "-20% Cooldown de zarpazo.\nAtaca antes de que reaccionen."},
	# Modificadores de DIAMANTE (encantamientos estilo Minecraft, moderados)
	{"id": "diamond_sharpness", "diamond": true, "tex_id": "icon_more_damage", "tint": Color(0.45, 0.95, 1.0), "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "title": "FILO DE DIAMANTE", "desc": "+1 Daño del espadazo.\nCada tajo corta más profundo. (Máx. 2)"},
	{"id": "diamond_knockback", "diamond": true, "tex_id": "icon_multishot", "tint": Color(0.45, 0.95, 1.0), "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "title": "EMPUJE DE DIAMANTE", "desc": "+30% Retroceso al golpear.\nTus espadazos empujan más lejos. (Máx. 2)"},
	{"id": "diamond_haste", "diamond": true, "tex_id": "icon_faster_attack", "tint": Color(0.45, 0.95, 1.0), "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "title": "PRISA DEL MINERO", "desc": "-12% Recarga del espadazo.\nVuelve a atacar antes. (Única vez)"},
	{"id": "diamond_sweep", "diamond": true, "tex_id": "icon_pogo_shield", "tint": Color(0.45, 0.95, 1.0), "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "title": "BARRIDO DE DIAMANTE", "desc": "+0.5 Alcance del espadazo.\nTu arco barre un poco más lejos. (Única vez)"},
	{"id": "diamond_thorns", "diamond": true, "tex_id": "icon_heal_and_hp", "tint": Color(0.45, 0.95, 1.0), "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "title": "ESPINAS DE DIAMANTE", "desc": "Devuelve 1 de daño a quien te golpee cuerpo a cuerpo.\nTu armadura castiga al osado. (Única vez)"},
]

static var _icon_cache: Dictionary = {}
@onready var cards_container: HBoxContainer = $Center/VBox/CardsContainer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

static func get_icon_tex(tex_id: String) -> Texture2D:
	if _icon_cache.has(tex_id):
		return _icon_cache[tex_id]
	var p = "res://assets/icons/%s.png" % tex_id
	var t: Texture2D = load(p) if ResourceLoader.exists(p) else SpriteFactory.get_tex(tex_id)
	_icon_cache[tex_id] = t
	return t

# Construye el pool de reliquias validas para el personaje/arma actual.
# Lo usan tanto el panel de pedestales como la animacion de cartas de main.gd,
# para que ambos ofrezcan exactamente las mismas opciones.
static func build_pool(p) -> Array:
	var pool: Array = ALL_UPGRADES.duplicate()
	if not is_instance_valid(p):
		return pool
	var char_id: String = p.character_id
	var cur_w: String = p.current_weapon
	var owned_mods: Array = p.owned_weapon_mods
	var is_negro: bool = char_id == "negro"
	var is_diamond: bool = char_id == "diamond"
	var projectile_only: Array = ["faster_attack", "more_damage", "multishot", "homing_shots", "piercing_shots", "bullet_size", "crit_pact", "dash_nova"]
	pool = pool.filter(func(item):
		if item.has("diamond"):
			# Mods de Diamond: solo con Diamond y respetando sus topes
			if not is_diamond: return false
			match item["id"]:
				"diamond_sharpness": return p._dia_bonus_dmg < 2
				"diamond_knockback": return p._dia_knockback_mult < 1.68
				"diamond_haste": return not p._dia_haste_owned
				"diamond_sweep": return p._dia_sweep_bonus < 0.5
				"diamond_thorns": return not p._dia_thorns
			return true
		if item.has("negro"):
			# Solo mostrar mods de negro cuando se juega como negro
			# y solo una vez el double_swipe / poison
			if not is_negro: return false
			if item["id"] == "negro_double_swipe" and p.negro_claw_count >= 2: return false
			if item["id"] == "negro_poison_claws" and p.negro_poison_on_hit: return false
			return true
		if item.has("weapon"):
			if char_id in ["pelu", "negro", "diamond"]:
				return false
			return item["weapon"] == cur_w and not (item["id"] in owned_mods)
		# Upgrades generales: excluir las de proyectil para negro
		if is_negro and item["id"] in ["multishot", "homing_shots", "piercing_shots", "bullet_size", "crit_pact", "dash_nova"]:
			return false
		# Diamond es cuerpo a cuerpo: excluir mejoras exclusivas de proyectiles
		if is_diamond and item["id"] in projectile_only:
			return false
		return true
	)
	if p.multishot_count >= 3:
		pool = pool.filter(func(item): return item["id"] != "multishot")
	if p.has_dash_nova:
		pool = pool.filter(func(item): return item["id"] != "dash_nova")
	if p.homing_bonus >= 0.40:
		pool = pool.filter(func(item): return item["id"] != "homing_shots")
	return pool

func show_upgrades() -> void:
	for child in cards_container.get_children():
		child.queue_free()

	var pool = build_pool(Main.player_ref)
	pool.shuffle()
	var selected_pool = pool.slice(0, 3)

	for data in selected_pool:
		cards_container.add_child(_create_card(data))

	visible = true
	get_tree().paused = true

func _create_card(data: Dictionary) -> PanelContainer:
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(252, 336)
	var card_col: Color = data["color"]

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.065, 0.048, 0.072, 0.98)
	style.set_border_width_all(3)
	style.border_color = card_col.darkened(0.15)
	style.set_corner_radius_all(2)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.72)
	style.shadow_size = 10
	panel.add_theme_stylebox_override("panel", style)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 9)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(vbox)

	var cat_label = Label.new()
	cat_label.text = "— %s —" % data["category"]
	cat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cat_label.add_theme_font_size_override("font_size", 10)
	cat_label.modulate = card_col
	vbox.add_child(cat_label)

	var icon_box = PanelContainer.new()
	icon_box.custom_minimum_size = Vector2(66, 66)
	icon_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var icon_style = StyleBoxFlat.new()
	icon_style.bg_color = Color(0.035, 0.025, 0.04, 0.95)
	icon_style.set_border_width_all(2)
	icon_style.border_color = Color(0.72, 0.56, 0.24, 0.85)
	icon_style.set_corner_radius_all(2)
	icon_box.add_theme_stylebox_override("panel", icon_style)

	var tex_rect = TextureRect.new()
	tex_rect.custom_minimum_size = Vector2(54, 54)
	tex_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tex_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex_rect.modulate = data.get("tint", Color.WHITE)
	tex_rect.texture = get_icon_tex(data["tex_id"])
	icon_box.add_child(tex_rect)
	vbox.add_child(icon_box)

	var title_label = Label.new()
	title_label.text = data["title"]
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_font_size_override("font_size", 17)
	title_label.add_theme_color_override("font_color", Color(0.95, 0.89, 0.74))
	title_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	title_label.add_theme_constant_override("shadow_offset_y", 2)
	vbox.add_child(title_label)

	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 2)
	sep.color = Color(0.72, 0.56, 0.24, 0.45)
	vbox.add_child(sep)

	var desc_label = Label.new()
	desc_label.text = data["desc"]
	desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.add_theme_font_size_override("font_size", 12)
	desc_label.add_theme_color_override("font_color", Color(0.84, 0.79, 0.70))
	vbox.add_child(desc_label)

	var spacer = Control.new(); spacer.custom_minimum_size = Vector2(0, 6); vbox.add_child(spacer)

	var btn = Button.new()
	btn.text = "CONSAGRAR"
	btn.custom_minimum_size = Vector2(172, 38)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_size_override("font_size", 13)

	var btn_normal = StyleBoxFlat.new()
	btn_normal.bg_color = Color(0.11, 0.06, 0.08, 0.98)
	btn_normal.set_border_width_all(2)
	btn_normal.border_color = Color(0.80, 0.62, 0.26, 0.9)
	btn_normal.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("normal", btn_normal)

	var btn_hover = StyleBoxFlat.new()
	btn_hover.bg_color = Color(0.62, 0.10, 0.18, 0.98)
	btn_hover.set_border_width_all(2)
	btn_hover.border_color = Color(0.98, 0.86, 0.50)
	btn_hover.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("hover", btn_hover)
	btn.add_theme_color_override("font_color", Color(0.95, 0.88, 0.72))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.86))

	var btn_id = data["id"]
	btn.pressed.connect(func(): _on_card_selected(btn_id))
	vbox.add_child(btn)
	return panel

func _on_card_selected(id: String) -> void:
	visible = false
	get_tree().paused = false
	SoundManager.play_upgrade()
	upgrade_selected.emit(id)
