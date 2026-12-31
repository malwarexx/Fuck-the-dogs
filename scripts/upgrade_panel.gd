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
	{"id": "cat_x0", "for": ["cat"], "symbol": "corazon", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "BALADA SANADORA", "desc": "Recuperas 1 de vida cada 30 s."},
	{"id": "cat_x1", "for": ["cat"], "symbol": "escudo", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "MURO DE SONIDO", "desc": "Al recibir daño, hieres a los enemigos cercanos."},
	{"id": "cat_x2", "for": ["cat"], "symbol": "nieve", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "RITMO PESADO", "desc": "18% de frenar al enemigo golpeado."},
	{"id": "cat_x3", "for": ["cat"], "symbol": "rayo", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "ACOPLE", "desc": "18% de que el golpe salte a otro enemigo."},
	{"id": "cat_x4", "for": ["cat"], "symbol": "rayo", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "DEDOS VELOCES", "desc": "Atacas un 10% más rápido."},
	{"id": "pelu_x0", "for": ["pelu"], "symbol": "corazon", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "RONRONEO", "desc": "Recuperas 1 de vida cada 30 s."},
	{"id": "pelu_x1", "for": ["pelu"], "symbol": "escudo", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "LOMO ERIZADO", "desc": "Al recibir daño, hieres a los enemigos cercanos."},
	{"id": "pelu_x2", "for": ["pelu"], "symbol": "nieve", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "PELUSA PEGAJOSA", "desc": "18% de frenar al enemigo golpeado."},
	{"id": "pelu_x3", "for": ["pelu"], "symbol": "rayo", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "ESTÁTICA SALTARINA", "desc": "18% de que el golpe salte a otro enemigo."},
	{"id": "pelu_x4", "for": ["pelu"], "symbol": "rayo", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "PATITAS INQUIETAS", "desc": "Atacas un 10% más rápido."},
	{"id": "negro_x0", "for": ["negro"], "symbol": "corazon", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "CARNE MALDITA", "desc": "Recuperas 1 de vida cada 30 s."},
	{"id": "negro_x1", "for": ["negro"], "symbol": "escudo", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "AURA CORTANTE", "desc": "Al recibir daño, hieres a los enemigos cercanos."},
	{"id": "negro_x2", "for": ["negro"], "symbol": "nieve", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "TERROR HELADO", "desc": "18% de frenar al enemigo golpeado."},
	{"id": "negro_x3", "for": ["negro"], "symbol": "rayo", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "RELÁMPAGO NEGRO", "desc": "18% de que el golpe salte a otro enemigo."},
	{"id": "negro_x4", "for": ["negro"], "symbol": "bota", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "SED DE ZARPAS", "desc": "Te mueves más rápido."},
	{"id": "diamond_x0", "for": ["diamond"], "symbol": "corazon", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "REGENERACIÓN", "desc": "Recuperas 1 de vida cada 30 s."},
	{"id": "diamond_x1", "for": ["diamond"], "symbol": "escudo", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "PETO CON PÚAS", "desc": "Al recibir daño, hieres a los enemigos cercanos."},
	{"id": "diamond_x2", "for": ["diamond"], "symbol": "nieve", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "ENCANTO DE HIELO", "desc": "18% de frenar al enemigo golpeado."},
	{"id": "diamond_x3", "for": ["diamond"], "symbol": "rayo", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "CANALIZACIÓN", "desc": "18% de que el golpe salte a otro enemigo."},
	{"id": "diamond_x4", "for": ["diamond"], "symbol": "bota", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "FARO DE PRISA", "desc": "Te mueves más rápido."},
	{"id": "mago_x0", "for": ["mago"], "symbol": "corazon", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "SIESTA ARCANA", "desc": "Recuperas 1 de vida cada 30 s."},
	{"id": "mago_x1", "for": ["mago"], "symbol": "escudo", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "RUNA ESPEJO", "desc": "Al recibir daño, hieres a los enemigos cercanos."},
	{"id": "mago_x2", "for": ["mago"], "symbol": "nieve", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "ESCARCHA DULCE", "desc": "18% de frenar al enemigo golpeado."},
	{"id": "mago_x3", "for": ["mago"], "symbol": "rayo", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "RAYO EN CADENA", "desc": "18% de que el golpe salte a otro enemigo."},
	{"id": "mago_x4", "for": ["mago"], "symbol": "bota", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "PLUMA ÁGIL", "desc": "Te mueves más rápido."},
	{"id": "catknight_x0", "for": ["catknight"], "symbol": "corazon", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "VOTO DE VIDA", "desc": "Recuperas 1 de vida cada 30 s."},
	{"id": "catknight_x1", "for": ["catknight"], "symbol": "escudo", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "REPRESALIA", "desc": "Al recibir daño, hieres a los enemigos cercanos."},
	{"id": "catknight_x2", "for": ["catknight"], "symbol": "nieve", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "ESTOCADA GÉLIDA", "desc": "18% de frenar al enemigo golpeado."},
	{"id": "catknight_x3", "for": ["catknight"], "symbol": "rayo", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "FILO RESONANTE", "desc": "18% de que el golpe salte a otro enemigo."},
	{"id": "catknight_x4", "for": ["catknight"], "symbol": "escudo", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "GUARDIA FÉRREA", "desc": "Más tiempo invulnerable al recibir daño."},
	{"id": "cat_o0", "for": ["cat"], "symbol": "corazon", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "AFINADO", "desc": "+1 daño mientras tienes la vida completa."},
	{"id": "cat_o1", "for": ["cat"], "symbol": "bota", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "PASO DE BAILE", "desc": "El dash se recarga 25% más rápido."},
	{"id": "cat_o2", "for": ["cat"], "symbol": "bota", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "SUBIDÓN", "desc": "Cada baja te acelera 2.5 s."},
	{"id": "cat_o3", "for": ["cat"], "symbol": "espada", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "ACORDE MAYOR", "desc": "Cada 5º golpe hace +3 de daño."},
	{"id": "cat_o4", "for": ["cat"], "symbol": "reloj", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "OVACIÓN", "desc": "Cada baja carga más tu especial."},
	{"id": "cat_o5", "for": ["cat"], "symbol": "garra", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "EUFORIA", "desc": "Tras una baja: +1 daño por 3 s."},
	{"id": "cat_o6", "for": ["cat"], "symbol": "escudo", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "TELÓN DE ACERO", "desc": "Cada 25 s un escudo aguanta un golpe."},
	{"id": "cat_o7", "for": ["cat"], "symbol": "orbes", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "ONDA GRAVE", "desc": "Cada 6 s dañas a los enemigos cercanos."},
	{"id": "cat_o8", "for": ["cat"], "symbol": "rayo", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "DESLIZADA SONORA", "desc": "Tu dash daña a los enemigos cercanos."},
	{"id": "cat_o9", "for": ["cat"], "symbol": "calavera", "category": "MOD. GATILLO", "color": Color("#e8b84a"), "tint": Color("#e8b84a"), "tex_id": "icon_more_damage", "title": "ROCKSTAR SUICIDA", "desc": "+2 daño, pero -2 de vida máxima."},
	{"id": "pelu_o0", "for": ["pelu"], "symbol": "corazon", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "PANZA LLENA", "desc": "+1 daño mientras tienes la vida completa."},
	{"id": "pelu_o1", "for": ["pelu"], "symbol": "bota", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "BRINCO ÁGIL", "desc": "El dash se recarga 25% más rápido."},
	{"id": "pelu_o2", "for": ["pelu"], "symbol": "bota", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "ZOOMIES", "desc": "Cada baja te acelera 2.5 s."},
	{"id": "pelu_o3", "for": ["pelu"], "symbol": "espada", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "QUINTO ZARPAZO", "desc": "Cada 5º golpe hace +3 de daño."},
	{"id": "pelu_o4", "for": ["pelu"], "symbol": "reloj", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "SUEÑITO", "desc": "Cada baja carga más tu especial."},
	{"id": "pelu_o5", "for": ["pelu"], "symbol": "garra", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "MODO TRAVIESO", "desc": "Tras una baja: +1 daño por 3 s."},
	{"id": "pelu_o6", "for": ["pelu"], "symbol": "escudo", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "CAPULLO DE PELO", "desc": "Cada 25 s un escudo aguanta un golpe."},
	{"id": "pelu_o7", "for": ["pelu"], "symbol": "orbes", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "MAULLIDO SÓNICO", "desc": "Cada 6 s dañas a los enemigos cercanos."},
	{"id": "pelu_o8", "for": ["pelu"], "symbol": "rayo", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "EMBESTIDA PELUDA", "desc": "Tu dash daña a los enemigos cercanos."},
	{"id": "pelu_o9", "for": ["pelu"], "symbol": "calavera", "category": "MOD. PELU", "color": Color("#ff9ac8"), "tint": Color("#ff9ac8"), "tex_id": "icon_more_damage", "title": "GATO DE CRISTAL", "desc": "+2 daño, pero -2 de vida máxima."},
	{"id": "negro_o0", "for": ["negro"], "symbol": "corazon", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "CUERPO PERFECTO", "desc": "+1 daño mientras tienes la vida completa."},
	{"id": "negro_o1", "for": ["negro"], "symbol": "bota", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "SOMBRA VELOZ", "desc": "El dash se recarga 25% más rápido."},
	{"id": "negro_o2", "for": ["negro"], "symbol": "bota", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "CAZA NOCTURNA", "desc": "Cada baja te acelera 2.5 s."},
	{"id": "negro_o3", "for": ["negro"], "symbol": "espada", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "QUINTA SOMBRA", "desc": "Cada 5º golpe hace +3 de daño."},
	{"id": "negro_o4", "for": ["negro"], "symbol": "reloj", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "ENERGÍA MALDITA", "desc": "Cada baja carga más tu especial."},
	{"id": "negro_o5", "for": ["negro"], "symbol": "garra", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "SED DE SANGRE", "desc": "Tras una baja: +1 daño por 3 s."},
	{"id": "negro_o6", "for": ["negro"], "symbol": "escudo", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "VELO OSCURO", "desc": "Cada 25 s un escudo aguanta un golpe."},
	{"id": "negro_o7", "for": ["negro"], "symbol": "orbes", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "DOMINIO MENOR", "desc": "Cada 6 s dañas a los enemigos cercanos."},
	{"id": "negro_o8", "for": ["negro"], "symbol": "rayo", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "PASO CORTANTE", "desc": "Tu dash daña a los enemigos cercanos."},
	{"id": "negro_o9", "for": ["negro"], "symbol": "calavera", "category": "MOD. NEGRO", "color": Color("#22cc44"), "tint": Color("#22cc44"), "tex_id": "icon_more_damage", "title": "PACTO PROHIBIDO", "desc": "+2 daño, pero -2 de vida máxima."},
	{"id": "diamond_o0", "for": ["diamond"], "symbol": "corazon", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "ARMADURA ENTERA", "desc": "+1 daño mientras tienes la vida completa."},
	{"id": "diamond_o1", "for": ["diamond"], "symbol": "escudo", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "BOTAS LIGERAS", "desc": "Más tiempo invulnerable al recibir daño."},
	{"id": "diamond_o2", "for": ["diamond"], "symbol": "bota", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "POCIÓN DE PRISA", "desc": "Cada baja te acelera 2.5 s."},
	{"id": "diamond_o3", "for": ["diamond"], "symbol": "espada", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "GOLPE CARGADO", "desc": "Cada 5º golpe hace +3 de daño."},
	{"id": "diamond_o4", "for": ["diamond"], "symbol": "reloj", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "ENCANTADOR", "desc": "Cada baja carga más tu especial."},
	{"id": "diamond_o5", "for": ["diamond"], "symbol": "garra", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "POCIÓN DE FUERZA", "desc": "Tras una baja: +1 daño por 3 s."},
	{"id": "diamond_o6", "for": ["diamond"], "symbol": "escudo", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "TÓTEM PROTECTOR", "desc": "Cada 25 s un escudo aguanta un golpe."},
	{"id": "diamond_o7", "for": ["diamond"], "symbol": "orbes", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "FARO DAÑINO", "desc": "Cada 6 s dañas a los enemigos cercanos."},
	{"id": "diamond_o8", "for": ["diamond"], "symbol": "rayo", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "CAÍDA PESADA", "desc": "Tu salto daña a los enemigos cercanos."},
	{"id": "diamond_o9", "for": ["diamond"], "symbol": "calavera", "category": "MOD. DIAMANTE", "color": Color("#5fe6f0"), "tint": Color("#5fe6f0"), "tex_id": "icon_more_damage", "title": "CAÑÓN DE CRISTAL", "desc": "+2 daño, pero -2 de vida máxima."},
	{"id": "mago_o0", "for": ["mago"], "symbol": "corazon", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "MENTE SERENA", "desc": "+1 daño mientras tienes la vida completa."},
	{"id": "mago_o1", "for": ["mago"], "symbol": "bota", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "PARPADEO", "desc": "El dash se recarga 25% más rápido."},
	{"id": "mago_o2", "for": ["mago"], "symbol": "bota", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "AIRE DE MAGIA", "desc": "Cada baja te acelera 2.5 s."},
	{"id": "mago_o3", "for": ["mago"], "symbol": "espada", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "QUINTA RUNA", "desc": "Cada 5º golpe hace +3 de daño."},
	{"id": "mago_o4", "for": ["mago"], "symbol": "reloj", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "SABIDURÍA", "desc": "Cada baja carga más tu especial."},
	{"id": "mago_o5", "for": ["mago"], "symbol": "garra", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "SOBRECARGA", "desc": "Tras una baja: +1 daño por 3 s."},
	{"id": "mago_o6", "for": ["mago"], "symbol": "escudo", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "BARRERA ARCANA", "desc": "Cada 25 s un escudo aguanta un golpe."},
	{"id": "mago_o7", "for": ["mago"], "symbol": "orbes", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "ONDA DE MANÁ", "desc": "Cada 6 s dañas a los enemigos cercanos."},
	{"id": "mago_o8", "for": ["mago"], "symbol": "rayo", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "SALTO ÍGNEO", "desc": "Tu dash daña a los enemigos cercanos."},
	{"id": "mago_o9", "for": ["mago"], "symbol": "calavera", "category": "MOD. CHOCOLATE", "color": Color("#b07848"), "tint": Color("#b07848"), "tex_id": "icon_more_damage", "title": "PACTO DEL GRIMORIO", "desc": "+2 daño, pero -2 de vida máxima."},
	{"id": "catknight_o0", "for": ["catknight"], "symbol": "corazon", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "PORTE IMPECABLE", "desc": "+1 daño mientras tienes la vida completa."},
	{"id": "catknight_o1", "for": ["catknight"], "symbol": "bota", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "JUEGO DE PIES", "desc": "El dash se recarga 25% más rápido."},
	{"id": "catknight_o2", "for": ["catknight"], "symbol": "bota", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "CARGA NOBLE", "desc": "Cada baja te acelera 2.5 s."},
	{"id": "catknight_o3", "for": ["catknight"], "symbol": "espada", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "QUINTA ESTOCADA", "desc": "Cada 5º golpe hace +3 de daño."},
	{"id": "catknight_o4", "for": ["catknight"], "symbol": "reloj", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "GLORIA", "desc": "Cada baja carga más tu especial."},
	{"id": "catknight_o5", "for": ["catknight"], "symbol": "garra", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "FERVOR", "desc": "Tras una baja: +1 daño por 3 s."},
	{"id": "catknight_o6", "for": ["catknight"], "symbol": "escudo", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "ÉGIDA", "desc": "Cada 25 s un escudo aguanta un golpe."},
	{"id": "catknight_o7", "for": ["catknight"], "symbol": "orbes", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "AURA DEL STAND", "desc": "Cada 6 s dañas a los enemigos cercanos."},
	{"id": "catknight_o8", "for": ["catknight"], "symbol": "rayo", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "PASO DE DUELO", "desc": "Tu dash daña a los enemigos cercanos."},
	{"id": "catknight_o9", "for": ["catknight"], "symbol": "calavera", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "tint": Color("#8fb8ff"), "tex_id": "icon_more_damage", "title": "JURAMENTO FINAL", "desc": "+2 daño, pero -2 de vida máxima."},
	# Nuevas cartas compartidas por categoría: A DISTANCIA (Gatillo, Pelu, Chocolate)
	{"id": "ranged_velocity", "for": ["cat", "pelu", "mago"], "symbol": "flecha", "category": "MOD. A DISTANCIA", "color": Color("#6ad6ff"), "title": "BALÍSTICA ARCANA", "desc": "+30% Velocidad de proyectil y +1 Daño.\nGolpes rápidos antes de que se muevan."},
	{"id": "ranged_ricochet", "for": ["cat", "pelu", "mago"], "symbol": "orbes", "category": "MOD. A DISTANCIA", "color": Color("#c87dff"), "title": "REBOTE INFERNAL", "desc": "Tus disparos rebotan 1 vez en las paredes.\nNingún rincón es seguro."},
	{"id": "ranged_split", "for": ["cat", "pelu", "mago"], "symbol": "estrella", "category": "MOD. A DISTANCIA", "color": Color("#ff9c48"), "title": "ESQUIRLAS", "desc": "30% de partirse en 2 mini-disparos al impactar.\nLluvia caótica sobre la jauría."},
	# Nuevas cartas compartidas por categoría: CUERPO A CUERPO (Negro, Diamond, Catknight)
	{"id": "melee_cleave", "for": ["negro", "diamond", "catknight"], "symbol": "espada", "category": "MOD. CUERPO A CUERPO", "color": Color("#ff6e54"), "title": "TAJO AMPLIO", "desc": "+22% Alcance y +1 Daño cuerpo a cuerpo.\nCorta a toda la fila de un solo golpe."},
	{"id": "melee_momentum", "for": ["negro", "diamond", "catknight"], "symbol": "bota", "category": "MOD. CUERPO A CUERPO", "color": Color("#ffd166"), "title": "INERCIA LETAL", "desc": "Cada baja recarga tu ataque y acelera 2 s.\nEncadena bajas sin detenerte."},
	{"id": "melee_guard_counter", "for": ["negro", "diamond", "catknight"], "symbol": "escudo", "category": "MOD. CUERPO A CUERPO", "color": Color("#7ce8c8"), "title": "RIPOSTE DE ACERO", "desc": "+1 Vida máx. y onda de 4 daño al recibir golpe.\nConvierte tu defensa en castigo."},
	# Nuevas cartas exclusivas por personaje (1 extra para cada gato)
	{"id": "cat_bass_drop", "for": ["cat"], "symbol": "nota", "category": "MOD. GATILLO", "color": Color("#38e8ff"), "title": "BAJO SÍSMICO", "desc": "Cada baja recorta 0.35 s el dash y +1 daño cerca.\nRetumba hasta los huesos."},
	{"id": "pelu_triple_hair", "for": ["pelu"], "symbol": "bomba", "category": "MOD. PELU", "color": Color("#ff8ac4"), "title": "BOLA DE PELO REAL", "desc": "El 3er mordisco lanza 2 ondas en abanico.\nDoble arcada, doble gloria."},
	{"id": "negro_night_step", "for": ["negro"], "symbol": "garra", "category": "MOD. NEGRO", "color": Color("#3fdc6a"), "title": "SALTO DE GATO", "desc": "+2 Daño de onda y doble carga de Hakai por golpe.\nLa noche le pertenece."},
	{"id": "diamond_netherite", "for": ["diamond"], "symbol": "espada", "category": "MOD. DIAMANTE", "color": Color("#6e48b8"), "title": "TEMPLE NETHERITA", "desc": "+2 Daño de espada y +2 de vida máxima.\nForjado en lo más hondo."},
	{"id": "mago_double_ink", "for": ["mago"], "symbol": "libro", "category": "MOD. CHOCOLATE", "color": Color("#c89aff"), "title": "PLUMA DE ÉTER", "desc": "+1 Orbe extra y +15% tamaño en tus runas.\nCaligrafía devastadora."},
	{"id": "knight_royal_guard", "for": ["catknight"], "symbol": "espada", "category": "MOD. CATKNIGHT", "color": Color("#8fb8ff"), "title": "ESTANDARTE REAL", "desc": "+2 Daño al barrido final y +15% velocidad de ataque.\nEl orgullo de la orden."},
]

static var _icon_cache: Dictionary = {}
static var _seen_this_run: Array[String] = []
static var _last_offer: Array[String] = []
@onready var cards_container: HBoxContainer = $Center/VBox/CardsContainer

static func reset_run_history() -> void:
	_seen_this_run.clear()
	_last_offer.clear()
	randomize()

# Elige 3 mejoras SIN repetir la oferta anterior y priorizando cartas no vistas en esta partida.
# Además intenta incluir al menos 1 carta Rara/Épica/Legendaria para que se note toda la variedad.
static func pick_three(p) -> Array:
	var pool: Array = build_pool(p)
	if pool.size() <= 3:
		return pool

	var unseen: Array = []
	for item in pool:
		var id: String = item["id"]
		if not (id in _seen_this_run) and not (id in _last_offer):
			unseen.append(item)

	if unseen.size() < 3:
		# Si ya casi viste las +40 cartas del personaje, reinicia el ciclo sin repetir la última tanda
		_seen_this_run.clear()
		unseen.clear()
		for item in pool:
			if not (item["id"] in _last_offer):
				unseen.append(item)
		if unseen.size() < 3:
			unseen = pool.duplicate()

	var rarity := preload("res://scripts/rarity.gd")
	var rare_pool: Array = []
	var common_pool: Array = []
	for item in unseen:
		var t: Dictionary = rarity.of(item["id"])
		if t["stars"] >= 2:
			rare_pool.append(item)
		else:
			common_pool.append(item)

	var picked: Array = []
	var picked_ids: Array[String] = []
	# Garantizar al menos 1 carta especial (Rara/Épica/Legendaria) cuando haya disponibles
	if not rare_pool.is_empty():
		var special := rarity.pick(rare_pool, 1)
		if not special.is_empty():
			picked.append(special[0])
			picked_ids.append(special[0]["id"])
	# Completar hasta 3 mezclando todo el resto no visto
	var rest: Array = []
	for item in unseen:
		if not (item["id"] in picked_ids):
			rest.append(item)
	rest.shuffle()
	while picked.size() < 3 and not rest.is_empty():
		var chosen: Dictionary = rest.pop_back()
		picked.append(chosen)
		picked_ids.append(chosen["id"])

	picked.shuffle()
	_last_offer = picked_ids.duplicate()
	for id in picked_ids:
		if not (id in _seen_this_run):
			_seen_this_run.append(id)
	return picked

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
	var is_ranged: bool = char_id in ["cat", "pelu", "mago"]
	var ranged_shared: Array = ["multishot", "homing_shots", "piercing_shots", "bullet_size"]
	var universal: Array = ["move_speed", "heal_and_hp", "pogo_shield", "vampiric_fang", "faster_attack", "more_damage", "crit_pact", "dash_nova"]
	pool = pool.filter(func(item):
		if item.has("for"):
			return char_id in item["for"] and not p.perks.has(item["id"])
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
			if not is_negro: return false
			if item["id"] == "negro_double_swipe" and p.negro_claw_count >= 2: return false
			if item["id"] == "negro_poison_claws" and p.negro_poison_on_hit: return false
			return true
		if item.has("weapon"):
			if char_id != "cat":
				return false
			return item["weapon"] == cur_w and not (item["id"] in owned_mods)
		if item["id"] in ranged_shared:
			return is_ranged
		if item["id"] in universal:
			return true
		return char_id == "cat"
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

	var selected_pool = pick_three(Main.player_ref)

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
