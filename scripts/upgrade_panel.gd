extends Control
class_name UpgradePanel

# ==============================================================================
# 12 RELIQUIAS / MODIFICADORES DARK FANTASY PS2 (Iconos 3D PNG pre-horneados)
# ==============================================================================

signal upgrade_selected(upgrade_id: String)

const ALL_UPGRADES = [
	{"id": "room_heal", "for": ["cat", "pelu", "negro", "diamond", "mago", "catknight"], "symbol": "pez", "category": "DESCANSO", "color": Color("#6fd67a"), "title": "ATÚN DE VICTORIA", "desc": "+1 Salud al limpiar cada sala.\nUna lata abollada que sabe a gloria."},
	{"id": "second_wind", "for": ["cat", "pelu", "negro", "diamond", "mago", "catknight"], "symbol": "calavera", "category": "SIETE VIDAS", "color": Color("#ffd166"), "title": "OTRA VIDA", "desc": "Una vez: en vez de morir quedas con 4 de salud.\nTe quedan seis, no las malgastes."},
	{"id": "pelu_heavy", "for": ["pelu"], "symbol": "bomba", "category": "MOD. PELU", "color": Color("#ff8ac4"), "title": "PELOTA DENSA", "desc": "+1 Daño en tus bolas de pelo.\nCompactada con meses de odio."},
	{"id": "pelu_rapid", "for": ["pelu"], "symbol": "rayo", "category": "MOD. PELU", "color": Color("#ff8ac4"), "title": "TOS NERVIOSA", "desc": "+18% Cadencia de bolas de pelo.\nCof, cof, cof."},
	{"id": "pelu_bomb", "for": ["pelu"], "symbol": "estrella", "category": "MOD. PELU", "color": Color("#ff8ac4"), "title": "PELO EXPLOSIVO", "desc": "Los perros explotan al morir.\nNo preguntes qué comió."},
	{"id": "pelu_sticky", "for": ["pelu"], "symbol": "nieve", "category": "MOD. PELU", "color": Color("#ff8ac4"), "title": "BABA PEGAJOSA", "desc": "20% de ralentizar al golpear.\nAsqueroso y muy útil."},
	{"id": "pelu_nap", "for": ["pelu"], "symbol": "reloj", "category": "MOD. PELU", "color": Color("#ff8ac4"), "title": "SUEÑO LIGERO", "desc": "La siesta carga bastante más rápido.\nSiempre lista para dormir."},
	{"id": "pelu_fish", "for": ["pelu"], "symbol": "colmillo", "category": "MOD. PELU", "color": Color("#ff8ac4"), "title": "MORDISQUEO", "desc": "Cada 12 golpes recuperas 1 de salud.\nPicotear entre comidas."},
	{"id": "negro_fury", "for": ["negro"], "symbol": "garra", "category": "MOD. NEGRO", "color": Color("#3fdc6a"), "title": "FURIA CERCANA", "desc": "+1 Daño a perros pegados a ti.\nDe cerca no perdona."},
	{"id": "negro_reaper", "for": ["negro"], "symbol": "calavera", "category": "MOD. NEGRO", "color": Color("#3fdc6a"), "title": "REMATE SOMBRÍO", "desc": "Los perros con menos de 25% de vida caen.\nLa sombra cobra sus deudas."},
	{"id": "negro_battery", "for": ["negro"], "symbol": "rayo", "category": "MOD. NEGRO", "color": Color("#3fdc6a"), "title": "ENERGÍA PROHIBIDA", "desc": "El Hakai carga bastante más rápido.\nSe le erizan los bigotes."},
	{"id": "quick_draw", "for": ["diamond"], "symbol": "flecha", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "title": "CARGA RÁPIDA", "desc": "El arco sale cada 2 espadazos.\nEncantamiento de manos veloces."},
	{"id": "big_arrow", "for": ["diamond"], "symbol": "flecha", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "title": "PODER V", "desc": "Tus flechas hacen 16 de daño.\nAntes hacían 10."},
	{"id": "diamond_gapple", "for": ["diamond"], "symbol": "manzana", "category": "MOD. DIAMANTE", "color": Color("#ffcf3f"), "title": "COSECHA DORADA", "desc": "La ultimate da 4 manzanas.\nEl árbol estaba generoso."},
	{"id": "diamond_hunger", "for": ["diamond"], "symbol": "manzana", "category": "MOD. DIAMANTE", "color": Color("#ffcf3f"), "title": "HAMBRE VORAZ", "desc": "La ultimate carga con 35 golpes.\nSiempre hay hambre."},
	{"id": "diamond_chew", "for": ["diamond"], "symbol": "colmillo", "category": "MOD. DIAMANTE", "color": Color("#ffcf3f"), "title": "MORDISCO VELOZ", "desc": "Comes las manzanas casi el doble de rápido.\nSin masticar."},
	{"id": "mago_ink", "for": ["mago"], "symbol": "libro", "category": "MOD. CHOCOLATE", "color": Color("#b98cff"), "title": "TINTA INFINITA", "desc": "+1 disparo por cada runa de ataque.\nLa pluma no se seca."},
	{"id": "mago_circle", "for": ["mago"], "symbol": "orbes", "category": "MOD. CHOCOLATE", "color": Color("#b98cff"), "title": "CÍRCULO MAYOR", "desc": "Tus círculos son más grandes y duran más.\nTrazado con mucha paciencia."},
	{"id": "mago_bookmark", "for": ["mago"], "symbol": "reloj", "category": "MOD. CHOCOLATE", "color": Color("#b98cff"), "title": "MARCAPÁGINAS", "desc": "Los círculos recargan en 10 s.\nYa no pierde la página."},
	{"id": "mago_frost", "for": ["mago"], "symbol": "nieve", "category": "MOD. CHOCOLATE", "color": Color("#9ee8ff"), "title": "ESCARCHA ARCANA", "desc": "20% de ralentizar al golpear.\nEl tomo exhala frío."},
	{"id": "mago_burst", "for": ["mago"], "symbol": "bomba", "category": "MOD. CHOCOLATE", "color": Color("#b98cff"), "title": "ECO VOLÁTIL", "desc": "Los perros explotan al morir.\nLa magia sobrante estalla."},
	{"id": "mago_sniper", "for": ["mago"], "symbol": "estrella", "category": "MOD. CHOCOLATE", "color": Color("#b98cff"), "title": "OJO ASTRAL", "desc": "+1 Daño a perros lejanos.\nVe más allá del sombrero."},
	{"id": "knight_reflex", "for": ["catknight"], "symbol": "reloj", "category": "MOD. CATKNIGHT", "color": Color("#6ea8ff"), "title": "ESTOQUE PACIENTE", "desc": "La ráfaga recarga en 7 s.\nRespira, apunta, pincha."},
	{"id": "knight_stabs", "for": ["catknight"], "symbol": "espada", "category": "MOD. CATKNIGHT", "color": Color("#6ea8ff"), "title": "MIL ESTOCADAS", "desc": "La ráfaga suma 8 estocadas.\nDejó de contarlas."},
	{"id": "knight_lance", "for": ["catknight"], "symbol": "flecha", "category": "MOD. CATKNIGHT", "color": Color("#6ea8ff"), "title": "FLORETE LARGO", "desc": "Tus estocadas y barridos llegan más lejos.\nEl tamaño sí importa."},
	{"id": "knight_edge", "for": ["catknight"], "symbol": "espada", "category": "MOD. CATKNIGHT", "color": Color("#6ea8ff"), "title": "ACERO BENDITO", "desc": "+1 Daño de tu stand.\nAfilado en la capilla."},
	{"id": "knight_blood", "for": ["catknight"], "symbol": "colmillo", "category": "MOD. CATKNIGHT", "color": Color("#ff6a7a"), "title": "ORDEN CARMESÍ", "desc": "Cada 12 golpes recuperas 1 de salud.\nUn juramento antiguo."},
	{"id": "knight_execute", "for": ["catknight"], "symbol": "calavera", "category": "MOD. CATKNIGHT", "color": Color("#6ea8ff"), "title": "TOUCHÉ FINAL", "desc": "Los perros con menos de 25% de vida caen.\nSin piedad en el duelo."},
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
	{"id": "cat_stage", "for": ["cat"], "symbol": "estrella", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "DUEÑO DEL ESCENARIO", "desc": "+1 daño a enemigos con vida completa."},
	{"id": "cat_solo", "for": ["cat"], "symbol": "espada", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "SOLO FINAL", "desc": "+2 daño cuando te quedan 3 de vida o menos."},
	{"id": "cat_fans", "for": ["cat"], "symbol": "corazon", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "CLUB DE FANS", "desc": "8% de curar 1 de vida al matar."},
	{"id": "cat_vinyl", "for": ["cat"], "symbol": "bomba", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "VINILO EXPLOSIVO", "desc": "18% de que la baja explote."},
	{"id": "cat_tempo", "for": ["cat"], "symbol": "bota", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "BUEN TEMPO", "desc": "Te mueves más rápido."},
	{"id": "pelu_fluff", "for": ["pelu"], "symbol": "corazon", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "SÚPER ESPONJOSO", "desc": "+3 de vida máxima."},
	{"id": "pelu_claws", "for": ["pelu"], "symbol": "garra", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "UÑITAS AFILADAS", "desc": "20% de hacer +2 de daño."},
	{"id": "pelu_cuddle", "for": ["pelu"], "symbol": "escudo", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "ABRAZO CERCANO", "desc": "+1 daño a enemigos cercanos."},
	{"id": "pelu_yawn", "for": ["pelu"], "symbol": "reloj", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "GRAN BOSTEZO", "desc": "Cada baja carga 2 de Siesta."},
	{"id": "pelu_dodge", "for": ["pelu"], "symbol": "bota", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "CAE DE PIE", "desc": "Más tiempo invulnerable al recibir daño."},
	{"id": "negro_shadow", "for": ["negro"], "symbol": "bota", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "PASO DE SOMBRA", "desc": "Te mueves mucho más rápido."},
	{"id": "negro_hide", "for": ["negro"], "symbol": "escudo", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "PIEL MALDITA", "desc": "+4 de vida máxima."},
	{"id": "negro_pounce", "for": ["negro"], "symbol": "garra", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "ACECHO", "desc": "+1 daño a enemigos con vida completa."},
	{"id": "negro_rage", "for": ["negro"], "symbol": "calavera", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "ÚLTIMA VIDA", "desc": "+2 daño con 3 de vida o menos."},
	{"id": "negro_void", "for": ["negro"], "symbol": "orbes", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "VACÍO VORAZ", "desc": "20% de que la baja explote."},
	{"id": "diamond_heart", "for": ["diamond"], "symbol": "corazon", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "CORAZÓN EXTRA", "desc": "+3 de vida máxima."},
	{"id": "diamond_crit", "for": ["diamond"], "symbol": "espada", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "GOLPE CRÍTICO", "desc": "22% de hacer +2 de daño."},
	{"id": "diamond_looting", "for": ["diamond"], "symbol": "manzana", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "SAQUEO", "desc": "10% de curar 1 de vida al matar."},
	{"id": "diamond_xp", "for": ["diamond"], "symbol": "orbes", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "ORBES DE XP", "desc": "Cada baja carga 2 del especial."},
	{"id": "diamond_tnt", "for": ["diamond"], "symbol": "bomba", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "CARGA DE TNT", "desc": "18% de que la baja explote."},
	{"id": "mago_tea", "for": ["mago"], "symbol": "corazon", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "CHOCOLATE CALIENTE", "desc": "+3 de vida máxima."},
	{"id": "mago_slippers", "for": ["mago"], "symbol": "bota", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "PANTUFLAS MÁGICAS", "desc": "Te mueves más rápido."},
	{"id": "mago_arcane", "for": ["mago"], "symbol": "estrella", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "CHISPA CRÍTICA", "desc": "20% de hacer +2 de daño."},
	{"id": "mago_ward", "for": ["mago"], "symbol": "escudo", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "GUARDA RÚNICA", "desc": "Más tiempo invulnerable al recibir daño."},
	{"id": "mago_siphon", "for": ["mago"], "symbol": "libro", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "SIFÓN DE ALMAS", "desc": "8% de curar 1 de vida al matar."},
	{"id": "knight_armor", "for": ["catknight"], "symbol": "escudo", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "ARMADURA DORADA", "desc": "+4 de vida máxima."},
	{"id": "knight_dash", "for": ["catknight"], "symbol": "bota", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "PASO ELEGANTE", "desc": "Te mueves más rápido."},
	{"id": "knight_duel", "for": ["catknight"], "symbol": "espada", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "DUELISTA", "desc": "+1 daño a enemigos cercanos."},
	{"id": "knight_crit", "for": ["catknight"], "symbol": "estrella", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "PUNTA CERTERA", "desc": "22% de hacer +2 de daño."},
	{"id": "knight_charge", "for": ["catknight"], "symbol": "reloj", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "HONOR", "desc": "Cada baja recorta 1 s la Ráfaga."},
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
	var everyone: Array = ["move_speed", "heal_and_hp", "pogo_shield"]
	pool = pool.filter(func(item):
		if item.has("for"):
			return char_id in item["for"] and not p.perks.has(item["id"])
		# las reliquias de disparo y de armas son solo del Gatillo Guerrero
		if not item.has("negro") and not item.has("diamond") and not item["id"] in everyone and char_id != "cat":
			return false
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

	for i in selected_pool.size():
		var id: String = selected_pool[i]["id"]
		cards_container.add_child(preload("res://scripts/card_art.gd").make(selected_pool[i], i + 1, _on_card_selected.bind(id)))

	visible = true
	get_tree().paused = true

func _on_card_selected(id: String) -> void:
	visible = false
	get_tree().paused = false
	SoundManager.play_upgrade()
	upgrade_selected.emit(id)
