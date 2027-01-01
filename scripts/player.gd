extends CharacterBody3D
class_name Player

const DiaFx = preload("res://scripts/dia_fx.gd")
const DIA_SWORD_SCENE: PackedScene = preload("res://scenes/diamond_sword.tscn")
const DIA_SHIELD_SCENE: PackedScene = preload("res://scenes/diamond_shield.tscn")

# ==============================================================================
# JUGADOR 3D: GATO GUERRERO PS2 (FÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â­sica de capa, brazos/patitas, 4 armas, 12 reliquias)
# ==============================================================================

signal hp_changed(current_hp: int, max_hp: int)
signal hp_precise_changed(exact_hp: float, max_hp: int)
signal player_died()
signal weapon_changed(weapon_id: String, unlocked: Array)
signal pelu_state_changed(charge: int, max_charge: int, is_sleeping: bool, sleep_left: float)
signal cat_laser_charge_changed(charge: int, max_charge: int, is_active: bool)
signal negro_state_changed(charge: int, max_charge: int, is_active: bool)

# ==============================================================================
# PERSONAJES SELECCIONABLES (MenÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Âº principal -> Player.selected_character)
# ==============================================================================
const CHARACTERS = {
	"cat":     {"name": "GATO GUERRERO",  "desc": "Gato de la guitarra profana. 4 armas y reliquias."},
	"pelu":    {"name": "PELU",           "desc": "Gata calico esponjosa. Bolas de pelo lentas; cada 3er ataque muerde más fuerte."},
	"negro":   {"name": "NEGRO",          "desc": "Gato negro de las sombras. Zarpazo cuerpo a cuerpo; cada 3er golpe lanza una media luna."},
	"catknight": {"name": "CATKNIGHT", "desc": "Gatito normal... con un stand de esgrima."},
	"mago":    {"name": "CHOCOLATE", "desc": "Dibuja runas en su grimorio y combínalas."},
	"diamond": {"name": "DIAMOND", "desc": "Gato acorazado. [Click]: Espadazo (3 dmg + retroceso). [Shift]: Escudo — bloquea todos los proyectiles."},
}
static var selected_character: String = "cat"
static var selected_weapon_class: String = "guitar"

const PELU_BASIC_CD: float = 0.85
const PELU_CHARGE_MAX: int = 45
const PELU_SLEEP_DURATION: float = 3.0
const PELU_HEAL_PER_BASIC: float = 0.1
const PELU_BITE_EVERY: int = 3
const PELU_CHOMP_ANIM_DUR: float = 0.30
const PELU_THIRD_DMG_MULT: int = 3
const PELU_BITE_RADIUS: float = 4.2
const PELU_ULT_RADIUS: float = 26.0
const PELU_ULT_DOT: float = -0.96
const PELU_ULT_DAMAGE: int = 34
const PELU_ULT_BOSS_DAMAGE: int = 7

# Especial del Gato Guerrero: RAYO LÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂSER desde la guitarra (45 hits -> Click Derecho)
const CAT_LASER_CHARGE_MAX: int = 45
const CAT_LASER_DURATION: float = 3.0
const CAT_LASER_DPS: float = 22.0        # daÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â±o por segundo a cada enemigo en el haz
const CAT_LASER_BOSS_DPS: float = 5.5    # DPS reducido al jefe
const CAT_LASER_RANGE: float = 32.0
const CAT_LASER_TURN_SPEED: float = 6.0  # rad/s ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â giro mÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡s ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡gil

# NEGRO: zarpazo C2C + onda de media luna + Hakai
const NEGRO_SLASH_CD: float = 0.42
const NEGRO_SLASH_DMG: int = 2
const NEGRO_SLASH_RANGE: float = 4.8
const NEGRO_WAVE_DMG: int = 3
const NEGRO_WAVE_EVERY: int = 3
const NEGRO_HAKAI_CHARGE_MAX: int = 50
const NEGRO_HAKAI_DURATION: float = 2.0
const NEGRO_HAKAI_DPS: float = 110.0
const NEGRO_HAKAI_BOSS_DPS: float = 24.0
const NEGRO_HAKAI_RANGE: float = 36.0
const NEGRO_HAKAI_TURN_SPEED: float = 8.0
# NEGRO: sweep de garras pixelado (misma tecnica que el arco de DIAMOND, en verde)
const NEGRO_CLAW_DUR: float     = 0.34   # duracion del barrido de garras (8 frames)
const NEGRO_CLAW_FRAMES: int    = 8
const NEGRO_CLAW_CELL_W: int    = 34     # 32 de ancho + 1px de margen por lado
const NEGRO_CLAW_CELL_H: int    = 22     # 20 de alto + 1px de margen por lado
const NEGRO_CLAW_SCALE: float   = 4.8    # ancho del quad: cubre el alcance del zarpazo (4.8)
const NEGRO_CLAW_FORWARD: float = 2.85   # centro del quad hacia el frente (las garras salen a distancia)
const NEGRO_CLAW_HEIGHT: float  = 1.00   # altura del plano del barrido
# Fotogramas del sweep de 3 garras (32x20, '#'=menta claro, 'g'=verde NEGRO): 3 arcos
# anidados que barren de derecha a izquierda, como el sweep attack de Minecraft.
const NEGRO_CLAW_SWEEP_ART: Array = [
	[
		"................................",
		"................................",
		"......................g#........",
		".......................g##......",
		"........................gg#.....",
		"..........................g#....",
		"......................g#...g#...",
		".......................g##..gg..",
		"........................gg#.....",
		"..........................g#....",
		"......................g#...g#...",
		".......................g##..gg..",
		"........................gg#.....",
		"..........................g#....",
		"...........................gg...",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
	],
	[
		"............########............",
		"..........##gggggggg##..........",
		"........g#gg........gg##........",
		".........g............gg##......",
		"............########....gg#.....",
		"..........##gggggggg##....g#....",
		"........g#gg........gg##...g#...",
		".........g............gg##..gg..",
		"............########....gg#.....",
		"..........##gggggggg##....g#....",
		"........g#gg........gg##...g#...",
		".........g............gg##..gg..",
		"........................gg#.....",
		"..........................g#....",
		"...........................gg...",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
	],
	[
		"............########............",
		"..........##gggggggg##..........",
		"........##gg........gg##........",
		"......##gg............gg##......",
		".....#gg....########....gg#.....",
		"....#g....##gggggggg##....g#....",
		"...gg...##gg........gg##...g#...",
		"......##gg............gg##..g#..",
		".....#gg....########....gg#..gg.",
		"....#g....##gggggggg##....g#....",
		"...gg...##gg........gg##...g#...",
		"......##gg............gg##..gg..",
		".....#gg................gg#.....",
		"....#g....................g#....",
		"...gg......................gg...",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
	],
	[
		"............########............",
		"..........##gggggggg##..........",
		"........##gg........gg##........",
		"......##gg............gg##......",
		".....#gg....########....gg#.....",
		"....#g....##gggggggg##....g#....",
		"...#g...##gg........gg##...g#...",
		"..#g..##gg............gg##..g#..",
		".gg..#gg....########....gg#..gg.",
		"....#g....##gggggggg##....g#....",
		"...#g...##gg........gg##...g#...",
		"..gg..##gg............gg##..gg..",
		".....#gg................gg#.....",
		"....#g....................g#....",
		"...gg......................gg...",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
	],
	[
		"............########............",
		"..........##gggggggg##..........",
		"........##gg........gg##........",
		"......##gg............gg#g......",
		".....#gg....########....g.......",
		"....#g....##gggggggg##..........",
		"...#g...##gg........gg##........",
		"..#g..##gg............gg#g......",
		".gg..#gg....########....g.......",
		"....#g....##gggggggg##..........",
		"...#g...##gg........gg##........",
		"..gg..##gg............gg#g......",
		".....#gg................g.......",
		"....#g..........................",
		"...gg...........................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
	],
	[
		"............#####g..............",
		"..........##ggggg...............",
		"........##gg....................",
		"......##gg......................",
		".....#gg....#####g..............",
		"....#g....##ggggg...............",
		"...#g...##gg....................",
		"..#g..##gg......................",
		".gg..#gg....#####g..............",
		"....#g....##ggggg...............",
		"...#g...##gg....................",
		"..gg..##gg......................",
		".....#gg........................",
		"....#g..........................",
		"...gg...........................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
	],
	[
		"................................",
		"................................",
		"........#g......................",
		"......##g.......................",
		".....#gg........................",
		"....#g..........................",
		"...#g...#g......................",
		"..#g..##g.......................",
		".gg..#gg........................",
		"....#g..........................",
		"...#g...#g......................",
		"..gg..##g.......................",
		".....#gg........................",
		"....#g..........................",
		"...gg...........................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
	],
	[
		"................................",
		"................................",
		"................................",
		"................................",
		".....g..........................",
		"....#...........................",
		"...#g...........................",
		"..#g............................",
		".gg..g..........................",
		"....#...........................",
		"...#g...........................",
		"..gg............................",
		".....g..........................",
		"....#...........................",
		"...gg...........................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
	],
]

# DIAMOND: espada y escudo
const DIA_SLASH_CD: float    = 0.55   # cooldown entre espadazos
const DIA_SLASH_DMG: int     = 3
const DIA_SLASH_MIN_DOT: float = -0.3  # arco de ~215 grados (antes 180)
const DIA_CRIT_MULT: float = 1.5       # critico al golpear cayendo, como en Minecraft
const DIA_BLOCK: float = 1.2           # tamaño de un "bloque" en el juego
const DIA_TICK: float = 0.05           # Minecraft: 20 ticks por segundo
const DIA_SLASH_RANGE: float = 4.8    # alcance medio (reducido un poco)
const DIA_KNOCKBACK: float   = 7.0    # impulso de retroceso enemigo (~0.82 unidades)
const DIA_HURT_FLASH_DUR: float = 0.38  # tinte rojo al recibir dano (estilo Minecraft)
const DIA_HURT_KB_SPEED: float  = 9.0   # impulso de retroceso del jugador al recibir dano
const DIA_HURT_KB_DECAY: float  = 34.0  # friccion del retroceso (~1.2 unidades)
# Modificadores de Diamond (encantamientos estilo Minecraft, moderados)
const DIA_KB_MOD_MULT: float    = 1.30  # Empuje de Diamante: +30% retroceso
const DIA_HASTE_CD_MULT: float  = 0.88  # Prisa del Minero: -12% recarga
const DIA_THORNS_DMG: int       = 1     # Espinas: dano devuelto al atacante cuerpo a cuerpo
const DIA_THORNS_RANGE: float   = 2.8   # solo atacantes cuerpo a cuerpo cercanos
const DIA_SWEEP_DUR: float     = 0.30  # duracion del arco pixelado (8 frames)
const DIA_SWEEP_FRAMES: int    = 8
const DIA_SWEEP_CELL: int      = 34    # 32x32 + 1px de margen por lado
const DIA_SWEEP_SCALE: float   = 4.5  # ancho del quad (el arco ocupa 10/32 de alto)
const DIA_SWEEP_FORWARD: float = 0.0  # desplazamiento del centro del quad hacia el frente (arco a media distancia)
const DIA_SWEEP_HEIGHT: float  = 0.35  # altura del plano del arco
const DIA_SWING_DUR: float     = 0.28  # duracion del swing (debe coincidir con _dia_process_swing)
# Fotogramas del sweep attack de Minecraft 1.21.4 (32x32, filas 11..20, '#'=blanco puro, 'g'=gris rosado)
const DIA_SWEEP_ART: Array = [
	[
		"................................",
		"......................#g........",
		".......................###g.....",
		"........................g###g...",
		"..........................###g..",
		"...........................###g.",
		"............................###.",
		".............................##.",
		"..............................#.",
		"..............................g.",
	],
	[
		"............g######g............",
		"........g##############g........",
		".............g############g.....",
		".................g##########g...",
		".....................g#######g..",
		".........................g####g.",
		"............................###.",
		".............................##.",
		"..............................#.",
		"..............................g.",
	],
	[
		"............g#####gg............",
		"........gg############gg........",
		".....g####################g.....",
		"...g########################g...",
		"..g...............gg#########g..",
		".g......................gg####g.",
		"............................###.",
		".............................g#.",
		"..............................#.",
		"..............................g.",
	],
	[
		"............gg####gg............",
		"........gg############gg........",
		".....gg##################gg.....",
		"...g########################g...",
		"..g#######gggggggggggg#######g..",
		".g####gg................gg####g.",
		".##g........................g##.",
		".#g..........................g#.",
		".#............................#.",
		".g............................g.",
	],
	[
		"............g#####gg............",
		"........g############gg.........",
		".....g##################g.......",
		"...g#####################g......",
		"..g#####g............g####g.....",
		".g###g..................#g......",
		".##g............................",
		".#g.............................",
		".#..............................",
		".g..............................",
	],
	[
		"............g######g............",
		"........gg#############g........",
		".....g#######gg.................",
		"...g######gg....................",
		"..#####gg.......................",
		".g###g..........................",
		".##g............................",
		".#g.............................",
		".#..............................",
		".g..............................",
	],
	[
		"............gggg................",
		"........g##g....................",
		".....g###g......................",
		"...g###g........................",
		"..g###..........................",
		".g###...........................",
		".##g............................",
		".#g.............................",
		".#..............................",
		".g..............................",
	],
	[
		"................................",
		"................................",
		"................................",
		".......g........................",
		".....gg.........................",
		"...#gg..........................",
		"..#g............................",
		".##.............................",
		".#..............................",
		".g..............................",
	],
]
const DIA_BLOCK_PUSHBACK: float = 2.5 # cuÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡nto empuja al jugador al bloquear

@export var base_speed: float = 9.5
@export var focus_speed: float = 4.8
@export var shoot_cooldown: float = 0.36
@export var max_hp: int = 10
@export var camera_zoom: float = 1.0
var cam_yaw := 0.0
var cam_pitch := deg_to_rad(20.0)       # positivo = mirando hacia abajo
const CAM_PITCH_MIN := deg_to_rad(-45.0)  # mirando al cielo
const CAM_PITCH_MAX := deg_to_rad(68.0)   # casi desde arriba
const CAM_DISTANCE := 7.5
const CAM_SHOULDER := 1.25               # el gato queda a la izquierda de la mira
var _cam_dist: float = CAM_DISTANCE

func tilt_camera(amount: float) -> void:
	cam_pitch = clampf(cam_pitch + amount, CAM_PITCH_MIN, CAM_PITCH_MAX)

func cam_look() -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.RIGHT, -cam_pitch).rotated(Vector3.UP, cam_yaw)

# cuánto recorre una esfera pequeña sin chocar con paredes (los pilares se ven translúcidos)
func _cam_sweep(from: Vector3, motion: Vector3) -> float:
	var shape := SphereShape3D.new()
	shape.radius = 0.3
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis(), from)
	query.motion = motion
	query.collision_mask = 1
	var skip: Array[RID] = [get_rid()]
	for body in get_tree().get_nodes_in_group("camera_ignore") + get_tree().get_nodes_in_group("enemies"):
		if body is CollisionObject3D:
			skip.append(body.get_rid())
	query.exclude = skip
	return get_world_3d().direct_space_state.cast_motion(query)[0]

# posición de la cámara al hombro, sin atravesar paredes ni suelo
func _cam_solve(center: Vector3, delta: float) -> Vector3:
	var pivot := center + Vector3(0, 2.0 + maxf(0.0, -cam_pitch) * 1.6, 0)
	var right := Vector3.RIGHT.rotated(Vector3.UP, cam_yaw)
	var shoulder := pivot + right * CAM_SHOULDER * _cam_sweep(pivot, right * CAM_SHOULDER)
	var back := -cam_look() * (CAM_DISTANCE / camera_zoom)
	var frac := _cam_sweep(shoulder, back)
	if shoulder.y + back.y * frac < 0.45 and back.y < -0.001:
		frac = clampf((shoulder.y - 0.45) / -back.y, 0.0, 1.0)
	var free := back.length() * frac
	# se acerca al instante y se aleja suave
	_cam_dist = free if free < _cam_dist or delta <= 0.0 else lerpf(_cam_dist, free, minf(1.0, delta * 7.0))
	var pos := shoulder + back.normalized() * _cam_dist
	pos.x = clampf(pos.x, -Arena.HALF_X + 0.4, Arena.HALF_X - 0.4)
	pos.z = clampf(pos.z, -Arena.HALF_Z + 0.4, Arena.HALF_Z - 0.4)
	# contra una pared la cámara sube un poco para que el gato no tape la vista
	pos.y += maxf(0.0, 4.5 - _cam_dist) * 0.45 * clampf(1.0 + cam_pitch * 2.0, 0.0, 1.0)
	return pos

func cam_offset() -> Vector3:
	return _cam_solve(global_position, 0.0) - global_position

func snap_camera() -> void:
	reset_physics_interpolation()
	if is_instance_valid(camera):
		camera.global_position = _cam_solve(global_position, 0.0)
		camera.look_at(camera.global_position + cam_look(), Vector3.UP)

var _mouse_look: CanvasLayer = null


@export var dash_speed: float = 25.0
@export var dash_duration: float = 0.18
@export var dash_cooldown: float = 0.65

# Dash personalizado por personaje: velocidad, duración, recarga, color, estela y forma.
const DASH_PROFILES := {
	"cat": {"speed": 25.0, "duration": 0.18, "cooldown": 0.65, "ghost": 0.030, "color": Color(1.0, 0.74, 0.24, 0.50), "streak": 1.9, "shape": 0},
	"pelu": {"speed": 21.5, "duration": 0.25, "cooldown": 0.72, "ghost": 0.040, "color": Color(1.0, 0.62, 0.82, 0.46), "streak": 1.5, "shape": 1},
	"negro": {"speed": 29.5, "duration": 0.17, "cooldown": 0.62, "ghost": 0.024, "color": Color(0.42, 0.24, 0.68, 0.52), "streak": 2.4, "shape": 2},
	"diamond": {"speed": 25.0, "duration": 0.18, "cooldown": 0.65, "ghost": 0.040, "color": Color(0.42, 0.95, 0.58, 0.46), "streak": 1.4, "shape": 3},
	"mago": {"speed": 34.0, "duration": 0.11, "cooldown": 0.52, "ghost": 0.016, "color": Color(0.42, 0.66, 1.0, 0.52), "streak": 2.8, "shape": 4},
	"catknight": {"speed": 27.0, "duration": 0.20, "cooldown": 0.68, "ghost": 0.026, "color": Color(0.84, 0.88, 1.0, 0.50), "streak": 2.6, "shape": 5},
}
var _dash_ghost_interval: float = 0.035
var _dash_streak: float = 2.0
var _dash_ghost_color: Color = Color(0.0, 0.94, 1.0, 0.48)
var _dash_shape: int = 0
var _base_dash_cooldown: float = 0.65
var _dash_cd_mult: float = 1.0
var _energy_charge_bank: float = 0.0

var character_id: String = "cat"
var race_id: String = "cat"
var weapon_class_id: String = "guitar"
var weapon_level: int = 1
var current_hp: int = 10
var hp_exact: float = 10.0
var pelu_charge: int = 0
var pelu_basic_count: int = 0
var _pelu_sleeping: bool = false
var pelu_sleep_timer: float = 0.0
var _pelu_bite_pose: float = 0.0
var _pelu_chomp_t: float = 0.0
var _pelu_chomp_power: float = 0.0
var _pelu_nap_aura: Node3D = null
var _pelu_eye_sleep_mat: StandardMaterial3D = null
var _pelu_eye_awake_mat: StandardMaterial3D = null

# Estado del laser especial del Gato Guerrero
var cat_laser_charge: int = 0
var _cat_laser_active: bool = false
var _cat_laser_timer: float = 0.0
var _cat_laser_dir: Vector3 = Vector3.FORWARD
var _cat_laser_node: Node3D = null      # nodo visual del rayo
var _cat_laser_dmg_acc: float = 0.0    # acumulador de daÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â±o fraccional

# Estado NEGRO
var negro_slash_count: int = 0
var negro_hakai_charge: int = 0
var _negro_hakai_active: bool = false
var _negro_hakai_timer: float = 0.0
var _negro_hakai_dir: Vector3 = Vector3.FORWARD
var _negro_hakai_node: Node3D = null
var _negro_dmg_acc: float = 0.0
var negro_slash_range_bonus: float = 0.0
var negro_poison_on_hit: bool = false
var negro_wave_dmg_bonus: int = 0
var negro_claw_count: int = 1
var _negro_slash_side: int = 0  # 0 = derecho, 1 = izquierdo, alterna cada zarpazo
# Sweep pixelado de NEGRO: nodos reutilizables (sin crear nodos por zarpazo)
static var _negro_claw_tex: ImageTexture = null
static var _negro_claw_mat: StandardMaterial3D = null
static var _negro_claw_quad: QuadMesh = null
static var _negro_claw_prewarmed: bool = false
var _negro_claw_root: Node3D = null
var _negro_claw_mi: MeshInstance3D = null
var _negro_claw_active: bool = false
var _negro_claw_t: float = 0.0
var _negro_claw_frame: int = -1

# Bloqueo / Parry de NEGRO
var _negro_blocking: bool = false
var _negro_parry_timer: float = 0.0   # ventana de parry activa (primeros 0.18s del bloqueo)
var _negro_shield_node: Node3D = null  # nodo visual del escudo (destruir al soltar)
const NEGRO_PARRY_WINDOW: float = 0.28
const NEGRO_BLOCK_REDUCTION: float = 0.60  # absorbe 60% del daÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â±o

var can_shoot: bool = true
var is_invulnerable: bool = false
var is_focus_mode: bool = false
var is_cinematic_frozen: bool = false

var is_dashing: bool = false
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var dash_direction: Vector3 = Vector3.ZERO
var _ghost_timer: float = 0.0

# EstadÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â­sticas modificables por las 12 reliquias
var bullet_damage: int = 2
var perks: Dictionary = {}       # mejoras propias de cada personaje
var perk_speed_t := 0.0
var perk_rage_t := 0.0
var bombs: int = 0
var holding_bomb: bool = false

func add_bomb() -> void:
	bombs = mini(9, bombs + 1)
	SoundManager.play_upgrade()

func _throw_bomb() -> void:
	var off := _aim_world - global_position
	off.y = 0.0
	off = off.limit_length(9.0)
	bombs -= 1
	holding_bomb = bombs > 0
	get_tree().current_scene.throw_bomb(global_position + Vector3(0, 0.8, 0), global_position + off)
	can_shoot = false
	shoot_timer.start()
var perk_hits: int = 0
var _perk_charge: int = 0

func heal(v: int) -> void:
	hp_exact = minf(float(max_hp), hp_exact + v)
	current_hp = int(floor(hp_exact))
	hp_changed.emit(current_hp, max_hp)
	hp_precise_changed.emit(hp_exact, max_hp)

# A veces el especial gana una carga extra
func _perk_battery() -> void:
	var total := pelu_charge + negro_hakai_charge
	if total > _perk_charge and randf() < 0.4:
		if perks.has("pelu_nap"): pelu_charge = mini(PELU_CHARGE_MAX, pelu_charge + energy_charge_gain(1))
		if perks.has("negro_battery"): negro_hakai_charge = mini(NEGRO_HAKAI_CHARGE_MAX, negro_hakai_charge + energy_charge_gain(1))
	_perk_charge = pelu_charge + negro_hakai_charge

func dia_ult_need() -> int:
	return 35 if perks.has("diamond_hunger") else DIA_ULT_HITS
var bullet_speed: float = 18.0
var multishot_count: int = 1
var invuln_duration: float = 0.15
var homing_bonus: float = 0.0
var pierce_bonus: int = 0
var bullet_size_mult: float = 1.0
var crit_chance: float = 0.0
var vampiric_level: int = 0
var _vampiric_kills: int = 0
var has_dash_nova: bool = false
var fire_rate_mult: float = 1.0
var homing_dmg_mult: float = 1.0

# Modificadores especÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â­ficos por arma
var owned_weapon_mods: Array[String] = []
var guitar_extra_notes: int = 0
var guitar_bonus_dmg: int = 0
var guitar_size_bonus: float = 0.0
var guitar_cd_mult: float = 1.0

var crossbow_extra_bolts: int = 0
var crossbow_bonus_dmg: int = 0
var crossbow_pierce_bonus: int = 0

var staff_extra_orbs: int = 0
var staff_crit_bonus: float = 0.0
var staff_spd_bonus: float = 0.0

var shotgun_extra_pellets: int = 0
var shotgun_tighter_spread: bool = false
var shotgun_pierce_bonus: int = 0
var shotgun_range_bonus: bool = false

# Sistema de 4 Armas Dark Fantasy
const WEAPON_DEFS = {
	"guitar": {"name": "Guitarra Profana", "cd": 0.36, "dmg_bonus": 0, "dmg_mult": 1.0, "spd": 18.0, "type": "note", "pellets": 1, "spread": 0.0, "homing": 0.0, "pierce": 0},
	"crossbow": {"name": "Ballesta de Hueso", "cd": 0.50, "dmg_bonus": 2, "dmg_mult": 1.0, "spd": 26.0, "type": "bone_bolt", "pellets": 1, "spread": 0.0, "homing": 0.0, "pierce": 1},
	"staff": {"name": "Báculo de Ceniza", "cd": 0.50, "dmg_bonus": 0, "dmg_mult": 0.5, "spd": 12.5, "type": "arcane_orb", "pellets": 1, "spread": 0.0, "homing": 0.24, "pierce": 0},
	"bell_shotgun": {"name": "Escopeta de Campana", "cd": 0.68, "dmg_bonus": 0, "dmg_mult": 1.0, "spd": 19.0, "type": "bell_pellet", "pellets": 5, "spread": 0.15, "homing": 0.0, "pierce": 0},
}
const WEAPON_ORDER = ["guitar", "crossbow", "staff", "bell_shotgun"]
var unlocked_weapons: Array[String] = ["guitar"]
var current_weapon: String = "guitar"
var _armas: Node = null

var invuln_timer: float = 0.0
var flash_timer: float = 0.0
var _walk_time: float = 0.0
var _recoil: float = 0.0
var _cam_base_offset: Vector3 = Vector3(0.0, 15.6, 14.6)

# ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ Estado de animaciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n compartido (Actions & Stuff) ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â todos los personajes ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬
var _da_walk_phase: float    = 0.0
var _da_speed_blend: float   = 0.0
var _da_body_yaw: float      = 0.0   # yaw suavizado del torso (lag detrÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡s del mouse)
var _da_head_yaw: float      = 0.0   # yaw de la cabeza
var _da_body_tilt: float     = 0.0   # inclinaciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n lateral
var _da_body_lean: float     = 0.0   # inclinaciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n frontal
var _da_bob_y: float         = 0.0   # bob vertical
var _da_land_squash: float   = 0.0   # squash al aterrizar
var _da_was_grounded: bool   = true
var _da_strafe: float        = 0.0
var _da_fwd: float           = 0.0
var _da_idle_seed: float     = 0.0
# ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ Diamond: salto visual (el collider siempre en Y=0) ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬
var _dia_jump_active: bool   = false
var _dia_vy: float = 0.0
var _dia_y: float = 0.0
var _dia_prev_y: float = 0.0
var _dia_acc: float = 0.0
var _dia_dodge_cd: float = 0.0
var _dia_shadow: MeshInstance3D = null
var _dia_combo: int = 0
var _dia_bow_t: float = -1.0
var _dia_bow_shot: bool = false
var _dia_bow: Node3D = null
var _dia_hotbar: CanvasLayer = null
# Ultimate: manzanas encantadas
const DIA_ULT_HITS: int = 50
const DIA_APPLE_HP: int = 10          # 5 corazones
const DIA_GOLD_MAX: float = 30.0
const DIA_EAT_DUR: float = 1.2
var dia_hits: int = 0
var dia_apples: int = 0
var dia_gold: float = 0.0             # corazones dorados (se gastan primero)
var _dia_eat_t: float = -1.0
var _dia_apple_node: Sprite3D = null

func dia_add_hit() -> void:
	if dia_apples == 0:
		dia_hits = mini(dia_ult_need(), dia_hits + energy_charge_gain(1))

func dia_ult_reserved() -> bool:
	return dia_apples > 0 or dia_hits >= dia_ult_need()

func _dia_bar() -> CanvasLayer:
	if _dia_hotbar == null:
		_dia_hotbar = DiaFx.Hotbar.new()
		add_child(_dia_hotbar)
	return _dia_hotbar

# Primer click: aparecen las 3 manzanas. Siguientes: comer una
func _dia_ult_press() -> void:
	if _dia_eat_t >= 0.0 or _dia_bow_t >= 0.0:
		return
	if dia_apples == 0:
		dia_hits = 0
		dia_apples = 4 if perks.has("diamond_gapple") else 3
		var bar := _dia_bar()
		bar.apples = dia_apples
		bar.show_slot(2)
		SoundManager.play_upgrade()
		return
	_dia_eat_t = 0.0
	_dia_bar().show_slot(2)
	if _dia_apple_node == null:
		_dia_apple_node = Sprite3D.new()
		_dia_apple_node.texture = DiaFx.icon("apple")
		_dia_apple_node.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_dia_apple_node.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_dia_apple_node.pixel_size = 0.05
		visuals.add_child(_dia_apple_node)
	_dia_apple_node.visible = true
	if is_instance_valid(_dia_sword_node):
		_dia_sword_node.visible = false

func _dia_process_eat(delta: float) -> void:
	if _dia_eat_t < 0.0:
		return
	var before := _dia_eat_t
	_dia_eat_t += delta * (1.8 if perks.has("diamond_chew") else 1.0)
	_dia_apple_node.position = Vector3(0.0, 1.12 + absf(sin(_dia_eat_t * 22.0)) * 0.07, 0.5)
	_dia_apple_node.scale = Vector3.ONE * (1.0 - 0.45 * _dia_eat_t / DIA_EAT_DUR)
	if int(before * 5.0) != int(_dia_eat_t * 5.0):   # migas y mordiscos
		DiaFx.crit(_dia_fx_parent(), _dia_apple_node.global_position)
		SoundManager.play_hit()
	if _dia_eat_t < DIA_EAT_DUR:
		return
	_dia_eat_t = -1.0
	_dia_apple_node.visible = false
	if is_instance_valid(_dia_sword_node):
		_dia_sword_node.visible = true
	# 5 corazones: primero cura, lo que sobra queda dorado
	var healed := minf(float(DIA_APPLE_HP), max_hp - hp_exact)
	hp_exact += healed
	current_hp = int(floor(hp_exact))
	dia_gold = minf(DIA_GOLD_MAX, dia_gold + DIA_APPLE_HP - healed)
	hp_changed.emit(current_hp, max_hp)
	hp_precise_changed.emit(hp_exact, max_hp)
	dia_apples -= 1
	var bar := _dia_bar()
	bar.apples = dia_apples
	bar.show_slot(2 if dia_apples > 0 else 0)
	bar.box.visible = dia_apples > 0
	SoundManager.play_upgrade()
	for i in 3:
		DiaFx.crit(_dia_fx_parent(), global_position + Vector3(0, 0.5 + i * 0.5, 0))
var _dia_jump_t: float       = 0.0   # 0ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¾ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢1 progreso del salto
var _dia_jump_dur: float     = 0.42  # duraciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n total del salto
var _dia_jump_height: float  = 1.1   # altura pico del salto (unidades visuales)
var _dia_jump_phase: String  = ""    # "rise" | "fall" | "land"
var _dia_land_t: float       = 0.0   # timer del squash de aterrizaje

# ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ Diamond: espada y escudo ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬
var _dia_blocking: bool      = false
var _dia_shield_node: Node3D = null
var _dia_sword_node: Node3D  = null   # nodo de la espada equipada
var _dia_swing_t: float      = 0.0   # 0ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¾ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢1 progreso del swing
var _dia_swinging: bool      = false
var _dia_swing_side: int     = 0     # alterna 0/1
var _dia_swing_yaw: float    = 0.0
var _dia_crouch: float       = 0.0   # 0..1, agachado tras el escudo (suavizado)
# Modificadores de Diamond + reaccion al recibir dano
var _dia_bonus_dmg: int        = 0      # Filo de Diamante
var _dia_knockback_mult: float = 1.0    # Empuje de Diamante
var _dia_haste_owned: bool     = false  # Prisa del Minero
var _dia_sweep_bonus: float    = 0.0    # Barrido de Diamante (+alcance)
var _dia_thorns: bool          = false  # Espinas
var _dia_hurt_flash: float     = 0.0    # tiempo restante del tinte rojo
var _dia_hurt_kb: Vector3      = Vector3.ZERO  # impulso de retroceso al recibir dano
static var _dia_hurt_mat: StandardMaterial3D = null
static var _dia_sword_mesh: ArrayMesh = null
static var _dia_shield_mesh: ArrayMesh = null
static var _dia_sweep_tex: ImageTexture = null
static var _dia_sweep_mat: StandardMaterial3D = null
static var _dia_sweep_quad: QuadMesh = null
static var _dia_sweep_prewarmed: bool = false
var _dia_sweep_root: Node3D = null
var _dia_sweep_mi: MeshInstance3D = null
var _dia_sweep_active: bool = false
var _dia_sweep_t: float = 0.0
var _dia_sweep_frame: int = -1

# CachÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â© de enemigos ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â evita get_nodes_in_group() en cada frame
var _enemy_cache: Array[Node3D] = []
var _enemy_cache_last_time: float = -999.0
const ENEMY_CACHE_INTERVAL: float = 0.10

func _get_enemies() -> Array[Node3D]:
	var now = Time.get_ticks_msec() * 0.001
	if now - _enemy_cache_last_time >= ENEMY_CACHE_INTERVAL:
		_enemy_cache_last_time = now
		_enemy_cache.clear()
		if is_instance_valid(get_tree()):
			for e in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(e):
					_enemy_cache.append(e)
	return _enemy_cache

# Estado de la fÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â­sica secundaria de la capa (3 segmentos)
var _cape_x: Array[float] = [0.30, 0.25, 0.18]
var _cape_xv: Array[float] = [0.0, 0.0, 0.0]
var _cape_z: Array[float] = [0.0, 0.0, 0.0]
var _cape_zv: Array[float] = [0.0, 0.0, 0.0]
var _wind_t: float = 0.0
var _prev_yaw: float = 0.0

const DEFAULT_BULLET_SCENE: PackedScene = preload("res://scenes/bullet.tscn")
@export var bullet_scene: PackedScene = DEFAULT_BULLET_SCENE
@onready var shoot_timer: Timer = $ShootTimer
@onready var camera: Camera3D = $Camera3D

var visuals: Node3D = null
var _cat_rig: Dictionary = {}
var weapon_pivot: Node3D = null
var _weapon_rig: Dictionary = {}
var muzzle: Marker3D = null
var hitbox_core: MeshInstance3D = null
var _bullets_node: Node3D = null
var _aim_world: Vector3 = Vector3(0, 0.78, -5)
var _aim_on_enemy: bool = false
static var _ghost_mesh: CylinderMesh = null
static var _ghost_mat: StandardMaterial3D = null
static var _ghost_style_cache: Dictionary = {}
static var _invuln_ov_mat: StandardMaterial3D = null
static var _hitbox_mesh: SphereMesh = null
static var _hitbox_mat: StandardMaterial3D = null
static var _nap_mesh: TorusMesh = null
static var _nap_mat: StandardMaterial3D = null
static var _aim_plane: Plane = Plane(Vector3.UP, 0.78)
static var _cape_stiff: Array[float] = [110.0, 82.0, 62.0]
static var _cape_damp: Array[float] = [9.5, 8.0, 6.8]

var _cape_segs: Array[Node3D] = []
var _visuals_meshes: Array[MeshInstance3D] = []  # cacheado para el brillo de invuln

func _apply_character_dash() -> void:
	var prof: Dictionary = DASH_PROFILES.get(character_id, DASH_PROFILES["cat"])
	dash_speed = float(prof["speed"])
	dash_duration = float(prof["duration"])
	_base_dash_cooldown = float(prof["cooldown"])
	_dash_cd_mult = 1.0
	_dash_ghost_interval = float(prof["ghost"])
	_dash_streak = float(prof["streak"])
	_dash_ghost_color = prof["color"]
	_dash_shape = int(prof["shape"])
	_refresh_dash_stats()

func _refresh_dash_stats() -> void:
	var energy := int(Progression.get_data(race_id).get("energy", 0))
	var energy_mult: float = maxf(0.60, 1.0 - 0.04 * float(energy))
	dash_cooldown = maxf(0.18, _base_dash_cooldown * _dash_cd_mult * energy_mult)

func _apply_progression_stats() -> void:
	var stats: Dictionary = Progression.get_data(race_id)
	max_hp += int(stats.get("res", 0))

# Bonus de energía: +8% de carga de especial (con acumulador para no perder fracciones)
func energy_charge_gain(amount: int) -> int:
	if amount <= 0:
		return amount
	var energy := int(Progression.get_data(race_id).get("energy", 0))
	if energy <= 0:
		return amount
	var bonus: float = float(amount) * 0.08 * float(energy) + _energy_charge_bank
	var whole := int(floor(bonus))
	_energy_charge_bank = bonus - float(whole)
	return amount + whole

# Subida de nivel: aplica al instante la estadística elegida por el jugador.
func on_stat_chosen(kind: String) -> void:
	match kind:
		"res":
			max_hp += 1
			hp_exact = minf(float(max_hp), hp_exact + 1.0)
			current_hp = int(floor(hp_exact))
			hp_changed.emit(current_hp, max_hp)
			hp_precise_changed.emit(hp_exact, max_hp)
		"energy":
			_refresh_dash_stats()

func sync_weapon_level() -> void:
	var next_level := CharacterProfile.weapon_level(race_id)
	var gained := maxi(0, next_level - weapon_level)
	if gained > 0:
		bullet_damage += gained
		shoot_cooldown = maxf(0.14, shoot_cooldown * pow(0.96, float(gained)))
		shoot_timer.wait_time = shoot_cooldown
	weapon_level = next_level
	var visual_scale := minf(1.0, 0.68 + 0.08 * float(mini(maxi(weapon_level - 1, 0), 4)))
	if is_instance_valid(weapon_pivot):
		weapon_pivot.scale = Vector3.ONE * visual_scale
	if is_instance_valid(_dia_sword_node):
		_dia_sword_node.scale = Vector3.ONE * visual_scale
	if is_instance_valid(_knight):
		var stand_visual := _knight.get("_root_node") as Node3D
		if is_instance_valid(stand_visual):
			stand_visual.scale = Vector3.ONE * visual_scale
	if _cat_rig.has("book") and is_instance_valid(_cat_rig["book"]):
		_cat_rig["book"].scale = Vector3.ONE * visual_scale
	if gained > 0:
		weapon_changed.emit(current_weapon, unlocked_weapons)

func _weapon_level_cooldown_mult() -> float:
	return pow(0.96, float(maxi(0, weapon_level - 1)))

func _weapon_class_cooldown_mult() -> float:
	return 1.35 if weapon_class_id == "cannon" else 1.0

func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1

	race_id = selected_character if CHARACTERS.has(selected_character) else "cat"
	var profile: Dictionary = CharacterProfile.get_profile(race_id)
	weapon_class_id = str(profile.get("weapon_class", CharacterProfile.DEFAULT_CLASS.get(race_id, "guitar")))
	selected_weapon_class = weapon_class_id
	character_id = CharacterProfile.combat_id_for(weapon_class_id)
	_apply_character_dash()
	_apply_progression_stats()
	if not bullet_scene:
		bullet_scene = DEFAULT_BULLET_SCENE
	current_hp = max_hp
	hp_exact = float(max_hp)
	shoot_timer.wait_time = shoot_cooldown
	shoot_timer.timeout.connect(_on_shoot_timer_timeout)
	hp_changed.emit(current_hp, max_hp)
	hp_precise_changed.emit(hp_exact, max_hp)

	_cat_rig = MeshFactory3D.build_cat_rig(race_id)
	CharacterProfile.apply_to_rig(_cat_rig, profile, race_id)
	visuals = _cat_rig["root"]
	add_child(visuals)
	_cape_segs = [_cat_rig["cape"], _cat_rig["cape_s2"], _cat_rig["cape_s3"]]
	# Cachear todos los MeshInstance3D para el efecto de invulnerabilidad
	for child in visuals.find_children("*", "MeshInstance3D", true, false):
		_visuals_meshes.append(child as MeshInstance3D)


	weapon_pivot = Node3D.new()
	weapon_pivot.name = "WeaponPivot"
	weapon_pivot.position = Vector3(0.0, 0.78, 0.0)
	add_child(weapon_pivot)
	if character_id == "pelu":
		var hairball := MeshInstance3D.new()
		var hairball_mesh := SphereMesh.new()
		hairball_mesh.radius = 0.16
		hairball_mesh.height = 0.30
		hairball.mesh = hairball_mesh
		hairball.material_override = PS2Materials.make_unshaded(
			CharacterProfile.FUR_COLORS[int(profile["fur"])]["color"])
		hairball.position = Vector3(0.35, -0.02, -0.20)
		weapon_pivot.add_child(hairball)
		shoot_cooldown = PELU_BASIC_CD
		shoot_timer.wait_time = shoot_cooldown
		_build_pelu_nap_aura()
		if _cat_rig.has("eyes"):
			_pelu_eye_awake_mat = _cat_rig["eyes"].material_override
			_pelu_eye_sleep_mat = PS2Materials.make_unshaded(Color(0.24, 0.11, 0.16))
		weapon_changed.emit("", [])
	elif character_id == "negro":
		weapon_pivot.visible = true
		shoot_cooldown = NEGRO_SLASH_CD
		shoot_timer.wait_time = shoot_cooldown
		call_deferred("_negro_build_claw_sweep")
		for side in [-1.0, 1.0]:
			for claw_index in 3:
				var claw := MeshInstance3D.new()
				var claw_mesh := BoxMesh.new()
				claw_mesh.size = Vector3(0.045, 0.19, 0.045)
				claw.mesh = claw_mesh
				claw.material_override = PS2Materials.get_mat("iron")
				claw.position = Vector3(side * (0.24 + claw_index * 0.065), -0.04, -0.22)
				claw.rotation.z = side * deg_to_rad(20.0)
				weapon_pivot.add_child(claw)
		weapon_changed.emit("", [])
	elif character_id == "catknight":
		weapon_pivot.visible = false
		shoot_cooldown = 0.38
		shoot_timer.wait_time = shoot_cooldown
		_knight = preload("res://scripts/catknight.gd").new()
		_knight.player = self
		add_child(_knight)
		weapon_changed.emit("", [])
	elif character_id == "mago":
		weapon_pivot.visible = not _cat_rig.has("book")
		if weapon_pivot.visible:
			var staff_rig: Dictionary = MeshFactory3D.build_weapon_rig("staff")
			var staff: Node3D = staff_rig["root"]
			staff.position = Vector3(0.32, 0.0, 0.14)
			staff.rotation_degrees = Vector3(12, -135, -18)
			weapon_pivot.add_child(staff)
		shoot_cooldown = 0.45
		shoot_timer.wait_time = shoot_cooldown
		_mage_book = preload("res://scripts/rune_book.gd").new()
		_mage_book.player = self
		add_child(_mage_book)
		weapon_changed.emit("", [])
	elif character_id == "diamond":
		weapon_pivot.visible = false
		shoot_cooldown = DIA_SLASH_CD
		shoot_timer.wait_time = shoot_cooldown
		can_shoot = true
		_dia_build_sword()
		weapon_changed.emit("", [])
	else:
		var starting_weapon := "crossbow" if weapon_class_id == "cannon" else "guitar"
		unlocked_weapons = [starting_weapon]
		equip_weapon(starting_weapon)
	sync_weapon_level()

	_armas = preload("res://scripts/armas.gd").new()
	_armas.player = self
	add_child.call_deferred(_armas)

	hitbox_core = MeshInstance3D.new()
	if _hitbox_mesh == null:
		_hitbox_mesh = SphereMesh.new(); _hitbox_mesh.radius = 0.22; _hitbox_mesh.height = 0.44
		_hitbox_mesh.radial_segments = 8; _hitbox_mesh.rings = 4
	if _hitbox_mat == null:
		_hitbox_mat = PS2Materials.make_unshaded(Color(1.0, 0.16, 0.35))
	hitbox_core.mesh = _hitbox_mesh
	hitbox_core.material_override = _hitbox_mat
	hitbox_core.position = Vector3(0.0, 0.85, 0.0)
	hitbox_core.visible = false
	add_child(hitbox_core)

	_mouse_look = preload("res://scripts/mouse_look.gd").new()
	_mouse_look.player = self
	add_child(_mouse_look)

	if camera:
		camera.top_level = true
		camera.fov = 64.0
		camera.near = 0.15
		camera.far = 360.0
		camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		# solo el cuerpo se interpola: lo visual se anima cada fotograma
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
		for child in get_children():
			if child is Node3D:
				child.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		snap_camera.call_deferred()

func unlock_weapon(weapon_id: String, auto_equip: bool = true) -> void:
	if character_id in ["pelu","negro","diamond","mago","catknight"] or not WEAPON_DEFS.has(weapon_id):
		return
	var class_weapon := str(CharacterProfile.CLASS_INFO.get(weapon_class_id, {}).get("weapon", ""))
	if weapon_id != class_weapon:
		return
	if not (weapon_id in unlocked_weapons):
		unlocked_weapons.append(weapon_id)
	if auto_equip:
		equip_weapon(weapon_id)
	else:
		weapon_changed.emit(current_weapon, unlocked_weapons)

func equip_weapon(weapon_id: String) -> void:
	holding_bomb = false
	if character_id in ["pelu","negro","diamond","mago","catknight"] or not WEAPON_DEFS.has(weapon_id):
		return
	var class_weapon := str(CharacterProfile.CLASS_INFO.get(weapon_class_id, {}).get("weapon", ""))
	if weapon_id != class_weapon or not (weapon_id in unlocked_weapons):
		return
	current_weapon = weapon_id
	for c in weapon_pivot.get_children():
		c.queue_free()
	_weapon_rig = MeshFactory3D.build_weapon_rig("cannon" if weapon_class_id == "cannon" else weapon_id)
	var wr: Node3D = _weapon_rig["root"]
	wr.position = Vector3(0.38, 0.0, 0.0)
	weapon_pivot.add_child(wr)
	muzzle = _weapon_rig["muzzle"]
	var def = WEAPON_DEFS[weapon_id]
	var w_cd = float(def["cd"]) * (guitar_cd_mult if weapon_id == "guitar" else 1.0) * _weapon_class_cooldown_mult() * _weapon_level_cooldown_mult()
	shoot_cooldown = maxf(0.14, w_cd * fire_rate_mult)
	shoot_timer.wait_time = shoot_cooldown
	weapon_changed.emit(current_weapon, unlocked_weapons)

func cycle_weapon() -> void:
	var has_weapons := character_id == "cat" and unlocked_weapons.size() > 1
	if holding_bomb:   # de la bomba se vuelve al arma
		holding_bomb = false
		if has_weapons:
			equip_weapon(unlocked_weapons[0])
		SoundManager.play_upgrade()
		return
	if bombs > 0 and (not has_weapons or unlocked_weapons.find(current_weapon) == unlocked_weapons.size() - 1):
		holding_bomb = true
		SoundManager.play_upgrade()
		return
	if character_id in ["pelu","negro","diamond","mago","catknight"] or unlocked_weapons.size() <= 1:
		return
	var idx = unlocked_weapons.find(current_weapon)
	equip_weapon(unlocked_weapons[(idx + 1) % unlocked_weapons.size()])
	SoundManager.play_upgrade()

func on_enemy_killed() -> void:
	if perks.has("melee_momentum"):
		can_shoot = true
		shoot_timer.stop()
		perk_speed_t = maxf(perk_speed_t, 2.0)
	if perks.has("cat_bass_drop"):
		dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - 0.35)
	if vampiric_level <= 0:
		return
	_vampiric_kills += 1
	var req = max(3, 7 - vampiric_level)
	if _vampiric_kills >= req:
		_vampiric_kills = 0
		if current_hp < max_hp:
			current_hp = mini(max_hp, current_hp + 1)
			hp_changed.emit(current_hp, max_hp)

func restore_full_hp() -> void:
	current_hp = max_hp
	hp_exact = float(max_hp)
	hp_changed.emit(current_hp, max_hp)
	hp_precise_changed.emit(hp_exact, max_hp)

func _build_pelu_nap_aura() -> void:
	if _nap_mesh == null:
		_nap_mesh = TorusMesh.new()
		_nap_mesh.inner_radius = 0.78
		_nap_mesh.outer_radius = 1.02
		_nap_mesh.rings = 4
		_nap_mesh.ring_segments = 12
	if _nap_mat == null:
		_nap_mat = PS2Materials.make_unshaded(Color("#ffe9a8", 0.48), true)
	_pelu_nap_aura = Node3D.new()
	_pelu_nap_aura.name = "PeluNapAura"
	_pelu_nap_aura.position = Vector3(0.0, 0.10, 0.0)
	_pelu_nap_aura.visible = false
	add_child(_pelu_nap_aura)
	var mi = MeshInstance3D.new()
	mi.mesh = _nap_mesh
	mi.material_override = _nap_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pelu_nap_aura.add_child(mi)

func set_bullets_node(node: Node3D) -> void:
	_bullets_node = node

func get_camera_base_offset() -> Vector3:
	return _cam_base_offset

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera_zoom = clampf(camera_zoom + 0.1, 0.75, 1.8)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera_zoom = clampf(camera_zoom - 0.1, 0.75, 1.8)
		elif event.button_index == MOUSE_BUTTON_RIGHT and character_id == "pelu" and pelu_charge >= PELU_CHARGE_MAX:
			# El HUD anuncia [CLICK DERECHO] para la siesta: debe funcionar siempre,
			# aunque el jugador haya reasignado la tecla de dash/especial.
			if is_cinematic_frozen or current_hp <= 0 or _pelu_sleeping: return
			_pelu_start_sleep()
		elif Controls.matches_event("dash", event) and not (character_id == "mago" and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT):
			# Especial: nunca hace dash (el dash y el salto van en "dash_key")
			if is_cinematic_frozen or current_hp <= 0 or _pelu_sleeping: return
			if _cat_laser_active or _negro_hakai_active: return  # no interrumpir especiales activos
			if character_id == "catknight":
				_knight.flurry()
			elif character_id == "diamond" and dia_ult_reserved():
				_dia_ult_press()
			elif character_id == "pelu" and pelu_charge >= PELU_CHARGE_MAX:
				_pelu_start_sleep()
			elif character_id == "cat" and cat_laser_charge >= CAT_LASER_CHARGE_MAX and not _cat_laser_active:
				_cat_start_laser()
			elif character_id == "negro" and negro_hakai_charge >= NEGRO_HAKAI_CHARGE_MAX and not _negro_hakai_active:
				_negro_start_hakai()
	elif event is InputEventKey and event.pressed and not event.echo:
		if Controls.matches_event("dash_key", event):
			# Tecla de dash alternativa: SOLO dash, nunca especial.
			if is_cinematic_frozen or current_hp <= 0 or _pelu_sleeping: return
			if _cat_laser_active or _negro_hakai_active: return  # no interrumpir especiales activos
			if not is_dashing and (dash_cooldown_timer <= 0.0 or character_id == "diamond"):
				_start_dash()
		elif Controls.matches_event("special", event):
			# Tecla de especial: SOLO especiales cargados, nunca dash.
			if is_cinematic_frozen or current_hp <= 0 or _pelu_sleeping: return
			if _cat_laser_active or _negro_hakai_active: return  # no interrumpir especiales activos
			if character_id == "catknight":
				_knight.flurry()
			elif character_id == "diamond" and dia_ult_reserved():
				_dia_ult_press()
			elif character_id == "pelu" and pelu_charge >= PELU_CHARGE_MAX:
				_pelu_start_sleep()
			elif character_id == "cat" and cat_laser_charge >= CAT_LASER_CHARGE_MAX and not _cat_laser_active:
				_cat_start_laser()
			elif character_id == "negro" and negro_hakai_charge >= NEGRO_HAKAI_CHARGE_MAX and not _negro_hakai_active:
				_negro_start_hakai()
		elif Controls.matches_event("weapon_next", event):
			cycle_weapon()
		elif Controls.matches_event("weapon_1", event) and "guitar" in unlocked_weapons:
			equip_weapon("guitar")
		elif Controls.matches_event("weapon_2", event) and "crossbow" in unlocked_weapons:
			equip_weapon("crossbow")
		elif Controls.matches_event("weapon_3", event) and "staff" in unlocked_weapons:
			equip_weapon("staff")
		elif Controls.matches_event("weapon_4", event) and "bell_shotgun" in unlocked_weapons:
			equip_weapon("bell_shotgun")

# Resuelve un rayo de cámara (mira central o cursor) contra enemigos, paredes y plano de disparo.
# Elimina el desvío de la cámara al hombro y asegura que siempre dispares a lo que apuntas.
func _resolve_aim_ray(origin: Vector3, dir: Vector3, is_locked: bool) -> Vector3:
	_aim_on_enemy = false
	var flat := Vector3.FORWARD.rotated(Vector3.UP, cam_yaw) if is_locked else Vector3(dir.x, 0.0, dir.z)
	if flat.length_squared() < 0.0001:
		flat = Vector3.FORWARD.rotated(Vector3.UP, cam_yaw)
	else:
		flat = flat.normalized()
	var fallback := global_position + flat * 14.0 + Vector3(0, Bullet.BULLET_Y, 0)
	var p_center := Vector3(global_position.x, Bullet.BULLET_Y, global_position.z)

	# 1. Raycast físico directo (enemigos capa 4 + muros capa 1)
	var wall_hit_pos: Variant = null
	var space := get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(origin + dir * 0.4, origin + dir * 52.0, 4 | 1)
	ray.exclude = [get_rid()]
	var hit := space.intersect_ray(ray)
	if not hit.is_empty():
		var col = hit.get("collider")
		if is_instance_valid(col) and col.is_in_group("enemies"):
			var to_e: Vector3 = col.global_position - global_position
			to_e.y = 0.0
			if not is_locked or to_e.dot(flat) > -0.25:
				_aim_on_enemy = true
				return Vector3(col.global_position.x, Bullet.BULLET_Y, col.global_position.z)
		else:
			wall_hit_pos = hit.get("position")

	# 2. Asistencia de retícula 3D suave: si la mira pasa sobre el torso/cabeza/alas de un enemigo o jefe
	var max_dist := 44.0
	if wall_hit_pos != null:
		max_dist = minf(max_dist, origin.distance_to(wall_hit_pos) + 0.6)
	var best_enemy: Node3D = null
	var best_perp := 999.0
	var best_t := 999.0
	var enemies_now: Array = get_tree().get_nodes_in_group("enemies") if is_instance_valid(get_tree()) else []
	for e in enemies_now:
		if not is_instance_valid(e):
			continue
		if ("is_dead" in e and e.is_dead) or ("is_dying" in e and e.is_dying):
			continue
		var to_e_xz: Vector3 = e.global_position - global_position
		to_e_xz.y = 0.0
		if is_locked and to_e_xz.dot(flat) < 0.2:
			continue
		var is_boss_e := e is BossAngel
		var aim_h := 2.0 if is_boss_e else 0.95
		var rad := 2.0 if is_boss_e else 0.95
		var e_center := Vector3(e.global_position.x, e.global_position.y + aim_h, e.global_position.z)
		var rel := e_center - origin
		var t := rel.dot(dir)
		if t < 1.0 or t > max_dist:
			continue
		var perp := (origin + dir * t).distance_to(e_center)
		if perp <= rad and (perp < best_perp or (absf(perp - best_perp) < 0.15 and t < best_t)):
			best_perp = perp
			best_t = t
			best_enemy = e
	if best_enemy != null:
		_aim_on_enemy = true
		return Vector3(best_enemy.global_position.x, Bullet.BULLET_Y, best_enemy.global_position.z)

	# 3. Plano horizontal de disparo (fallback si no hay enemigo bajo la mira)
	var plane_hit = _aim_plane.intersects_ray(origin, dir)
	var chosen := fallback
	if plane_hit != null and wall_hit_pos != null:
		var pd := origin.distance_to(plane_hit)
		var wd := origin.distance_to(wall_hit_pos)
		chosen = plane_hit if pd <= wd else Vector3(wall_hit_pos.x, Bullet.BULLET_Y, wall_hit_pos.z)
	elif plane_hit != null:
		chosen = plane_hit
	elif wall_hit_pos != null:
		chosen = Vector3(wall_hit_pos.x, Bullet.BULLET_Y, wall_hit_pos.z)
	else:
		return fallback

	# 4. Evitar giros bruscos o disparo hacia atrás cuando la mira queda muy cerca del gato
	var off: Vector3 = chosen - p_center
	off.y = 0.0
	if is_locked:
		var ahead := off.dot(flat)
		if ahead < 2.2:
			return p_center + flat * 10.0
		if ahead > 40.0:
			return fallback
		# la cámara va al hombro: si la mira cae cerca, apuntar ahí tuerce el disparo.
		# Se usa un punto lejano de la misma línea de la mira para que el gato apunte al frente.
		var lejos := maxf(ahead, 24.0) - (origin - p_center).dot(flat)
		var punto := origin + flat * lejos
		return Vector3(punto.x, Bullet.BULLET_Y, punto.z)
	else:
		if off.length() < 1.1:
			return p_center + flat * 3.0
	return Vector3(chosen.x, Bullet.BULLET_Y, chosen.z)

# punto bajo la mira central (cámara bloqueada)
func _get_crosshair_pos() -> Vector3:
	if not is_instance_valid(camera):
		return global_position + Vector3.FORWARD.rotated(Vector3.UP, cam_yaw) * 14.0 + Vector3(0, Bullet.BULLET_Y, 0)
	var mid := get_viewport().get_visible_rect().size * 0.5
	return _resolve_aim_ray(camera.project_ray_origin(mid), camera.project_ray_normal(mid), true)

# punto bajo el cursor (cámara libre)
func _get_mouse_ground_pos() -> Vector3:
	if not is_instance_valid(camera):
		return global_position + Vector3(0, Bullet.BULLET_Y, -4)
	var mouse_pos = get_viewport().get_mouse_position()
	return _resolve_aim_ray(camera.project_ray_origin(mouse_pos), camera.project_ray_normal(mouse_pos), false)

func _process(delta: float) -> void:
	if is_instance_valid(camera) and not is_cinematic_frozen:
		var center := get_global_transform_interpolated().origin
		camera.global_position = _cam_solve(center, delta)
		camera.look_at(camera.global_position + cam_look(), Vector3.UP)

	# FÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â­sica de capa corre siempre (incluso en cinemÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡tica para que ondee!)
	_update_cape_physics(delta)
	# Sweep de garras de NEGRO: vive fuera del jugador y debe terminar aunque el
	# jugador muera o la partida se congele a mitad del barrido.
	_negro_update_claw_sweep(delta)

	if is_cinematic_frozen or current_hp <= 0:
		return

	if _mouse_look != null and _mouse_look.locked:
		_aim_world = _get_crosshair_pos()
	else:
		_aim_world = _get_mouse_ground_pos()
	mage_force_time = maxf(0.0, mage_force_time - delta)
	preload("res://scripts/perks.gd").tick(self, delta)
	var to_mouse = _aim_world - global_position
	to_mouse.y = 0.0
	if to_mouse.length_squared() > 0.01:
		var yaw = atan2(to_mouse.x, to_mouse.z)
		if character_id == "diamond" and _dia_swinging:
			visuals.rotation.y = _dia_swing_yaw
		else:
			visuals.rotation.y = lerp_angle(visuals.rotation.y, yaw, minf(1.0, delta * 18.0))
		weapon_pivot.rotation.y = atan2(-to_mouse.x, -to_mouse.z)

	if _recoil > 0.0:
		# Negro zarpazo: decay mÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡s lento para que la animaciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n se vea
		var decay = 3.0 if character_id == "negro" else 4.5
		_recoil = maxf(0.0, _recoil - delta * decay)
	if _weapon_rig.has("visual") and is_instance_valid(_weapon_rig["visual"]):
		_weapon_rig["visual"].position.z = _recoil * 0.28
		# Gato: el arma cabecea hacia arriba con cada acorde
		_weapon_rig["visual"].rotation.x = _recoil * 0.30 if character_id == "cat" else 0.0

	_animate_cat(delta, velocity.length() > 0.4)
	if character_id == "diamond":
		_dia_process_jump(delta)
		_dia_process_swing(delta)
		_dia_process_bow(delta)
		_dia_process_eat(delta)
		_dia_update_sweep(delta)
		_dia_update_block_pose(delta)

	var shift_pressed = Controls.is_focus()
	if character_id == "negro":
		# NEGRO: Shift = bloquear. Parry en los primeros 0.18s
		if shift_pressed and not _negro_blocking and not _negro_hakai_active and current_hp > 0:
			_negro_blocking = true
			_negro_parry_timer = NEGRO_PARRY_WINDOW
			_spawn_block_visual()
		elif not shift_pressed and _negro_blocking:
			_negro_blocking = false
			_negro_parry_timer = 0.0
			# Destruir el escudo visual al soltar
			if is_instance_valid(_negro_shield_node):
				var tw = _negro_shield_node.create_tween()
				tw.tween_property(_negro_shield_node, "scale", Vector3.ONE * 0.05, 0.08)\
					.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				tw.tween_callback(_negro_shield_node.queue_free)
				_negro_shield_node = null
		if _negro_blocking and _negro_parry_timer > 0.0:
			_negro_parry_timer -= delta
		# El escudo sigue al personaje
		if is_instance_valid(_negro_shield_node):
			var aim2 = _aim_world - global_position; aim2.y = 0.0
			var aim2n = aim2.normalized() if aim2.length_squared() > 0.01 else Vector3.FORWARD
			_negro_shield_node.global_position = global_position + Vector3(0, 0.78, 0) + aim2n * 0.65
			_negro_shield_node.rotation.y = atan2(-aim2n.x, -aim2n.z)
	elif character_id == "diamond":
		if shift_pressed and not _dia_blocking and current_hp > 0:
			_dia_blocking = true
			_dia_spawn_shield()
		elif not shift_pressed and _dia_blocking:
			_dia_blocking = false
			if is_instance_valid(_dia_shield_node):
				var tw = _dia_shield_node.create_tween()
				tw.tween_property(_dia_shield_node, "scale", Vector3.ONE * 0.02, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				tw.tween_callback(_dia_shield_node.queue_free)
				_dia_shield_node = null
		# Escudo sigue al jugador orientado hacia el mouse
		# Escudo delante del pecho; baja un poco cuando Diamond se agacha tras el.
		if is_instance_valid(_dia_shield_node):
			var aim2 = _aim_world - global_position; aim2.y = 0.0
			var aim2n = aim2.normalized() if aim2.length_squared() > 0.01 else Vector3.FORWARD
			_dia_shield_node.global_position = global_position + Vector3(0.0, 0.78 - 0.13 * _dia_crouch, 0.0) + aim2n * (0.55 - 0.03 * _dia_crouch)
			_dia_shield_node.rotation.y = atan2(-aim2n.x, -aim2n.z)
			_dia_shield_node.rotation.x = 0.13 * _dia_crouch
	else:
		if shift_pressed != is_focus_mode:
			is_focus_mode = shift_pressed
			if hitbox_core:
				hitbox_core.visible = is_focus_mode

	if character_id == "pelu":
		_process_pelu_sleep(delta)

	if character_id == "cat" and _cat_laser_active:
		_process_cat_laser(delta)

	if character_id == "negro" and _negro_hakai_active:
		_process_negro_hakai(delta)

	_perk_battery()
	if Controls.is_shoot() and can_shoot and _armas != null and _armas.lista():
		if holding_bomb and bombs > 0:
			_throw_bomb()
		elif character_id == "pelu":
			_shoot_pelu()
		elif character_id == "negro":
			_shoot_negro()
		elif character_id == "catknight":
			_knight.attack()
			can_shoot = false
			shoot_timer.start()
		elif character_id == "mago":
			_mage_book.cast()
			can_shoot = false
			shoot_timer.start()
		elif character_id == "diamond":
			if not _dia_blocking:
				_dia_swing_sword()
		else:
			_shoot()

	if invuln_timer > 0.0 and not is_dashing and not _pelu_sleeping:
		invuln_timer -= delta
		flash_timer -= delta
		if flash_timer <= 0.0:
			flash_timer = 0.12
		# Brillo blanco pulsante sobre el material ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â sin parpadeo
		var glow = (sin(_wind_t * 18.0) * 0.5 + 0.5) * 0.5 + 0.15
		var flash_col = Color(1.0 + glow, 1.0 + glow, 1.0 + glow)
		if character_id != "diamond" or (_dia_hurt_flash <= 0.0 and not _dia_jump_active):
			_set_visuals_color_tint(flash_col)
		if invuln_timer <= 0.0:
			is_invulnerable = false
			if character_id != "diamond" or _dia_hurt_flash <= 0.0:
				_set_visuals_color_tint(Color.WHITE)
	elif character_id != "diamond" or _dia_hurt_flash <= 0.0:
		_set_visuals_color_tint(Color.WHITE)
	# Diamond: al recibir dano se tine de rojo por un instante (estilo Minecraft).
	if character_id == "diamond" and _dia_hurt_flash > 0.0:
		_dia_hurt_flash = maxf(0.0, _dia_hurt_flash - delta)
		if _dia_hurt_flash > 0.0:
			_set_dia_hurt_overlay(0.62 * (_dia_hurt_flash / DIA_HURT_FLASH_DUR))
		else:
			_set_dia_hurt_overlay(0.0)

static func _get_invuln_ov_mat() -> StandardMaterial3D:
	if _invuln_ov_mat == null:
		_invuln_ov_mat = StandardMaterial3D.new()
		_invuln_ov_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_invuln_ov_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_invuln_ov_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_invuln_ov_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_invuln_ov_mat.albedo_color = Color(0, 0, 0, 0)
	return _invuln_ov_mat

# Overlay rojo de dano de Diamond: un solo material compartido que se mezcla
# sobre las mallas del cuerpo (sin asignar texturas ni crear nada por golpe).
static func _get_dia_hurt_mat() -> StandardMaterial3D:
	if _dia_hurt_mat == null:
		_dia_hurt_mat = StandardMaterial3D.new()
		_dia_hurt_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_dia_hurt_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_dia_hurt_mat.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
		_dia_hurt_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_dia_hurt_mat.albedo_color = Color(1.0, 0.09, 0.07, 0.0)
	return _dia_hurt_mat

func _set_dia_hurt_overlay(alpha: float) -> void:
	if alpha <= 0.001:
		for mi in _visuals_meshes:
			if is_instance_valid(mi) and mi.material_overlay == _dia_hurt_mat:
				mi.material_overlay = null
		return
	var hm: StandardMaterial3D = _get_dia_hurt_mat()
	hm.albedo_color.a = clampf(alpha, 0.0, 1.0)
	for mi in _visuals_meshes:
		if is_instance_valid(mi) and mi.material_overlay != hm:
			mi.material_overlay = hm

func _set_visuals_color_tint(col: Color) -> void:
	# Material de brillo compartido y precompilado (antes se creaba uno nuevo por malla
	# en cada dash, lo que provocaba un tirÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n de ~150 ms al compilar el pipeline).
	if col == Color.WHITE:
		for mi in _visuals_meshes:
			if is_instance_valid(mi) and mi.material_overlay != null:
				mi.material_overlay = null
		return
	var ov = _get_invuln_ov_mat()
	ov.albedo_color = Color(col.r - 1.0, col.g - 1.0, col.b - 1.0, 0.65)
	for mi in _visuals_meshes:
		if is_instance_valid(mi) and mi.material_overlay != ov:
			mi.material_overlay = ov

func warm_up_invuln_overlay() -> void:
	# Se llama al iniciar la partida (bajo el iris de entrada) para compilar el
	# pipeline del brillo de invulnerabilidad antes del primer dash.
	_set_visuals_color_tint(Color(1.22, 1.22, 1.22))
	# Mantener el brillo 3 frames realmente renderizados (no un temporizador por
	# tiempo: los primeros frames de arranque duran >0.2 s y el timer expirarÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â­a
	# antes de que el overlay llegue a dibujarse).
	for _i in range(3):
		await get_tree().process_frame
	if is_instance_valid(self) and invuln_timer <= 0.0 and not is_invulnerable:
		_set_visuals_color_tint(Color.WHITE)
	# Diamond: precompilar tambien el overlay rojo de dano (alpha casi invisible).
	if is_instance_valid(self) and character_id == "diamond":
		_set_dia_hurt_overlay(1.0 / 255.0)
		for _i in range(3):
			await get_tree().process_frame
		if is_instance_valid(self):
			_set_dia_hurt_overlay(0.0)

# ==============================================================================
# ...
# ==============================================================================
# SHARED BODY ANIMATION ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â head/torso lag, strafe, idle breathing
# LlÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡malo desde cualquier personaje pasando los nodos relevantes.
# head puede ser null (personajes sin HeadPivot separado).
# ==============================================================================
func _animate_shared_body(delta: float, body: Node3D, head,
		yaw_now: float, spd: float,
		lean_override: float, body_base_y: float) -> void:

	# Lag del torso ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â mÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡s lento que antes (delta * 4.5)
	_da_body_yaw = lerp_angle(_da_body_yaw, yaw_now, minf(1.0, delta * 4.5))
	body.rotation.y = 0.0  # visuals ya tiene el yaw; body relativo = 0

	# Cabeza ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â un poco mÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡s rÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡pida que el torso pero aÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Âºn con lag notorio (delta * 7)
	if head != null:
		var head_target = wrapf(yaw_now - _da_body_yaw, -PI, PI)
		head_target     = clampf(head_target, -1.05, 1.05)
		_da_head_yaw    = lerpf(_da_head_yaw, head_target, minf(1.0, delta * 7.0))
		head.rotation.y = _da_head_yaw

	# InclinaciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n frontal
	_da_body_lean = lerpf(_da_body_lean, lean_override, minf(1.0, delta * 9.0))
	body.rotation.x = _da_body_lean

	# InclinaciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n lateral (strafe + retraso de giro)
	var yaw_diff  = wrapf(yaw_now - _da_body_yaw, -PI, PI)
	var tilt_tgt  = _da_strafe * 0.065 * _da_speed_blend + clampf(yaw_diff * 0.28, -0.09, 0.09)
	_da_body_tilt = lerpf(_da_body_tilt, tilt_tgt, minf(1.0, delta * 8.0))
	body.rotation.z = _da_body_tilt

	# Idle breathing
	_da_idle_seed += delta
	var idle_w  = 1.0 - _da_speed_blend
	var breathe = sin(_da_idle_seed * 1.1) * 0.011 * idle_w
	var sway    = sin(_da_idle_seed * 0.65) * 0.007 * idle_w
	body.position.y = body_base_y + breathe
	body.rotation.z += sway
	if head != null:
		var nod = sin(_da_idle_seed * 0.85) * 0.013 * idle_w
		head.rotation.x = lerpf(head.rotation.x, nod, minf(1.0, delta * 3.5))

# ==============================================================================
# DIAMOND ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â AnimaciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n estilo "Actions & Stuff" con salto
# ==============================================================================
func _animate_diamond(delta: float) -> void:
	if _cat_rig.is_empty(): return
	var body : Node3D = _cat_rig["body"]
	var head : Node3D = _cat_rig.get("head")
	var leg_l: Node3D = _cat_rig["leg_l"]
	var leg_r: Node3D = _cat_rig["leg_r"]
	var arm_l: Node3D = _cat_rig.get("arm_l")
	var arm_r: Node3D = _cat_rig.get("arm_r")
	var tail : Node3D = _cat_rig["tail"]

	var spd_world    = Vector3(velocity.x, 0.0, velocity.z)
	var spd          = spd_world.length()
	var yaw_now      = visuals.rotation.y
	var cos_y        = cos(yaw_now);  var sin_y = sin(yaw_now)
	var local_fwd    =  spd_world.x * sin_y + spd_world.z * cos_y
	var local_side   =  spd_world.x * cos_y - spd_world.z * sin_y

	var speed_target = clampf(spd / 4.5, 0.0, 1.0)
	_da_speed_blend  = lerpf(_da_speed_blend, speed_target, minf(1.0, delta * 10.0))

	if spd > 0.2:
		_da_fwd    = lerpf(_da_fwd,    clampf(local_fwd  / maxf(0.1, spd), -1.0, 1.0), minf(1.0, delta * 8.0))
		_da_strafe = lerpf(_da_strafe, clampf(local_side / maxf(0.1, spd), -1.0, 1.0), minf(1.0, delta * 8.0))
	else:
		_da_fwd    = lerpf(_da_fwd,    0.0, minf(1.0, delta * 5.0))
		_da_strafe = lerpf(_da_strafe, 0.0, minf(1.0, delta * 5.0))

	var cycle_speed  = 10.5 * _da_speed_blend + 1.6 * (1.0 - _da_speed_blend)
	_da_walk_phase  += delta * cycle_speed
	var phase        = _da_walk_phase
	var idle_w       = 1.0 - _da_speed_blend

	# ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ Salto: animaciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n de brazos y piernas segÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Âºn fase ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬
	var body_y = 0.68

	var lean_tgt = 0.0
	_animate_shared_body(delta, body, head, yaw_now, spd, lean_tgt, body_y)
	# Balanceo de cadera/hombros al marchar: roll lateral y giro de torso
	body.rotation.z = 0.0
	body.rotation.y = 0.0

	# Piernas
	var leg_amp  = 1.0 * _da_speed_blend
	var leg_sign = 1.0 if _da_fwd >= -0.1 else -1.0
	leg_l.rotation.x =  sin(phase) * leg_amp * leg_sign
	leg_r.rotation.x = -sin(phase) * leg_amp * leg_sign
	leg_l.rotation.z = lerpf(leg_l.rotation.z, -_da_strafe * 0.07, minf(1.0, delta * 10.0))
	leg_r.rotation.z = lerpf(leg_r.rotation.z, -_da_strafe * 0.07, minf(1.0, delta * 10.0))

	# Brazos ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â swing de espada o idle
	if _dia_swinging:
		# Espadazo: todo el cuerpo acompana el tajo (amago -> corte -> acompanamiento)
		_dia_apply_swing_pose(delta, body, head, arm_l, arm_r, leg_l, leg_r, tail)
	else:
		body.position.z = lerpf(body.position.z, 0.0, minf(1.0, delta * 14.0))
		if _dia_blocking:
			# Escudo en alto: la mano izquierda lo sujeta delante y la espada queda baja y atrasada.
			var cr_b: float = _dia_crouch
			if arm_l != null:
				arm_l.rotation.x = lerpf(arm_l.rotation.x, lerpf(-0.60, -0.92, cr_b), minf(1.0, delta * 18.0))
				arm_l.rotation.z = lerpf(arm_l.rotation.z, lerpf( 0.55,  0.42, cr_b), minf(1.0, delta * 18.0))
				arm_l.rotation.y = lerpf(arm_l.rotation.y, 0.0, minf(1.0, delta * 18.0))
			if arm_r != null:
				arm_r.rotation.x = lerpf(arm_r.rotation.x, lerpf(-0.20, -0.05, cr_b), minf(1.0, delta * 12.0))
				arm_r.rotation.z = lerpf(arm_r.rotation.z, lerpf(-0.15, -0.26, cr_b), minf(1.0, delta * 12.0))
				arm_r.rotation.y = lerpf(arm_r.rotation.y, 0.0, minf(1.0, delta * 18.0))
		else:
			# Brazos: balanceo de marcha cruzado (brazo derecho con pierna izquierda, como en MC)
			# y una leve oscilacion de respiracion en reposo.
			var arm_swing = sin(phase) * 1.0 * _da_speed_blend * leg_sign
			var arm_idle  = sin(phase) * 0.035 * idle_w
			if arm_l != null:
				arm_l.rotation.x = lerpf(arm_l.rotation.x, -arm_swing + arm_idle, minf(1.0, delta * 10.0))
				arm_l.rotation.z = lerpf(arm_l.rotation.z, 0.05 + 0.05 * sin(Time.get_ticks_msec() * 0.002), minf(1.0, delta * 8.0))
				arm_l.rotation.y = lerpf(arm_l.rotation.y, 0.0, minf(1.0, delta * 10.0))
			if arm_r != null:
				arm_r.rotation.x = lerpf(arm_r.rotation.x, arm_swing - arm_idle, minf(1.0, delta * 12.0))
				arm_r.rotation.z = lerpf(arm_r.rotation.z, -0.05 - 0.05 * sin(Time.get_ticks_msec() * 0.002), minf(1.0, delta * 10.0))
				arm_r.rotation.y = lerpf(arm_r.rotation.y, 0.0, minf(1.0, delta * 10.0))
	# Cola: inercia opuesta al giro del torso durante el espadazo.
	if _dia_bow_t >= 0.0 and arm_l != null and arm_r != null:
		arm_r.rotation = Vector3(-1.5, -0.15, 0.0)
		arm_l.rotation = Vector3(-1.4, 0.55, 0.0)
	tail.rotation.y = lerpf(tail.rotation.y,
		sin(phase * 0.5) * (0.18 * _da_speed_blend + 0.07 * idle_w), minf(1.0, delta * 6.0))
	if _dia_swinging:
		var tw_sw: float = _dia_kf(clampf(_dia_swing_t, 0.0, 1.0),
			[[0.0, 0.0], [0.15, 0.52], [0.52, -0.52], [0.80, -0.60], [1.0, 0.0]])
		tail.rotation.y -= tw_sw * 0.55
	tail.rotation.x = lerpf(tail.rotation.x, _da_fwd * 0.07, minf(1.0, delta * 5.0))
	# Agacharse tras el escudo (estilo Minecraft): el torso baja, se inclina hacia delante
	# y las piernas se abren en una postura firme.
	if _dia_crouch > 0.001:
		var cr: float = _dia_crouch
		body.position.y -= 0.13 * cr
		body.position.z = lerpf(body.position.z, 0.03 * cr, minf(1.0, delta * 14.0))
		body.rotation.x += 0.22 * cr
		if head != null:
			head.rotation.x = lerpf(head.rotation.x, -0.15 * cr, minf(1.0, delta * 12.0))
		leg_l.rotation.x -= 0.24 * cr
		leg_r.rotation.x += 0.20 * cr
		leg_l.rotation.z = lerpf(leg_l.rotation.z, -_da_strafe * 0.07 - 0.16 * cr, minf(1.0, delta * 10.0))
		leg_r.rotation.z = lerpf(leg_r.rotation.z, -_da_strafe * 0.07 + 0.16 * cr, minf(1.0, delta * 10.0))

# Interpolacion por tramos con suavizado (claves: [[tiempo 0..1, valor], ...]).
static func _dia_kf(t: float, keys: Array) -> float:
	if t <= keys[0][0]:
		return keys[0][1]
	for i in range(keys.size() - 1):
		var k0: Array = keys[i]
		var k1: Array = keys[i + 1]
		if t <= k1[0]:
			var u: float = (t - k0[0]) / maxf(0.0001, k1[0] - k0[0])
			u = u * u * (3.0 - 2.0 * u)
			return lerpf(k0[1], k1[1], u)
	return keys[keys.size() - 1][1]

# Pose completa del espadazo de Diamond. Se aplica DESPUES de _animate_shared_body
# y del ciclo de piernas, sumando el tajo encima del idle/caminar.
# Fases: reposo(0) -> amago a la derecha(0.15) -> corte(0.52) -> acompanamiento(0.80) -> reposo(1).
func _dia_apply_swing_pose(delta: float, body: Node3D, head: Node3D, arm_l: Node3D, arm_r: Node3D,
		leg_l: Node3D, leg_r: Node3D, tail: Node3D) -> void:
	var t: float = clampf(_dia_swing_t, 0.0, 1.0)
	# Brazo de la espada: sube y se echa atras a la derecha, barre en horizontal y baja a la izquierda.
	if arm_r != null:
		arm_r.rotation.x = _dia_kf(t, [[0.0, -0.14], [0.15, -0.66], [0.52, -0.44], [0.80, -0.34], [1.0, -0.14]])
		arm_r.rotation.y = _dia_kf(t, [[0.0, 0.0], [0.15, 1.18], [0.52, -1.02], [0.80, -1.18], [1.0, 0.0]])
		arm_r.rotation.z = _dia_kf(t, [[0.0, -0.15], [0.15, -0.08], [0.52, 0.26], [0.80, 0.30], [1.0, -0.15]])
	# Mano libre: se alza delante en el amago y se abre atras como contrapeso en el tajo.
	if arm_l != null:
		arm_l.rotation.x = _dia_kf(t, [[0.0, 0.0], [0.15, -0.72], [0.52, 0.22], [0.80, 0.30], [1.0, 0.0]])
		arm_l.rotation.z = _dia_kf(t, [[0.0, 0.12], [0.15, -0.38], [0.52, -0.48], [0.80, -0.34], [1.0, 0.12]])
		arm_l.rotation.y = lerpf(arm_l.rotation.y, 0.0, minf(1.0, delta * 30.0))
	# Torso: gira a la derecha, latiga a la izquierda, se inclina y da un paso hacia delante.
	var twist: float = _dia_kf(t, [[0.0, 0.0], [0.15, 0.52], [0.52, -0.52], [0.80, -0.60], [1.0, 0.0]])
	body.rotation.y = twist
	body.rotation.x += _dia_kf(t, [[0.0, 0.0], [0.15, -0.05], [0.52, 0.16], [0.80, 0.18], [1.0, 0.0]])
	body.rotation.z += _dia_kf(t, [[0.0, 0.0], [0.15, -0.09], [0.52, 0.08], [0.80, 0.10], [1.0, 0.0]])
	body.position.z = _dia_kf(t, [[0.0, 0.0], [0.15, -0.06], [0.52, 0.13], [0.80, 0.15], [1.0, 0.0]])
	body.position.y += _dia_kf(t, [[0.0, 0.0], [0.15, 0.02], [0.52, -0.05], [0.80, -0.06], [1.0, 0.0]])
	# Cabeza: mantiene la mirada al frente mientras el torso gira e inclina.
	if head != null:
		head.rotation.y = clampf(-twist * 0.78, -0.95, 0.95)
		head.rotation.x = lerpf(head.rotation.x,
			_dia_kf(t, [[0.0, 0.0], [0.15, 0.03], [0.52, -0.07], [0.80, -0.05], [1.0, 0.0]]),
			minf(1.0, delta * 20.0))
	# Piernas: carga el peso atras en el amago y empuja con la pierna izquierda al cortar.
	leg_l.rotation.x += _dia_kf(t, [[0.0, 0.0], [0.15, 0.14], [0.52, -0.28], [0.80, -0.24], [1.0, 0.0]])
	leg_r.rotation.x += _dia_kf(t, [[0.0, 0.0], [0.15, -0.14], [0.52, 0.20], [0.80, 0.17], [1.0, 0.0]])
	leg_l.rotation.z += _dia_kf(t, [[0.0, 0.0], [0.15, -0.08], [0.52, -0.14], [0.80, -0.12], [1.0, 0.0]])
	leg_r.rotation.z += _dia_kf(t, [[0.0, 0.0], [0.15, 0.08], [0.52, 0.16], [0.80, 0.14], [1.0, 0.0]])

# ==============================================================================
# DIAMOND ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â Salto visual (el collider queda en Y=0, solo visuals sube)
# ==============================================================================
# Las balas enemigas pasan por debajo mientras Diamond está en el aire
func is_airborne() -> bool:
	return _dia_jump_active

func _dia_start_jump() -> void:
	if _dia_jump_active: return
	_dia_jump_active = true
	_dia_jump_phase  = "rise"
	_dia_vy = 0.42
	_dia_y = 0.0
	_dia_prev_y = 0.0
	_dia_acc = DIA_TICK
	# La esquiva tiene su propia recarga; saltar siempre se puede
	if _dia_dodge_cd <= 0.0:
		_dia_dodge_cd = 1.5
		is_invulnerable = true
		invuln_timer = 0.5
	if has_dash_nova and bullet_scene:
		var parent = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
		if is_instance_valid(parent):
			for i in range(6):
				var ang = i * (TAU / 6.0)
				var b = bullet_scene.instantiate() as Bullet
				parent.add_child(b)
				b.global_position = Vector3(global_position.x, Bullet.BULLET_Y, global_position.z)
				b.shooter = self
				b.setup(Vector3(cos(ang), 0, sin(ang)), false, 15.0, maxi(1, bullet_damage), "note", homing_bonus, pierce_bonus, bullet_size_mult, false)
	if _dia_shadow == null:
		var quad := QuadMesh.new()
		quad.size = Vector2(1.5, 1.5)
		_dia_shadow = MeshInstance3D.new()
		_dia_shadow.mesh = quad
		var grad := Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		grad.colors = PackedColorArray([Color(0, 0, 0, 0.6), Color(0, 0, 0, 0.4), Color(0, 0, 0, 0.0)])
		var tex := GradientTexture2D.new()
		tex.gradient = grad
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		var sm := StandardMaterial3D.new()
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.albedo_texture = tex
		_dia_shadow.material_override = sm
		_dia_shadow.rotation_degrees.x = -90.0
		_dia_shadow.position.y = 0.03
		_dia_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_dia_shadow)
	_dia_shadow.visible = true
	var jump_dir := Vector3(velocity.x, 0.0, velocity.z)
	if jump_dir.length_squared() > 0.25:
		dash_direction = jump_dir.normalized()
	_ghost_timer = 0.0
	_spawn_dash_ghost()

func _dia_process_jump(delta: float) -> void:
	_dia_dodge_cd = maxf(0.0, _dia_dodge_cd - delta)
	if not _dia_jump_active:
		if Controls.is_pressed("dash_key"):
			_dia_start_jump()   # mantener pulsado = seguir saltando
		else:
			return
	_dia_acc += delta
	while _dia_acc >= DIA_TICK:
		_dia_acc -= DIA_TICK
		_dia_prev_y = _dia_y
		_dia_y += _dia_vy
		_dia_vy = (_dia_vy - 0.08) * 0.98
		if _dia_y <= 0.0 and _dia_vy < 0.0:
			_dia_jump_active = false
			_dia_jump_phase = ""
			visuals.position.y = 0.0
			_dia_shadow.visible = false
			return
		if _dia_jump_phase == "rise" and _dia_y <= _dia_prev_y:
			_spawn_dash_ghost()
		_dia_jump_phase = "rise" if _dia_y > _dia_prev_y else "fall"
	visuals.position.y = maxf(0.0, lerpf(_dia_prev_y, _dia_y, _dia_acc / DIA_TICK)) * DIA_BLOCK
	_dia_shadow.scale = Vector3.ONE * (1.0 - visuals.position.y * 0.2)

func _dia_crit_fx(pos: Vector3) -> void:
	DiaFx.crit(_dia_fx_parent(), pos + Vector3(0.0, 0.9, 0.0))

func _update_cape_physics(delta: float) -> void:
	if _cat_rig.is_empty():
		return
	var segs = _cape_segs
	if segs.is_empty() or segs[0] == null:
		return

	_wind_t += delta
	var dt = minf(delta, 0.05)

	# Proyectar la velocidad mundial al espacio local del gatito (Z+ = frente, X+ = derecha)
	var fwd = Vector3(sin(visuals.rotation.y), 0.0, cos(visuals.rotation.y))
	var right = Vector3(cos(visuals.rotation.y), 0.0, -sin(visuals.rotation.y))
	var fwd_spd = velocity.dot(fwd)
	var lat_spd = velocity.dot(right)
	var yaw_vel = wrapf(visuals.rotation.y - _prev_yaw, -PI, PI) / maxf(0.004, dt)
	_prev_yaw = visuals.rotation.y

	# Objetivo de inclinaciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n X (vuelo hacia atrÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡s al correr/dash!) + brisa constante
	var speed_ratio = clampf(velocity.length() / maxf(1.0, base_speed), 0.0, 2.2)
	var base_billow = 0.22 + maxf(0.0, fwd_spd) * 0.075 + maxf(0.0, -fwd_spd) * -0.04 + speed_ratio * 0.28
	var target_z_root = clampf(-lat_spd * 0.045 - yaw_vel * 0.032, -0.58, 0.58)

	# SimulaciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n resorte-amortiguador por segmento con desfase natural (efecto tela!)
	# Negro: bufanda mÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡s reactiva (menos stiff, mÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡s ondeo)
	var stiff_mult = 0.55 if character_id == "negro" else 1.0
	var damp_mult  = 0.70 if character_id == "negro" else 1.0
	var stiff = _cape_stiff
	var damp  = _cape_damp
	for i in range(3):
		var flutter = sin(_wind_t * (6.5 + i * 2.2) - i * 1.1) * (0.05 + speed_ratio * 0.14)
		var tgt_x = clampf((base_billow * (0.85 if i == 0 else (0.48 if i == 1 else 0.35))) + flutter, -0.45, 1.35)
		if i > 0:
			tgt_x += (_cape_x[i - 1] - _cape_x[i]) * 0.35
		var ax = (tgt_x - _cape_x[i]) * stiff[i] * stiff_mult - _cape_xv[i] * damp[i] * damp_mult
		_cape_xv[i] += ax * dt
		_cape_x[i] = clampf(_cape_x[i] + _cape_xv[i] * dt, -0.5, 1.45)

		var flutter_z = cos(_wind_t * (5.2 + i * 1.8) - i * 0.9) * (0.03 + speed_ratio * 0.08)
		var tgt_z = target_z_root * (0.65 if i == 0 else 0.45) + flutter_z
		var az = (tgt_z - _cape_z[i]) * stiff[i] * stiff_mult - _cape_zv[i] * damp[i] * damp_mult
		_cape_zv[i] += az * dt
		_cape_z[i] = clampf(_cape_z[i] + _cape_zv[i] * dt, -0.65, 0.65)

		var n: Node3D = segs[i]
		n.rotation.x = _cape_x[i]
		n.rotation.z = _cape_z[i]

# --- Utilidades de animacion (sin asignaciones por frame) ----------------------

# Curva de subida suave 0..1 entre t=a y t=b (smoothstep).
static func _ramp(t: float, a: float, b: float) -> float:
	if t <= a:
		return 0.0
	if t >= b:
		return 1.0
	var u: float = (t - a) / (b - a)
	return u * u * (3.0 - 2.0 * u)

# Actualiza la mezcla de marcha (velocidad, direccion local y strafe) para los
# personajes que no usan el ciclo propio de Diamond.
func _update_loco_params(delta: float) -> void:
	var spd_world: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var spd: float = spd_world.length()
	var yaw_now: float = visuals.rotation.y
	var cos_y: float = cos(yaw_now)
	var sin_y: float = sin(yaw_now)
	var local_fwd: float = spd_world.x * sin_y + spd_world.z * cos_y
	var local_side: float = spd_world.x * cos_y - spd_world.z * sin_y
	_da_speed_blend = lerpf(_da_speed_blend, clampf(spd / 4.5, 0.0, 1.0), minf(1.0, delta * 10.0))
	if spd > 0.2:
		_da_fwd = lerpf(_da_fwd, clampf(local_fwd / maxf(0.1, spd), -1.0, 1.0), minf(1.0, delta * 8.0))
		_da_strafe = lerpf(_da_strafe, clampf(local_side / maxf(0.1, spd), -1.0, 1.0), minf(1.0, delta * 8.0))
	else:
		_da_fwd = lerpf(_da_fwd, 0.0, minf(1.0, delta * 5.0))
		_da_strafe = lerpf(_da_strafe, 0.0, minf(1.0, delta * 5.0))

func _animate_cat(delta: float, is_moving: bool) -> void:
	if _cat_rig.is_empty():
		return
	var body: Node3D = _cat_rig["body"]
	var leg_l: Node3D = _cat_rig["leg_l"]
	var leg_r: Node3D = _cat_rig["leg_r"]
	var arm_l: Node3D = _cat_rig.get("arm_l")
	var arm_r: Node3D = _cat_rig.get("arm_r")
	var tail: Node3D = _cat_rig["tail"]
	var jaw: Node3D = _cat_rig.get("jaw")

	# PELU: siesta (acurrucada, respirando despacio)
	if character_id == "pelu" and _pelu_sleeping:
		_walk_time += delta * 2.0
		body.position.y = 0.50 + sin(_walk_time) * 0.018
		body.position.z = 0.0
		body.rotation.x = lerpf(body.rotation.x, 0.42, minf(1.0, delta * 8.0))
		body.rotation.y = lerpf(body.rotation.y, 0.0, minf(1.0, delta * 8.0))
		body.rotation.z = 0.0
		leg_l.rotation.x = lerpf(leg_l.rotation.x, 0.0, minf(1.0, delta * 10.0))
		leg_r.rotation.x = lerpf(leg_r.rotation.x, 0.0, minf(1.0, delta * 10.0))
		if arm_l: arm_l.rotation.x = lerpf(arm_l.rotation.x, 0.65, minf(1.0, delta * 10.0))
		if arm_r: arm_r.rotation.x = lerpf(arm_r.rotation.x, 0.65, minf(1.0, delta * 10.0))
		if jaw != null and jaw.visible: jaw.visible = false
		tail.rotation.y = sin(_walk_time * 0.6) * 0.08
		return

	if character_id == "diamond":
		_animate_diamond(delta)
		return

	# --- Marcha (Gato, Pelu y Negro) ---
	_update_loco_params(delta)
	var blend: float = _da_speed_blend
	var idle_w: float = 1.0 - blend
	var spd_c: float = Vector3(velocity.x, 0.0, velocity.z).length()
	var sgn: float = -1.0 if _da_fwd < -0.1 else 1.0
	var leg_amp: float = 0.84
	var arm_amp: float = 0.62
	var bob_amp: float = 0.075
	var roll_amp: float = 0.075
	var twist_amp: float = 0.12
	var base_lean: float = 0.07
	var arm_z_l: float = -0.10
	var arm_z_r: float = 0.10
	var arm_base: float = 0.0
	var rate: float = 14.5
	if character_id == "negro":
		leg_amp = 0.64; arm_amp = 0.36; bob_amp = 0.060; roll_amp = 0.060; twist_amp = 0.17
		base_lean = 0.12; arm_z_l = 0.12; arm_z_r = -0.12; arm_base = -0.30; rate = 11.5
	elif character_id == "pelu":
		leg_amp = 0.92; arm_amp = 0.70; bob_amp = 0.085; roll_amp = 0.095; twist_amp = 0.10
		base_lean = 0.06; arm_z_l = -0.16; arm_z_r = 0.16; arm_base = -0.08; rate = 16.0

	_walk_time += delta * lerpf(2.0, rate, blend)
	var sw: float = sin(_walk_time)
	var c2: float = cos(_walk_time * 2.0)
	var sw2: float = sin(_walk_time * 2.0)
	var sw_lag: float = sin(_walk_time - 0.7)

	# Piernas: zancada alterna + ligera apertura al desplazarse en diagonal
	leg_l.rotation.x = sw * leg_amp * blend * sgn
	leg_r.rotation.x = -sw * leg_amp * blend * sgn
	var leg_open: float = -_da_strafe * 0.09 * blend
	leg_l.rotation.z = lerpf(leg_l.rotation.z, leg_open, minf(1.0, delta * 10.0))
	leg_r.rotation.z = lerpf(leg_r.rotation.z, leg_open, minf(1.0, delta * 10.0))

	# Brazos: balanceo cruzado (brazo izq con pierna der y viceversa)
	var jitter_idle: float = sin(_walk_time * 2.0) * 0.03 * idle_w
	if arm_l != null:
		arm_l.rotation.x = -sw * arm_amp * blend * sgn + arm_base * (1.0 - blend) + jitter_idle + sin(_walk_time * 3.1) * 0.02 * idle_w
		arm_l.rotation.z = lerpf(arm_l.rotation.z, arm_z_l, minf(1.0, delta * 9.0))
		arm_l.rotation.y = lerpf(arm_l.rotation.y, 0.0, minf(1.0, delta * 10.0))
	if arm_r != null:
		if character_id == "cat":
			# Gato: la mano derecha rasguea la guitarra mientras camina
			arm_r.rotation.x = -0.40 + sw2 * 0.24 * blend + jitter_idle
			arm_r.rotation.z = lerpf(arm_r.rotation.z, 0.12, minf(1.0, delta * 9.0))
			arm_r.rotation.y = lerpf(arm_r.rotation.y, 0.0, minf(1.0, delta * 10.0))
		else:
			arm_r.rotation.x = sw * arm_amp * blend * sgn + arm_base * (1.0 - blend) - jitter_idle - sin(_walk_time * 3.1) * 0.02 * idle_w
			arm_r.rotation.z = lerpf(arm_r.rotation.z, arm_z_r, minf(1.0, delta * 9.0))
			arm_r.rotation.y = lerpf(arm_r.rotation.y, 0.0, minf(1.0, delta * 10.0))

	# Cuerpo: rebote a doble ritmo (alto cuando las piernas se cruzan), inclinacion
	# hacia delante segun velocidad, balanceo lateral y giro de hombros.
	var bob: float = ((0.5 + 0.5 * c2) * bob_amp - (0.5 - 0.5 * c2) * 0.020) * blend
	var lean: float = _da_fwd * base_lean * blend
	if is_dashing: lean += 0.30
	if character_id == "negro":
		if _negro_hakai_active: lean = -0.22
		elif _negro_blocking: lean = 0.20
	_animate_shared_body(delta, body, null, visuals.rotation.y, spd_c, lean, 0.68 + bob)
	body.rotation.z += -sw * roll_amp * blend * sgn
	body.rotation.y = sw * twist_amp * blend * sgn
	body.position.z = lerpf(body.position.z, 0.0, minf(1.0, delta * 16.0))

	# Cola: latigo con retraso respecto a la cadencia
	if tail != null:
		tail.rotation.y = lerpf(tail.rotation.y,
			-sw_lag * 0.42 * blend * sgn + sin(_walk_time * 0.5 + 0.4) * 0.16 * (0.35 + 0.65 * idle_w),
			minf(1.0, delta * 9.0))
		tail.rotation.x = lerpf(tail.rotation.x, 0.05 + 0.12 * blend, minf(1.0, delta * 6.0))

	# --- Ataques y habilidades ---
	if character_id == "negro":
		if _negro_hakai_active:
			if arm_l:
				arm_l.rotation.x = lerpf(arm_l.rotation.x, -0.9, minf(1.0, delta * 14.0))
				arm_l.rotation.z = lerpf(arm_l.rotation.z, 0.55, minf(1.0, delta * 14.0))
			if arm_r:
				arm_r.rotation.x = lerpf(arm_r.rotation.x, -1.1 + sin(_walk_time * 28.0) * 0.06, minf(1.0, delta * 16.0))
				arm_r.rotation.z = lerpf(arm_r.rotation.z, -0.15 + sin(_walk_time * 22.0) * 0.04, minf(1.0, delta * 16.0))
		elif _negro_blocking:
			if arm_r:
				arm_r.rotation.x = lerpf(arm_r.rotation.x, -0.65, minf(1.0, delta * 22.0))
				arm_r.rotation.z = lerpf(arm_r.rotation.z, -0.52, minf(1.0, delta * 22.0))
			if arm_l:
				arm_l.rotation.x = lerpf(arm_l.rotation.x, -0.65, minf(1.0, delta * 22.0))
				arm_l.rotation.z = lerpf(arm_l.rotation.z, 0.52, minf(1.0, delta * 22.0))
		else:
			_anim_negro_slash(body, arm_l, arm_r, leg_l, leg_r, tail)
	elif character_id == "pelu":
		_anim_pelu_bite(delta, body, arm_l, arm_r, leg_l, leg_r, tail, jaw)
	elif character_id == "cat":
		_anim_cat_attack(body, arm_l, arm_r, leg_l, leg_r, tail)

# GATO: acorde profano (amago -> latigazo -> recuperacion). Usa _recoil 1..0 (0.22 s).
func _anim_cat_attack(body: Node3D, arm_l: Node3D, arm_r: Node3D,
		leg_l: Node3D, leg_r: Node3D, tail: Node3D) -> void:
	if _recoil <= 0.0:
		return
	var t: float = clampf(1.0 - _recoil, 0.0, 1.0)
	var wind: float = _ramp(t, 0.0, 0.20) * (1.0 - _ramp(t, 0.20, 0.46))
	var hit: float = _ramp(t, 0.16, 0.40) * (1.0 - _ramp(t, 0.44, 0.94))
	var hold: float = _ramp(t, 0.30, 0.48) * (1.0 - _ramp(t, 0.58, 1.0))
	if arm_r != null:
		arm_r.rotation.x += -1.15 * wind - 0.74 * hit
		arm_r.rotation.z += 0.38 * wind - 0.50 * hit
		arm_r.rotation.y += 0.30 * wind - 0.26 * hit
	if arm_l != null:
		arm_l.rotation.x += -0.55 * wind - 0.98 * hit - 0.50 * hold
		arm_l.rotation.z += 0.12 * wind + 0.36 * hit
		arm_l.rotation.y += -0.18 * hit
	body.rotation.x += -0.20 * wind + 0.26 * hit
	body.rotation.y += 0.26 * wind - 0.30 * hit
	body.rotation.z += -0.10 * wind + 0.12 * hit
	body.position.z += -0.07 * wind + 0.13 * hit
	body.position.y += 0.035 * wind - 0.075 * hit
	leg_l.rotation.x += -0.30 * wind - 0.42 * hit
	leg_r.rotation.x += 0.26 * wind + 0.36 * hit
	leg_l.rotation.z += -0.06 * hit
	leg_r.rotation.z += 0.06 * hit
	if tail != null:
		tail.rotation.y += -0.55 * wind + 0.70 * hit
		tail.rotation.x += -0.18 * wind + 0.22 * hit

# PELU: mordisco (mordida normal 0.62 de fuerza; 3er bocado y mordida de siesta 1.0).
# Fases: carga atras -> embestida con la boca abierta -> chasquido -> recoger.
func _anim_pelu_bite(delta: float, body: Node3D, arm_l: Node3D, arm_r: Node3D,
		leg_l: Node3D, leg_r: Node3D, tail: Node3D, jaw: Node3D) -> void:
	if _pelu_chomp_power <= 0.0:
		if jaw != null and jaw.visible:
			jaw.visible = false
		return
	_pelu_chomp_t += delta
	var t: float = _pelu_chomp_t / PELU_CHOMP_ANIM_DUR
	if t >= 1.0:
		_pelu_chomp_power = 0.0
		if jaw != null:
			jaw.visible = false
		return
	var pw: float = _pelu_chomp_power
	var wind: float = _ramp(t, 0.0, 0.18) * (1.0 - _ramp(t, 0.18, 0.38))
	var lunge: float = _ramp(t, 0.16, 0.40) * (1.0 - _ramp(t, 0.48, 0.84))
	var snap: float = _ramp(t, 0.42, 0.52) * (1.0 - _ramp(t, 0.58, 0.90))
	var chatter: float = sin(t * 52.0) * snap * pw
	body.rotation.x += -0.22 * wind * pw + 0.46 * lunge * pw + chatter * 0.04
	body.rotation.y += 0.10 * wind * pw - 0.10 * lunge * pw
	body.rotation.z += -0.06 * wind * pw + 0.05 * snap * pw
	body.position.z += (-0.10 * wind + 0.34 * lunge + 0.05 * snap) * pw
	body.position.y += (0.05 * wind - 0.11 * lunge + 0.04 * snap) * pw
	leg_l.rotation.x += (-0.22 * wind - 0.55 * lunge - 0.15 * snap) * pw
	leg_r.rotation.x += (0.28 * wind + 0.60 * lunge + 0.22 * snap) * pw
	leg_l.rotation.z += -0.08 * lunge * pw
	leg_r.rotation.z += 0.08 * lunge * pw
	if arm_l != null:
		arm_l.rotation.x += (-0.45 * wind - 1.35 * lunge - 0.55 * snap + chatter * 0.10) * pw
		arm_l.rotation.z += -0.30 * lunge * pw
	if arm_r != null:
		arm_r.rotation.x += (-0.45 * wind - 1.35 * lunge - 0.55 * snap - chatter * 0.10) * pw
		arm_r.rotation.z += 0.30 * lunge * pw
	if tail != null:
		tail.rotation.y += (-0.45 * wind + 0.70 * lunge) * pw
		tail.rotation.x += (0.35 * wind - 0.55 * lunge) * pw
	if jaw != null:
		var open_amt: float = _ramp(t, 0.14, 0.40) * (1.0 - _ramp(t, 0.42, 0.52))
		var show_amt: float = maxf(open_amt, snap)
		if show_amt > 0.02:
			jaw.visible = true
			var sc: float = (0.75 + 0.95 * open_amt + 0.35 * snap) * (0.8 + 0.2 * pw)
			jaw.scale = Vector3(sc * (0.9 + 0.15 * snap), sc * (0.7 + 0.5 * open_amt), sc * (0.8 + 0.9 * open_amt))
			jaw.rotation.x = -0.55 * open_amt + 0.18 * snap
		else:
			jaw.visible = false

# NEGRO: zarpazo con garra alterna (der/izq). _recoil dura 0.33 s: garra extendida,
# barrido cruzado con todo el torso y recogida.
func _anim_negro_slash(body: Node3D, arm_l: Node3D, arm_r: Node3D,
		leg_l: Node3D, leg_r: Node3D, tail: Node3D) -> void:
	if _recoil <= 0.0:
		return
	var t: float = clampf(1.0 - _recoil, 0.0, 1.0)
	var out_w: float = 1.0 - _ramp(t, 0.34, 0.94)
	var sweep: float = _ramp(t, 0.04, 0.46)
	var side: float = 1.0 if _negro_slash_side == 0 else -1.0
	if arm_r != null and arm_l != null:
		var atk: Node3D = arm_r if _negro_slash_side == 0 else arm_l
		var off: Node3D = arm_l if _negro_slash_side == 0 else arm_r
		atk.rotation.x += -1.72 * out_w
		atk.rotation.y += (0.22 - 0.80 * sweep) * out_w * side
		atk.rotation.z += (0.55 - 1.08 * sweep) * out_w * side
		off.rotation.x += 0.52 * out_w
		off.rotation.z += -0.34 * out_w * side
		off.rotation.y += 0.20 * out_w * side
	body.rotation.x += 0.24 * out_w + 0.06 * sweep * out_w
	body.rotation.y += side * (0.46 - 0.90 * sweep) * out_w
	body.rotation.z += side * (0.10 - 0.22 * sweep) * out_w
	body.position.z += 0.16 * out_w
	body.position.y += -0.07 * out_w + 0.03 * sweep * out_w
	leg_l.rotation.x += -0.34 * out_w
	leg_r.rotation.x += 0.30 * out_w
	leg_l.rotation.z += -0.08 * out_w
	leg_r.rotation.z += 0.08 * out_w
	if tail != null:
		tail.rotation.y += -side * (0.58 - 1.05 * sweep) * out_w
		tail.rotation.x += -0.10 * out_w

func _physics_process(delta: float) -> void:
	if is_cinematic_frozen or current_hp <= 0 or _pelu_sleeping:
		velocity = Vector3.ZERO
		return
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer -= delta

	if is_dashing:
		dash_timer -= delta
		_ghost_timer -= delta
		if _ghost_timer <= 0.0:
			_ghost_timer = _dash_ghost_interval
			_spawn_dash_ghost()
		velocity = dash_direction * dash_speed
		move_and_slide()
		global_position.y = 0.0
		if dash_timer <= 0.0:
			is_dashing = false
			velocity = dash_direction * (base_speed * 0.85)
			visuals.scale = Vector3.ONE
		return

	var input_dir = Vector3.ZERO
	if Controls.is_move_up():    input_dir.z -= 1.0
	if Controls.is_move_down():  input_dir.z += 1.0
	if Controls.is_move_left():  input_dir.x -= 1.0
	if Controls.is_move_right(): input_dir.x += 1.0
	input_dir = input_dir.rotated(Vector3.UP, cam_yaw)

	var target_speed = focus_speed if is_focus_mode else base_speed
	if character_id == "diamond" and _dia_blocking:
		target_speed *= 0.4
	if perk_speed_t > 0.0:
		target_speed *= 1.3
	if mage_force_time > 0.0:
		target_speed *= 1.24
	var target_vel = input_dir.normalized() * target_speed if input_dir != Vector3.ZERO else Vector3.ZERO
	var accel = 180.0 if input_dir != Vector3.ZERO else 140.0
	if character_id == "diamond":
		accel = 14.0 if _dia_jump_active else 55.0
	velocity = velocity.move_toward(target_vel, accel * delta)
	velocity.y = 0.0
	move_and_slide()
	# Retroceso al recibir dano (Diamond): desplazamiento aparte que se desvanece.
	if character_id == "diamond" and _dia_hurt_kb.length_squared() > 0.0001:
		move_and_collide(_dia_hurt_kb * delta)
		global_position.y = 0.0
		_dia_hurt_kb = _dia_hurt_kb.move_toward(Vector3.ZERO, DIA_HURT_KB_DECAY * delta)

func _start_dash() -> void:
	preload("res://scripts/perks.gd").dashed(self)
	# Diamond: salto visual en vez de dash
	if character_id == "diamond":
		_dia_start_jump()
		return

	var dir = Vector3.ZERO
	if Controls.is_move_up():    dir.z -= 1.0
	if Controls.is_move_down():  dir.z += 1.0
	if Controls.is_move_left():  dir.x -= 1.0
	if Controls.is_move_right(): dir.x += 1.0
	dir = dir.rotated(Vector3.UP, cam_yaw)

	if dir != Vector3.ZERO: dash_direction = dir.normalized()
	elif velocity.length() > 0.5: dash_direction = Vector3(velocity.x, 0.0, velocity.z).normalized()
	else:
		var m = _aim_world - global_position; m.y = 0.0
		dash_direction = m.normalized() if m.length_squared() > 0.01 else Vector3.FORWARD

	# Ajuste fino del dash según personaje (además de velocidad/duración/recarga)
	if character_id == "mago":
		# Parpadeo: pequeño desplazamiento instantáneo y estela amplia
		_spawn_dash_ghost_at(global_position + dash_direction * dash_speed * dash_duration * 0.55)
		_ghost_timer = _dash_ghost_interval * 0.6
	elif character_id == "catknight":
		# Embestida: estela extra al inicio
		_spawn_dash_ghost_at(global_position - dash_direction * 0.35)
	is_dashing = true
	dash_timer = dash_duration
	dash_cooldown_timer = dash_cooldown
	is_invulnerable = true
	# Negro: mÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡s tiempo de invulnerabilidad en el dash
	invuln_timer = (dash_duration + 0.45) if character_id == "negro" else (dash_duration + 0.08)
	_ghost_timer = 0.0
	# Negro: se hace bolita al dashear
	if character_id == "negro":
		visuals.scale = Vector3(1.0, 0.52, 1.0)   # aplastado en Y = bolita
		# Impulso fuerte en la bufanda
		_cape_xv[0] += 14.0
		_cape_xv[1] += 10.0
		_cape_xv[2] += 7.0
	else:
		visuals.scale = Vector3(0.92, 0.80, 1.22) if character_id == "pelu" else Vector3(0.85, 0.78, 1.32)
		# Impulso extra hacia atrÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡s en la capa!
		_cape_xv[0] += 8.0
		_cape_xv[1] += 5.5
	SoundManager.play_laser()
	_spawn_dash_ghost()

	if has_dash_nova and bullet_scene:
		var parent = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
		for i in range(6):
			var ang = i * (TAU / 6.0)
			var b = bullet_scene.instantiate() as Bullet
			parent.add_child(b)
			b.global_position = Vector3(global_position.x, Bullet.BULLET_Y, global_position.z)
			b.setup(Vector3(cos(ang), 0, sin(ang)), false, 15.0, max(1, bullet_damage), "hairball" if character_id == "pelu" else "note", homing_bonus, pierce_bonus, bullet_size_mult, false)

func _ghost_style() -> Dictionary:
	if _ghost_style_cache.has(character_id):
		return _ghost_style_cache[character_id]
	var mesh: Mesh
	match _dash_shape:
		1:
			var sm := SphereMesh.new(); sm.radius = 0.46; sm.height = 0.95; sm.radial_segments = 7; sm.rings = 4; mesh = sm
		2:
			var cm := CylinderMesh.new(); cm.top_radius = 0.18; cm.bottom_radius = 0.36; cm.height = 1.05; cm.radial_segments = 6; mesh = cm
		3:
			var bm := BoxMesh.new(); bm.size = Vector3(0.62, 1.05, 0.62); mesh = bm
		4:
			var cm2 := CylinderMesh.new(); cm2.top_radius = 0.30; cm2.bottom_radius = 0.16; cm2.height = 1.35; cm2.radial_segments = 5; mesh = cm2
		5:
			var pm := PrismMesh.new(); pm.size = Vector3(0.7, 1.15, 0.55); mesh = pm
		_:
			var cm3 := CylinderMesh.new(); cm3.top_radius = 0.25; cm3.bottom_radius = 0.42; cm3.height = 1.25; cm3.radial_segments = 5; mesh = cm3
	var mat := PS2Materials.make_unshaded(_dash_ghost_color, true)
	var streak_mat := PS2Materials.make_unshaded(Color(_dash_ghost_color.r, _dash_ghost_color.g, _dash_ghost_color.b, _dash_ghost_color.a * 0.55), true)
	var streak_mesh := BoxMesh.new()
	streak_mesh.size = Vector3(0.26, 0.50, 1.0)
	var style := {"mesh": mesh, "mat": mat, "streak_mesh": streak_mesh, "streak_mat": streak_mat}
	_ghost_style_cache[character_id] = style
	return style

func _spawn_dash_ghost() -> void:
	_spawn_dash_ghost_at(global_position)

func _spawn_dash_ghost_at(world_pos: Vector3) -> void:
	var parent = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	if not is_instance_valid(parent): return
	var style: Dictionary = _ghost_style()
	var ghost = MeshInstance3D.new()
	ghost.mesh = style["mesh"]; ghost.material_override = style["mat"]; ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(ghost)
	ghost.global_position = world_pos + Vector3(0, 0.65, 0)
	if dash_direction.length_squared() > 0.001:
		ghost.rotation.y = atan2(dash_direction.x, dash_direction.z)
	if character_id == "pelu":
		ghost.scale = Vector3(1.35, 1.0, 1.35)
	elif character_id == "negro":
		ghost.scale = Vector3(1.0, 0.62, 1.0)
	var tw = ghost.create_tween()
	tw.tween_property(ghost, "scale", Vector3(1.25, 0.05, 1.25), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(ghost, "position:y", 0.2, 0.18)
	tw.tween_callback(ghost.queue_free)
	# Estela alargada (motion blur) en la dirección del movimiento
	if _dash_streak > 0.1 and dash_direction.length_squared() > 0.01:
		var streak = MeshInstance3D.new()
		streak.mesh = style["streak_mesh"]; streak.material_override = style["streak_mat"]; streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(streak)
		var dir: Vector3 = dash_direction.normalized()
		var start_pos: Vector3 = world_pos + Vector3(0, 0.68, 0) + dir * 0.25
		streak.global_position = start_pos
		streak.look_at(start_pos + dir, Vector3.UP)
		streak.scale = Vector3(1.0, 1.0, _dash_streak)
		var tw2 = streak.create_tween()
		tw2.set_parallel(true)
		tw2.tween_property(streak, "scale", Vector3(0.1, 0.05, _dash_streak * 1.35), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw2.tween_property(streak, "global_position", start_pos - dir * 0.45, 0.16)
		tw2.chain().tween_callback(streak.queue_free)

# ==============================================================================
# PELU: BOLAS DE PELO, MORDIDA CADA 3ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Âº BÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂSICO + ONDA, SIESTA DE 3s Y MORDIDAZO
# ==============================================================================
const PeluEffectsClass = preload("res://scripts/pelu_effects.gd")

func _emit_pelu_state() -> void:
	pelu_state_changed.emit(pelu_charge, PELU_CHARGE_MAX, _pelu_sleeping, maxf(0.0, pelu_sleep_timer))

func _heal_exact(amount: float) -> void:
	if current_hp <= 0 or max_hp <= 0:
		return
	var prev = hp_exact
	hp_exact = minf(float(max_hp), hp_exact + amount)
	if is_equal_approx(hp_exact, prev):
		return
	var whole = int(floor(hp_exact))
	if whole != current_hp:
		current_hp = whole
		hp_changed.emit(current_hp, max_hp)
	hp_precise_changed.emit(hp_exact, max_hp)

func absorb_enemy_bullet() -> bool:
	if character_id != "pelu" or not _pelu_sleeping or current_hp <= 0:
		return false
	_heal_exact(PELU_HEAL_PER_BASIC)
	var parent = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	PeluEffectsClass.spawn_absorb(parent, global_position)
	return true

func _process_pelu_sleep(delta: float) -> void:
	if not _pelu_sleeping:
		return
	pelu_sleep_timer -= delta
	if is_instance_valid(_pelu_nap_aura):
		var ph = (PELU_SLEEP_DURATION - maxf(0.0, pelu_sleep_timer)) * 6.0
		_pelu_nap_aura.scale = Vector3.ONE * (1.0 + sin(ph) * 0.12)
	if pelu_sleep_timer <= 0.0:
		_pelu_sleeping = false
		pelu_sleep_timer = 0.0
		pelu_charge = 0
		is_invulnerable = false
		invuln_timer = 0.0
		visuals.visible = true
		if _pelu_nap_aura: _pelu_nap_aura.visible = false
		if _cat_rig.has("eyes") and _pelu_eye_awake_mat != null:
			_cat_rig["eyes"].material_override = _pelu_eye_awake_mat
		_pelu_wake_bite()
	_emit_pelu_state()

func on_pelu_basic_hit() -> void:
	# Solo suma carga cuando una bola de pelo ACIERTA en un enemigo (nunca al vacÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â­o)
	if character_id != "pelu" or _pelu_sleeping or current_hp <= 0:
		return
	if pelu_charge >= PELU_CHARGE_MAX:
		return
	pelu_charge = mini(PELU_CHARGE_MAX, pelu_charge + energy_charge_gain(1))
	_emit_pelu_state()

func on_cat_basic_hit() -> void:
	# Suma carga del laser cuando una bala del gato guerrero acierta a un enemigo
	if character_id != "cat" or _cat_laser_active or current_hp <= 0:
		return
	if cat_laser_charge >= CAT_LASER_CHARGE_MAX:
		return
	cat_laser_charge = mini(CAT_LASER_CHARGE_MAX, cat_laser_charge + energy_charge_gain(1))
	cat_laser_charge_changed.emit(cat_laser_charge, CAT_LASER_CHARGE_MAX, false)

func _shoot_pelu() -> void:
	can_shoot = false
	shoot_timer.start()
	_recoil = 1.0
	var target_parent = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	if not is_instance_valid(target_parent):
		return
	var origin = global_position + Vector3(0.0, 0.78, 0.0)
	var center_dir = _aim_world - origin
	center_dir.y = 0.0
	center_dir = center_dir.normalized() if center_dir.length_squared() > 0.001 else Vector3.FORWARD

	if _pelu_sleeping:
		# Durante la siesta absorbe sus propios bÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡sicos: +0.1 de vida cada uno
		_heal_exact(PELU_HEAL_PER_BASIC)
		PeluEffectsClass.spawn_absorb(target_parent, global_position)
		_emit_pelu_state()
		return

	pelu_basic_count += 1
	# Mordisquillo visual en cada disparo normal (el 3er bocado lo realza despues)
	_pelu_chomp_t = 0.0
	_pelu_chomp_power = 0.62
	var dmg = maxi(1, int(floor(float(bullet_damage + 1) * homing_dmg_mult)))
	var is_c = (crit_chance > 0.0 and randf() < crit_chance)
	var pellets = maxi(1, multishot_count)
	var spread = 0.14 if pellets > 1 else 0.0
	var half = (pellets - 1) * 0.5
	var p_spd = 15.0 * (1.30 if perks.has("ranged_velocity") else 1.0)
	var p_bounce = 1 if perks.has("ranged_ricochet") else 0
	var p_split = perks.has("ranged_split")
	for i in range(pellets):
		var ang = (i - half) * spread
		var b = bullet_scene.instantiate() as Bullet
		target_parent.add_child(b)
		b.global_position = Vector3(origin.x, Bullet.BULLET_Y, origin.z)
		b.shooter = self
		b.setup(center_dir.rotated(Vector3.UP, ang), false, p_spd, dmg * 2 if is_c else dmg, "hairball", homing_bonus, pierce_bonus, bullet_size_mult, is_c)
		b.player_bounces_left = p_bounce
		b.can_split = p_split

	if pelu_basic_count % PELU_BITE_EVERY == 0:
		_pelu_third_bite(target_parent, origin, center_dir, dmg)

	# NO se activa sola al cargar: espera a [Click Derecho]
	_emit_pelu_state()

func _pelu_third_bite(parent: Node3D, origin: Vector3, aim: Vector3, base_dmg: int) -> void:
	var bite_dmg = maxi(9, base_dmg * PELU_THIRD_DMG_MULT)
	_pelu_bite_pose = 1.0
	_pelu_chomp_t = 0.0
	_pelu_chomp_power = 1.0
	PeluEffectsClass.spawn_bite(parent, origin + aim * 0.55, aim, 1.15, false)
	get_tree().call_group("box_manager", "hit_boxes", global_position, aim, PELU_BITE_RADIUS, 0.15)
	var wave_angles: Array = [-0.18, 0.18] if perks.has("pelu_triple_hair") else [0.0]
	for w_ang in wave_angles:
		var w_dir = aim.rotated(Vector3.UP, float(w_ang))
		var wave = bullet_scene.instantiate() as Bullet
		parent.add_child(wave)
		wave.global_position = Vector3(origin.x + w_dir.x * 0.9, Bullet.BULLET_Y, origin.z + w_dir.z * 0.9)
		wave.setup(w_dir, false, 14.0 * (1.30 if perks.has("ranged_velocity") else 1.0), bite_dmg, "pelu_shockwave", 0.0, 8, bullet_size_mult, false)
	SoundManager.play_laser()
	# Mordida de corto alcance hacia donde apunta el ratÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n
	if not is_instance_valid(get_tree()):
		return
	var enemies_now: Array = get_tree().get_nodes_in_group("enemies") if is_instance_valid(get_tree()) else []
	for e in enemies_now:
		if not is_instance_valid(e) or not e.has_method("take_damage"):
			continue
		if ("is_dead" in e and e.is_dead) or ("is_dying" in e and e.is_dying):
			continue
		var to_e = e.global_position - global_position
		to_e.y = 0.0
		var dist = to_e.length()
		if dist > PELU_BITE_RADIUS or dist < 0.01:
			continue
		if aim.dot(to_e / dist) < 0.15:
			continue
		e.take_damage(bite_dmg)

func _pelu_start_sleep() -> void:
	if character_id != "pelu" or _pelu_sleeping or pelu_charge < PELU_CHARGE_MAX:
		return
	_pelu_sleeping = true
	pelu_sleep_timer = PELU_SLEEP_DURATION
	pelu_charge = 0
	is_invulnerable = true
	if _pelu_nap_aura: _pelu_nap_aura.visible = true
	if _cat_rig.has("eyes") and _pelu_eye_sleep_mat != null:
		_cat_rig["eyes"].material_override = _pelu_eye_sleep_mat
	SoundManager.play_upgrade()
	_emit_pelu_state()

func _pelu_wake_bite() -> void:
	var origin = global_position + Vector3(0.0, 0.78, 0.0)
	var aim = _aim_world - origin
	aim.y = 0.0
	aim = aim.normalized() if aim.length_squared() > 0.001 else Vector3.FORWARD
	var parent = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	_pelu_bite_pose = 1.0
	_pelu_chomp_t = 0.0
	_pelu_chomp_power = 1.0
	if is_instance_valid(parent):
		PeluEffectsClass.spawn_bite(parent, origin + aim * 1.4, aim, 5.4, true)
		PeluEffectsClass.spawn_ultimate_ring(parent, global_position, PELU_ULT_RADIUS)
		var blast = SonicBlast._acquire(parent)
		blast.setup(origin + aim * 2.0, aim, Color("#ffb0d4"))
	get_tree().call_group("box_manager", "hit_boxes", global_position, aim, PELU_ULT_RADIUS, PELU_ULT_DOT)
	var scale_dmg = 1.0 + 0.15 * float(bullet_damage - 2)
	var enemies_now: Array = get_tree().get_nodes_in_group("enemies") if is_instance_valid(get_tree()) else []
	for e in enemies_now:
			if not is_instance_valid(e) or not e.has_method("take_damage"):
				continue
			if ("is_dead" in e and e.is_dead) or ("is_dying" in e and e.is_dying):
				continue
			var to_e = e.global_position - global_position
			to_e.y = 0.0
			var dist = to_e.length()
			if dist > PELU_ULT_RADIUS:
				continue
			if dist > 0.01 and aim.dot(to_e / dist) < PELU_ULT_DOT:
				continue
			var base_ult = PELU_ULT_DAMAGE if e is DogBase else PELU_ULT_BOSS_DAMAGE
			e.take_damage(maxi(1, int(round(float(base_ult) * scale_dmg))))
	if is_instance_valid(camera):
		var tw = camera.create_tween()
		for i in range(8):
			var shake_r = (8 - i) * 0.045
			tw.tween_property(camera, "h_offset", randf_range(-shake_r, shake_r), 0.03)
		tw.tween_property(camera, "h_offset", 0.0, 0.03)
	SoundManager.play_gib_explosion()

# ==============================================================================
# GATO GUERRERO: ESPECIAL ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â RAYO LÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚ÂSER DE GUITARRA (45 HITS -> CLICK DERECHO)
# El lÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ser apunta al mouse con un delay de giro, dura 3s y hace DPS directo.
# ==============================================================================

func _cat_start_laser() -> void:
	_cat_laser_active = true
	_cat_laser_timer = CAT_LASER_DURATION
	_cat_laser_dmg_acc = 0.0
	cat_laser_charge = 0
	# DirecciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n inicial: desde el centro hacia el mouse
	var origin = global_position + Vector3(0, 0.78, 0)
	var aim = _aim_world - origin
	aim.y = 0.0
	_cat_laser_dir = aim.normalized() if aim.length_squared() > 0.001 else Vector3.FORWARD
	# Bloquear disparo normal durante el laser
	can_shoot = false
	shoot_timer.stop()
	# Construir el nodo visual del rayo
	_cat_laser_node = _build_laser_visual()
	var parent = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	if is_instance_valid(parent):
		parent.add_child(_cat_laser_node)
	cat_laser_charge_changed.emit(0, CAT_LASER_CHARGE_MAX, true)
	SoundManager.play_gib_explosion()

func _build_laser_visual() -> Node3D:
	var root = Node3D.new()
	root.name = "CatLaser"
	# NÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Âºcleo brillante del rayo: cilindro largo y delgado
	var core_mat = PS2Materials.make_unshaded_unique(Color(0.1, 0.96, 1.0, 0.95), false)
	var core_mesh = CylinderMesh.new()
	core_mesh.top_radius = 0.045
	core_mesh.bottom_radius = 0.045
	core_mesh.height = CAT_LASER_RANGE
	core_mesh.radial_segments = 6
	core_mesh.rings = 1
	var core_mi = MeshInstance3D.new()
	core_mi.name = "LaserCore"
	core_mi.mesh = core_mesh
	core_mi.material_override = core_mat
	core_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(core_mi)
	# Halo exterior translÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Âºcido (bloom fake)
	var halo_mat = PS2Materials.make_unshaded_unique(Color(0.05, 0.85, 1.0, 0.28), true)
	var halo_mesh = CylinderMesh.new()
	halo_mesh.top_radius = 0.22
	halo_mesh.bottom_radius = 0.22
	halo_mesh.height = CAT_LASER_RANGE
	halo_mesh.radial_segments = 6
	halo_mesh.rings = 1
	var halo_mi = MeshInstance3D.new()
	halo_mi.name = "LaserHalo"
	halo_mi.mesh = halo_mesh
	halo_mi.material_override = halo_mat
	halo_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(halo_mi)
	# El cilindro estÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ centrado en su origen, desplazarlo para que empiece en la boquilla
	core_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	core_mi.position = Vector3(0.0, 0.0, -CAT_LASER_RANGE * 0.5)
	halo_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	halo_mi.position = Vector3(0.0, 0.0, -CAT_LASER_RANGE * 0.5)
	return root

func _process_cat_laser(delta: float) -> void:
	_cat_laser_timer -= delta
	if _cat_laser_timer <= 0.0 or current_hp <= 0 or is_cinematic_frozen:
		_cat_stop_laser()
		return

	# Girar la direcciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n del laser hacia el mouse con delay (turn speed limitado)
	# PosiciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n del laser: centro del personaje a altura del cuerpo
	var origin = global_position + Vector3(0, 0.78, 0)
	var to_mouse = _aim_world - origin
	to_mouse.y = 0.0
	if to_mouse.length_squared() > 0.01:
		var target_dir = to_mouse.normalized()
		var cur_ang = atan2(-_cat_laser_dir.x, -_cat_laser_dir.z)
		var tgt_ang = atan2(-target_dir.x, -target_dir.z)
		var diff = wrapf(tgt_ang - cur_ang, -PI, PI)
		var max_turn = CAT_LASER_TURN_SPEED * delta
		var new_ang = cur_ang + clampf(diff, -max_turn, max_turn)
		_cat_laser_dir = Vector3(-sin(new_ang), 0.0, -cos(new_ang)).normalized()

	# Actualizar posiciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n y orientaciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n del visual
	if is_instance_valid(_cat_laser_node):
		_cat_laser_node.global_position = Vector3(origin.x, 0.78, origin.z)
		_cat_laser_node.rotation.y = atan2(-_cat_laser_dir.x, -_cat_laser_dir.z)
		# Pulsar el halo para darle vida
		var pulse = 1.0 + sin(Time.get_ticks_msec() * 0.018) * 0.18
		var halo_mi = _cat_laser_node.get_node_or_null("LaserHalo") as MeshInstance3D
		if halo_mi:
			halo_mi.scale = Vector3(pulse, 1.0, pulse)

	# DaÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â±o continuo por raycast a lo largo del haz
	_cat_laser_dmg_acc += delta
	if _cat_laser_dmg_acc >= 0.08:   # tick de daÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â±o cada 80ms
		_cat_laser_dmg_acc -= 0.08
		_apply_laser_damage()

	# Apuntar la weapon pivot al laser
	if is_instance_valid(weapon_pivot):
		weapon_pivot.rotation.y = atan2(-_cat_laser_dir.x, -_cat_laser_dir.z)

func _apply_laser_damage() -> void:
	if not is_instance_valid(get_tree()):
		return
	get_tree().call_group("box_manager", "hit_boxes", global_position, _cat_laser_dir, CAT_LASER_RANGE, 0.0, 0.8)
	var origin = global_position
	var enemies_now: Array = get_tree().get_nodes_in_group("enemies") if is_instance_valid(get_tree()) else []
	for e in enemies_now:
		if not is_instance_valid(e) or not e.has_method("take_damage"):
			continue
		if ("is_dead" in e and e.is_dead) or ("is_dying" in e and e.is_dying):
			continue
		var to_e = e.global_position - origin
		to_e.y = 0.0
		var dist = to_e.length()
		if dist > CAT_LASER_RANGE or dist < 0.01:
			continue
		# Comprobar si el enemigo estÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ en el cono del haz (ancho de ~0.35 unidades a dist)
		var beam_width = 0.55
		var projected = _cat_laser_dir.dot(to_e / dist)
		if projected < 0.92:   # ~cos(23ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â°)
			# TambiÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â©n revisar distancia perpendicular al eje del haz
			var along = _cat_laser_dir * dist * projected
			var perp = (to_e - along).length()
			if perp > beam_width:
				continue
		var dps = CAT_LASER_BOSS_DPS if not (e is DogBase) else CAT_LASER_DPS
		e.take_damage(maxi(1, int(round(dps * 0.08 * (1.0 + float(bullet_damage - 2) * 0.12)))))

func _cat_stop_laser() -> void:
	_cat_laser_active = false
	_cat_laser_timer = 0.0
	if is_instance_valid(_cat_laser_node):
		# Fade out rÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡pido
		var tw = _cat_laser_node.create_tween()
		tw.tween_property(_cat_laser_node, "scale", Vector3(0.0, 1.0, 0.0), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(_cat_laser_node.queue_free)
		_cat_laser_node = null
	# Reanudar disparo normal
	can_shoot = true
	cat_laser_charge_changed.emit(0, CAT_LASER_CHARGE_MAX, false)

# ==============================================================================
# NEGRO: ZARPAZO C2C, ONDA MEDIA LUNA Y HAKAI
# ==============================================================================

func on_negro_hit() -> void:
	if character_id != "negro" or _negro_hakai_active or current_hp <= 0:
		return
	negro_hakai_charge = mini(NEGRO_HAKAI_CHARGE_MAX, negro_hakai_charge + energy_charge_gain(1))
	negro_state_changed.emit(negro_hakai_charge, NEGRO_HAKAI_CHARGE_MAX, false)

func _shoot_negro() -> void:
	can_shoot = false
	shoot_timer.start()
	_recoil = 1.0
	_negro_slash_side = 1 - _negro_slash_side  # alterna izq/der
	var parent = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	var origin = global_position + Vector3(0.0, 0.78, 0.0)
	var aim = _aim_world - origin
	aim.y = 0.0
	aim = aim.normalized() if aim.length_squared() > 0.001 else Vector3.FORWARD

	# Efecto visual de zarpazo ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â siempre aparece aunque no haya enemigos
	_spawn_slash_visual(parent, origin, aim)

	# Hitbox zarpazo delante
	var slash_range = NEGRO_SLASH_RANGE + negro_slash_range_bonus
	var slash_dmg = NEGRO_SLASH_DMG + (bullet_damage - 2)
	if perks.has("melee_cleave"):
		slash_range += 0.6
		slash_dmg += 1
	var enemies_now: Array = get_tree().get_nodes_in_group("enemies") if is_instance_valid(get_tree()) else []
	for e in enemies_now:
			if not is_instance_valid(e) or not e.has_method("take_damage"): continue
			if ("is_dead" in e and e.is_dead) or ("is_dying" in e and e.is_dying): continue
			var to_e = e.global_position - global_position; to_e.y = 0.0
			if to_e.length() > slash_range: continue
			if aim.dot(to_e.normalized() if to_e.length() > 0.01 else aim) < 0.1: continue
			var out_dmg = maxi(1, slash_dmg)
			if crit_chance > 0.0 and randf() < crit_chance:
				out_dmg *= 2
			e.take_damage(out_dmg)
			on_negro_hit()
			if perks.has("negro_night_step"):
				on_negro_hit()
			if negro_poison_on_hit:
				_apply_negro_poison(e)
			if negro_claw_count >= 2:
				e.take_damage(out_dmg)
				on_negro_hit()
			SoundManager.play_hit()

	get_tree().call_group("box_manager", "hit_boxes", global_position, aim, NEGRO_SLASH_RANGE + negro_slash_range_bonus, 0.1)

	negro_slash_count += 1
	if negro_slash_count % NEGRO_WAVE_EVERY == 0:
		_negro_launch_crescent(parent, origin, aim)

# ==============================================================================
# NEGRO: SWEEP PIXELADO DE GARRAS (8 fotogramas, estilo sweep attack de Minecraft
# sobre un quad acostado, en verde menta). Textura, material y nodos se crean una
# sola vez y se reutilizan en cada zarpazo (cero allocations por ataque).
# ==============================================================================
func _negro_build_claw_sweep() -> void:
	if _negro_claw_tex == null:
		_negro_claw_tex = _negro_make_claw_texture()
	if _negro_claw_mat == null:
		var sm := StandardMaterial3D.new()
		sm.shading_mode     = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.transparency     = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.blend_mode       = BaseMaterial3D.BLEND_MODE_MIX
		sm.cull_mode        = BaseMaterial3D.CULL_DISABLED
		sm.depth_draw_mode  = BaseMaterial3D.DEPTH_DRAW_DISABLED
		sm.texture_filter   = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sm.albedo_texture   = _negro_claw_tex
		sm.albedo_color     = Color(1.0, 1.0, 1.0, 1.0)
		sm.uv1_scale        = Vector3(1.0 / float(NEGRO_CLAW_FRAMES), 1.0, 1.0)
		sm.uv1_offset       = Vector3.ZERO
		_negro_claw_mat = sm
	var parent = _dia_fx_parent()
	if not is_instance_valid(parent):
		return
	if not is_instance_valid(_negro_claw_root):
		_negro_claw_root = Node3D.new()
		_negro_claw_root.name = "NegroClawSweep"
		parent.add_child(_negro_claw_root)
		if _negro_claw_quad == null:
			_negro_claw_quad = QuadMesh.new()
			_negro_claw_quad.size = Vector2(1.0, 1.0)
		var claw_mi := MeshInstance3D.new()
		claw_mi.name = "Claws"
		claw_mi.mesh = _negro_claw_quad
		claw_mi.material_override = _negro_claw_mat
		claw_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Quad acostado en el plano XZ: +V (arriba del sprite) mira al frente (+Z) y +U a la derecha.
		claw_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		claw_mi.position = Vector3(0.0, 0.0, NEGRO_CLAW_FORWARD)
		claw_mi.scale = Vector3(NEGRO_CLAW_SCALE, NEGRO_CLAW_SCALE * float(NEGRO_CLAW_CELL_H) / float(NEGRO_CLAW_CELL_W), 1.0)
		claw_mi.visible = false
		_negro_claw_root.add_child(claw_mi)
		_negro_claw_mi = claw_mi
	if not _negro_claw_prewarmed:
		_negro_claw_prewarmed = true
		_negro_prewarm_claw_sweep()

func _negro_prewarm_claw_sweep() -> void:
	# Dibuja el sweep una vez con alfa minimo bajo el iris de carga para compilar
	# su pipeline antes del primer zarpazo (evita tirones en el primer ataque).
	if not is_instance_valid(_negro_claw_mi) or _negro_claw_mat == null:
		return
	_negro_claw_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0 / 255.0)
	_negro_claw_mi.visible = true
	if is_instance_valid(_negro_claw_root):
		_negro_claw_root.global_position = global_position + Vector3(0.0, NEGRO_CLAW_HEIGHT, 0.0)
	for _i in range(3):
		await get_tree().process_frame
		if not is_instance_valid(self) or not is_instance_valid(_negro_claw_mi):
			return
	if _negro_claw_active:
		return
	_negro_claw_mi.visible = false
	if _negro_claw_mat != null:
		_negro_claw_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)

static func _negro_make_claw_texture() -> ImageTexture:
	var cw: int = NEGRO_CLAW_CELL_W
	var ch: int = NEGRO_CLAW_CELL_H
	var frames: int = NEGRO_CLAW_FRAMES
	var img := Image.create_empty(cw * frames, ch, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var mint := Color(0.84, 1.0, 0.88, 1.0)    # '#' filo menta claro
	var green := Color(0.30, 0.93, 0.46, 1.0)  # 'g' verde NEGRO
	for f in range(frames):
		var rows: Array = NEGRO_CLAW_SWEEP_ART[f]
		var ox: int = f * cw + 1
		for ry in range(rows.size()):
			var row: String = rows[ry]
			for x in range(row.length()):
				var chr: int = row.unicode_at(x)
				if chr == 35:      # '#'
					img.set_pixel(ox + x, 1 + ry, mint)
				elif chr == 103:   # 'g'
					img.set_pixel(ox + x, 1 + ry, green)
	return ImageTexture.create_from_image(img)

func _spawn_slash_visual(parent: Node3D, origin: Vector3, aim: Vector3) -> void:
	# Lanza el sweep de garras en la misma zona y alcance donde salian las garras.
	if not is_instance_valid(parent) or aim.length_squared() < 0.0001:
		return
	var want_parent = _dia_fx_parent()
	if not is_instance_valid(_negro_claw_root) or not is_instance_valid(_negro_claw_mi):
		_negro_build_claw_sweep()
	elif is_instance_valid(want_parent) and _negro_claw_root.get_parent() != want_parent:
		_negro_claw_root.get_parent().remove_child(_negro_claw_root)
		want_parent.add_child(_negro_claw_root)
	if not is_instance_valid(_negro_claw_root) or not is_instance_valid(_negro_claw_mi):
		return
	_negro_claw_active = true
	_negro_claw_t = 0.0
	_negro_claw_frame = 0
	_negro_claw_root.global_position = Vector3(origin.x, NEGRO_CLAW_HEIGHT, origin.z)
	_negro_claw_root.rotation = Vector3(0.0, atan2(aim.x, aim.z), 0.0)
	# Alterna el sentido del barrido (espejado en X), como antes alternaban las garras.
	_negro_claw_root.scale = Vector3(1.0 if _negro_slash_side == 0 else -1.0, 1.0, 1.0)
	if _negro_claw_mat != null:
		_negro_claw_mat.uv1_offset = Vector3.ZERO
		_negro_claw_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	_negro_claw_mi.visible = true

func _negro_update_claw_sweep(delta: float) -> void:
	if not _negro_claw_active:
		return
	if not is_instance_valid(_negro_claw_root) or not is_instance_valid(_negro_claw_mi):
		_negro_claw_active = false
		return
	_negro_claw_t += delta / NEGRO_CLAW_DUR
	if _negro_claw_t >= 1.0:
		_negro_claw_active = false
		_negro_claw_mi.visible = false
		if _negro_claw_mat != null:
			_negro_claw_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
		return
	var f: int = clampi(int(_negro_claw_t * float(NEGRO_CLAW_FRAMES)), 0, NEGRO_CLAW_FRAMES - 1)
	if f != _negro_claw_frame:
		_negro_claw_frame = f
		if _negro_claw_mat != null:
			_negro_claw_mat.uv1_offset = Vector3(float(f) / float(NEGRO_CLAW_FRAMES), 0.0, 0.0)
	# Desvanecido corto solo en el ultimo tramo (la cola del sweep ya se recoge sola).
	var fade_t: float = clampf((_negro_claw_t - 0.88) / 0.12, 0.0, 1.0)
	if _negro_claw_mat != null:
		_negro_claw_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0 - fade_t)

func _apply_negro_poison(enemy: Node3D) -> void:
	if not is_instance_valid(enemy): return
	var tw = create_tween()
	for _i in range(3):
		tw.tween_interval(0.5)
		tw.tween_callback(func():
			if is_instance_valid(enemy) and enemy.has_method("take_damage"):
				enemy.take_damage(1))

func _negro_launch_crescent(parent: Node3D, origin: Vector3, aim: Vector3) -> void:
	if not bullet_scene or not is_instance_valid(parent): return
	var w = bullet_scene.instantiate() as Bullet
	parent.add_child(w)
	w.global_position = Vector3(origin.x, Bullet.BULLET_Y, origin.z)
	w.shooter = self
	w.setup(aim, false, 16.0, maxi(1, NEGRO_WAVE_DMG + negro_wave_dmg_bonus), "crescent_wave", 0.0, 2, 1.8, false)

func _negro_start_hakai() -> void:
	_negro_hakai_active = true
	_negro_hakai_timer = NEGRO_HAKAI_DURATION
	_negro_dmg_acc = 0.0
	negro_hakai_charge = 0
	var origin = global_position + Vector3(0.0, 0.78, 0.0)
	var aim = _aim_world - origin; aim.y = 0.0
	_negro_hakai_dir = aim.normalized() if aim.length_squared() > 0.001 else Vector3.FORWARD
	can_shoot = false; shoot_timer.stop()

	# Efecto de carga: flash verde + esfera de energÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â­a que explota al lanzar
	var par = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	_spawn_hakai_charge_fx(par, origin)

	_negro_hakai_node = _build_hakai_visual()
	if is_instance_valid(par): par.add_child(_negro_hakai_node)
	# El rayo empieza con scale 0 y se expande en 0.18s (animaciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n de apariciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n)
	_negro_hakai_node.scale = Vector3(0.0, 1.0, 0.0)
	var expand_tw = _negro_hakai_node.create_tween()
	expand_tw.tween_property(_negro_hakai_node, "scale", Vector3(1.0, 1.0, 1.0), 0.18)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	negro_state_changed.emit(0, NEGRO_HAKAI_CHARGE_MAX, true)
	SoundManager.play_gib_explosion()

static var _hakai_charge_mat: StandardMaterial3D = null
static var _block_mat: StandardMaterial3D = null
static var _parry_mat: StandardMaterial3D = null

func _spawn_hakai_charge_fx(parent: Node3D, origin: Vector3) -> void:
	if not is_instance_valid(parent): return
	if _hakai_charge_mat == null:
		_hakai_charge_mat = PS2Materials.make_unshaded_unique(Color(0.22, 1.0, 0.36, 0.85), true)
	# Esfera de energÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â­a que crece y explota
	var sphere_m = SphereMesh.new()
	sphere_m.radius = 0.3; sphere_m.height = 0.6; sphere_m.radial_segments = 8; sphere_m.rings = 5
	var fx = MeshInstance3D.new()
	fx.mesh = sphere_m; fx.material_override = _hakai_charge_mat
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(fx)
	fx.global_position = origin
	var tw = fx.create_tween()
	tw.set_parallel(true)
	tw.tween_property(fx, "scale", Vector3(4.5, 4.5, 4.5), 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

	tw.chain().tween_callback(fx.queue_free)
	# 3 anillos de energÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â­a expandiÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â©ndose
	for i in range(3):
		var ring_m = TorusMesh.new()
		ring_m.inner_radius = 0.3; ring_m.outer_radius = 0.5; ring_m.rings = 4; ring_m.ring_segments = 12
		var ring = MeshInstance3D.new()
		ring.mesh = ring_m; ring.material_override = _hakai_charge_mat
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(ring)
		ring.global_position = Vector3(origin.x, 0.15 + i * 0.25, origin.z)
		ring.rotation_degrees = Vector3(90, 0, 0)
		ring.scale = Vector3.ONE * 0.4
		var rtw = ring.create_tween()
		rtw.tween_property(ring, "scale", Vector3.ONE * (2.8 + i * 0.6), 0.22 + i * 0.04)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		rtw.parallel().tween_property(ring, "scale", Vector3.ZERO, 0.22 + i * 0.04)
		rtw.chain().tween_callback(ring.queue_free)

# ==============================================================================
# NEGRO: BLOQUEO Y PARRY
# ==============================================================================

func _spawn_block_visual() -> void:
	if _parry_mat == null:
		_parry_mat = PS2Materials.make_unshaded_unique(Color(0.4, 1.0, 0.5, 0.80), true)
	if _block_mat == null:
		_block_mat = PS2Materials.make_unshaded_unique(Color(0.15, 0.55, 0.25, 0.50), true)
	var par = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	if not is_instance_valid(par): return

	# Nodo raÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â­z del escudo ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â sigue al personaje cada frame via _process_shield
	var shield_root = Node3D.new(); shield_root.name = "ShieldIcon"
	par.add_child(shield_root)

	# Mesh del escudo: forma de escudo herÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ldico (cuerpo + punta + cruz)
	var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Cuerpo rectangular superior
	var bm = BoxMesh.new(); bm.size = Vector3(0.80, 0.70, 0.09)
	st.append_from(bm, 0, Transform3D())
	# Punta inferior (caja rotada 45ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â°)
	var tip = BoxMesh.new(); tip.size = Vector3(0.56, 0.56, 0.09)
	st.append_from(tip, 0, Transform3D(Basis.from_euler(Vector3(0, 0, PI * 0.25)), Vector3(0, -0.60, 0)))
	# Cruz vertical
	var cv = BoxMesh.new(); cv.size = Vector3(0.12, 1.0, 0.11)
	st.append_from(cv, 0, Transform3D())
	# Cruz horizontal
	var ch = BoxMesh.new(); ch.size = Vector3(0.76, 0.12, 0.11)
	st.append_from(ch, 0, Transform3D(Basis(), Vector3(0, 0.10, 0)))
	var shield_mesh = st.commit()

	var shield_mi = MeshInstance3D.new()
	shield_mi.name = "ShieldMesh"
	shield_mi.mesh = shield_mesh
	shield_mi.material_override = _parry_mat   # verde brillante en ventana parry
	shield_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shield_root.add_child(shield_mi)

	_negro_shield_node = shield_root

	# Entrada con rebote
	shield_root.scale = Vector3.ONE * 0.2
	var tw = shield_root.create_tween()
	tw.tween_property(shield_root, "scale", Vector3.ONE * 1.15, 0.10)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(shield_root, "scale", Vector3.ONE, 0.06)
	# DespuÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â©s de la ventana parry ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¾ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ se oscurece (bloqueo normal)
	tw.tween_interval(NEGRO_PARRY_WINDOW)
	tw.tween_property(shield_mi, "material_override", _block_mat, 0.0)

# ==============================================================================
# DIAMOND ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â Espada de diamante, escudo, swing y estela
# ==============================================================================

func _dia_build_sword() -> void:
	if is_instance_valid(_dia_sword_node):
		_dia_sword_node.queue_free()
	_dia_sword_node = DIA_SWORD_SCENE.instantiate() as Node3D
	if not is_instance_valid(_dia_sword_node):
		return
	_dia_sword_node.name = "DiaSword"
	preload("res://scripts/dia_style.gd").style_sword(_dia_sword_node)
	_dia_sword_node.position = Vector3(0.0, -0.47, 0.15)
	_dia_sword_node.rotation_degrees = Vector3(7, 90, 45)
	var arm_mount: Node3D = _cat_rig.get("arm_r")
	if is_instance_valid(arm_mount):
		arm_mount.add_child(_dia_sword_node)
	weapon_pivot.visible = false
	# Diferido: durante _ready() el contenedor de FX aun esta ocupado montando hijos.
	call_deferred("_dia_build_sweep_visual")

func _dia_build_sword_legacy() -> void:
	if _dia_sword_mesh == null:
		var st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# Mango (marrÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n) ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â caja larga y delgada
		var handle = BoxMesh.new(); handle.size = Vector3(0.08, 0.38, 0.08)
		st.append_from(handle, 0, Transform3D(Basis(), Vector3(0, -0.19, 0)))
		# Guarda (cian oscuro) ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â caja ancha y corta
		var guard = BoxMesh.new(); guard.size = Vector3(0.36, 0.09, 0.09)
		st.append_from(guard, 0, Transform3D(Basis(), Vector3(0, 0.0, 0)))
		# Hoja (cian claro) ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â serie de cajas que forman el patrÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n en zigzag de Minecraft
		var blade_w = 0.14; var blade_d = 0.06
		var seg_h = 0.14
		for i in range(7):
			var bm = BoxMesh.new()
			bm.size = Vector3(blade_w * (1.0 - i * 0.06), seg_h, blade_d)
			var offset_x = (1 if i % 2 == 0 else -1) * 0.012 * (i * 0.5)
			st.append_from(bm, 0, Transform3D(Basis(), Vector3(offset_x, 0.095 + i * seg_h, 0)))
		# Punta
		var tip = BoxMesh.new(); tip.size = Vector3(0.06, 0.09, blade_d)
		st.append_from(tip, 0, Transform3D(Basis(), Vector3(0, 0.095 + 7 * seg_h, 0)))
		_dia_sword_mesh = st.commit()

	# Crear el nodo visual de la espada y adjuntarlo al weapon_pivot
	if is_instance_valid(_dia_sword_node):
		_dia_sword_node.queue_free()
	_dia_sword_node = Node3D.new()
	_dia_sword_node.name = "DiaSword"

	# La espada se construye con Y=0 en el centro del mango (donde estÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ la mano).
	# Hoja sube hacia Y+ (5 segmentos = mÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡s corta), pommel va hacia Y-.
	# Hoja cian brillante ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â 5 segmentos
	var blade_mi = MeshInstance3D.new()
	blade_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var blade_st = SurfaceTool.new(); blade_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blade_w2 = 0.13; var blade_d2 = 0.06; var seg_h2 = 0.13
	# La guarda estÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ en Y=0.17 (justo encima del mango), la hoja empieza ahÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â­
	var blade_base = 0.17
	for i in range(5):
		var bm2 = BoxMesh.new()
		bm2.size = Vector3(blade_w2 * (1.0 - i * 0.08), seg_h2, blade_d2)
		var ox = (1 if i % 2 == 0 else -1) * 0.010 * i
		blade_st.append_from(bm2, 0, Transform3D(Basis(), Vector3(ox, blade_base + seg_h2 * 0.5 + i * seg_h2, 0)))
	var tip2 = BoxMesh.new(); tip2.size = Vector3(0.05, 0.08, blade_d2)
	blade_st.append_from(tip2, 0, Transform3D(Basis(), Vector3(0, blade_base + 5 * seg_h2 + 0.04, 0)))
	blade_mi.mesh = blade_st.commit()
	blade_mi.material_override = PS2Materials.make_flat_mat(Color(0.26, 0.82, 0.80), 0.55, 0.20, Color(0.08, 0.40, 0.42), 0.35)
	_dia_sword_node.add_child(blade_mi)

	# Guarda cian oscuro ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â en Y=0.12 (justo arriba del mango)
	var guard_mi = MeshInstance3D.new()
	guard_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gm = BoxMesh.new(); gm.size = Vector3(0.32, 0.08, 0.09)
	guard_mi.mesh = gm
	guard_mi.material_override = PS2Materials.make_flat_mat(Color(0.08, 0.40, 0.44), 0.65)
	guard_mi.position = Vector3(0, 0.12, 0)
	_dia_sword_node.add_child(guard_mi)

	# Mango marrÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â centrado en Y=0 (punto de agarre = mano del personaje)
	var handle_mi = MeshInstance3D.new()
	handle_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var hm = BoxMesh.new(); hm.size = Vector3(0.08, 0.26, 0.08)
	handle_mi.mesh = hm
	handle_mi.material_override = PS2Materials.make_flat_mat(Color(0.35, 0.18, 0.06), 0.80)
	handle_mi.position = Vector3(0, 0.0, 0)
	_dia_sword_node.add_child(handle_mi)

	# Pommel cian ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â debajo del mango
	var pommel_mi = MeshInstance3D.new()
	pommel_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm = BoxMesh.new(); pm.size = Vector3(0.12, 0.08, 0.12)
	pommel_mi.mesh = pm
	pommel_mi.material_override = PS2Materials.make_flat_mat(Color(0.08, 0.40, 0.44), 0.65)
	pommel_mi.position = Vector3(0, -0.17, 0)
	_dia_sword_node.add_child(pommel_mi)




	# Espada en la mano derecha, apuntando hacia adelante
	# Espada en la mano derecha, apuntando hacia adelante
	_dia_sword_node.position = Vector3(0.0, -0.47, 0.15)
	_dia_sword_node.rotation = Vector3.ZERO
	var arm_r_node = _cat_rig.get("arm_r")
	if is_instance_valid(arm_r_node):
		arm_r_node.add_child(_dia_sword_node)
	weapon_pivot.visible = false

func _dia_spawn_shield() -> void:
	if is_instance_valid(_dia_shield_node):
		return
	_dia_shield_node = DIA_SHIELD_SCENE.instantiate() as Node3D
	if not is_instance_valid(_dia_shield_node):
		return
	_dia_shield_node.name = "DiaShield"
	_dia_shield_node.scale = Vector3.ONE * 0.02
	var shield_parent = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	if not is_instance_valid(shield_parent):
		_dia_shield_node.queue_free()
		_dia_shield_node = null
		return
	shield_parent.add_child(_dia_shield_node)
	var appear_tween = _dia_shield_node.create_tween()
	appear_tween.tween_property(_dia_shield_node, "scale", Vector3.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SoundManager.play_laser()

func _dia_spawn_shield_legacy() -> void:
	if _dia_shield_mesh == null:
		var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# Cuerpo del escudo ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â placa rectangular con relieve
		var body_m = BoxMesh.new(); body_m.size = Vector3(0.52, 0.72, 0.07)
		st.append_from(body_m, 0, Transform3D.IDENTITY)
		# Borde lateral izquierdo
		var bl = BoxMesh.new(); bl.size = Vector3(0.06, 0.72, 0.09)
		st.append_from(bl, 0, Transform3D(Basis(), Vector3(-0.29, 0, 0)))
		# Borde lateral derecho
		var br = BoxMesh.new(); br.size = Vector3(0.06, 0.72, 0.09)
		st.append_from(br, 0, Transform3D(Basis(), Vector3( 0.29, 0, 0)))
		# Borde superior
		# Borde superior
		var bt = BoxMesh.new(); bt.size = Vector3(0.64, 0.06, 0.09)
		st.append_from(bt, 0, Transform3D(Basis(), Vector3(0,  0.39, 0)))
		# Punta inferior
		var bp = BoxMesh.new(); bp.size = Vector3(0.30, 0.22, 0.09)
		# Emblema central ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â pequeÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â±a cruz
		var ce = BoxMesh.new(); ce.size = Vector3(0.14, 0.38, 0.08)
		st.append_from(ce, 0, Transform3D(Basis(), Vector3(0, 0.05, 0.075)))
		var ch = BoxMesh.new(); ch.size = Vector3(0.34, 0.14, 0.08)
		st.append_from(ch, 0, Transform3D(Basis(), Vector3(0, 0.08, 0.075)))
		_dia_shield_mesh = st.commit()

	_dia_shield_node = Node3D.new()
	_dia_shield_node.name = "DiaShield"

	var body_mi = MeshInstance3D.new()
	body_mi.mesh = _dia_shield_mesh
	body_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body_mi.material_override = PS2Materials.make_flat_mat(Color(0.26, 0.82, 0.80), 0.55, 0.20, Color(0.08, 0.40, 0.42), 0.35)
	_dia_shield_node.add_child(body_mi)

	_dia_shield_node.scale = Vector3.ONE * 0.02
	var parent = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	if is_instance_valid(parent):
		parent.add_child(_dia_shield_node)
	var tw = _dia_shield_node.create_tween()
	tw.tween_property(_dia_shield_node, "scale", Vector3.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SoundManager.play_laser()

func _dia_swing_sword() -> void:
	if _dia_swinging or _dia_bow_t >= 0.0 or _dia_eat_t >= 0.0: return
	if _dia_combo >= (2 if perks.has("quick_draw") else 3):
		_dia_combo = 0
		_dia_start_bow()
		return
	_dia_combo += 1
	can_shoot = false
	shoot_timer.start()
	_dia_swinging = true
	_dia_swing_t = 0.0
	_dia_swing_side = 1 - _dia_swing_side
	_recoil = 1.0

	# Lanzar el sweep arc visual al inicio del swing
	var origin = global_position + Vector3(0, 0.78, 0)
	var aim = _aim_world - origin; aim.y = 0.0
	aim = aim.normalized() if aim.length_squared() > 0.001 else Vector3.FORWARD
	_dia_swing_yaw = atan2(aim.x, aim.z)
	visuals.rotation.y = _dia_swing_yaw
	_dia_start_sweep(_dia_swing_yaw)
	if is_instance_valid(_dia_sweep_mi):
		_dia_sweep_mi.scale = Vector3.ONE * ((DIA_SLASH_RANGE + _dia_sweep_bonus) * 0.93 / 0.49)
	get_tree().call_group("box_manager", "hit_boxes", global_position, aim, DIA_SLASH_RANGE + _dia_sweep_bonus, DIA_SLASH_MIN_DOT)

	# Aplicar daÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â±o y retroceso a enemigos en rango
	var enemies_now: Array = get_tree().get_nodes_in_group("enemies") if is_instance_valid(get_tree()) else []
	for e in enemies_now:
		if not is_instance_valid(e) or not e.has_method("take_damage"): continue
		if ("is_dead" in e and e.is_dead) or ("is_dying" in e and e.is_dying): continue
		var to_e = e.global_position - global_position; to_e.y = 0.0
		if to_e.length() > DIA_SLASH_RANGE + _dia_sweep_bonus: continue
		if aim.dot(to_e.normalized() if to_e.length() > 0.01 else aim) < DIA_SLASH_MIN_DOT: continue
		var dmg: int = DIA_SLASH_DMG + _dia_bonus_dmg + maxi(0, bullet_damage - 2)
		if perks.has("melee_cleave"):
			dmg += 1
		if _dia_jump_active and _dia_jump_phase == "fall":
			dmg = ceili(dmg * DIA_CRIT_MULT)
			_dia_crit_fx(e.global_position)
		elif crit_chance > 0.0 and randf() < crit_chance:
			dmg *= 2
			_dia_crit_fx(e.global_position)
		e.take_damage(dmg)
		dia_add_hit()
		# Retroceso: empujar al enemigo en direcciÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â³n del swing
		if e.has_method("apply_knockback"):
			e.apply_knockback(aim * DIA_KNOCKBACK * _dia_knockback_mult)
		elif "velocity" in e:
			e.velocity += aim * DIA_KNOCKBACK * _dia_knockback_mult
		SoundManager.play_hit()

func _dia_start_bow() -> void:
	_dia_bow_t = 0.0
	_dia_bow_shot = false
	if _dia_bow == null:
		_dia_bow = DiaFx.make_bow()
		visuals.add_child(_dia_bow)
		_dia_bow.position = Vector3(0.0, 0.85, 0.65)
		_dia_bow.rotation.z = deg_to_rad(50.0)
		var nocked := DiaFx.make_arrow()
		nocked.name = "Nocked"
		_dia_bow.add_child(nocked)
		_dia_bar()
	_dia_bow.visible = true
	_dia_bow.scale = Vector3.ONE * 0.1
	if is_instance_valid(_dia_sword_node):
		_dia_sword_node.visible = false
	_dia_hotbar.show_slot(1)

func _dia_process_bow(delta: float) -> void:
	if _dia_bow_t < 0.0: return
	_dia_bow_t += delta
	_dia_bow.scale = Vector3.ONE * clampf(_dia_bow_t / 0.12, 0.1, 1.0)
	var nocked: Node3D = _dia_bow.get_node("Nocked")
	nocked.visible = not _dia_bow_shot
	nocked.position.z = 0.25 - clampf((_dia_bow_t - 0.12) / 0.3, 0.0, 1.0) * 0.5   # tensar
	if not _dia_bow_shot and _dia_bow_t >= 0.45:
		_dia_bow_shot = true
		var aim := _aim_world - global_position
		aim.y = 0.0
		aim = aim.normalized() if aim.length_squared() > 0.001 else Vector3.FORWARD
		DiaFx.shoot(_dia_fx_parent(), global_position + Vector3(0.0, 0.85, 0.0) + aim * 0.8, aim, self)
		SoundManager.play_hit()
	if _dia_bow_t >= 0.65:
		_dia_bow_t = -1.0
		_dia_bow.visible = false
		if is_instance_valid(_dia_sword_node):
			_dia_sword_node.visible = true
		_dia_hotbar.show_slot(2 if dia_apples > 0 else 0)
		get_tree().create_timer(0.35).timeout.connect(func():
			if _dia_bow_t < 0.0 and dia_apples == 0: _dia_hotbar.box.visible = false)

func _dia_process_swing(delta: float) -> void:
	if _dia_swinging:
		_dia_swing_t += delta / DIA_SWING_DUR
		if _dia_swing_t >= 1.0:
			_dia_swing_t = 1.0
			_dia_swinging = false

# Agachado tras el escudo: se activa al bloquear y se relaja al soltar.
func _dia_update_block_pose(delta: float) -> void:
	var tgt: float = 1.0 if (_dia_blocking and not _dia_swinging and not _dia_jump_active and _dia_jump_phase != "land") else 0.0
	_dia_crouch = move_toward(_dia_crouch, tgt, delta * 7.0)

# ==============================================================================
# DIAMOND ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â Sweep Arc (Minecraft Java Sweep Attack)
# Arco horizontal blanquecino pixelado (8 fotogramas del sweep attack de Minecraft
# sobre un quad acostado). Nodos, textura y material se crean una sola vez.
# ==============================================================================
func _dia_build_sweep_visual() -> void:
	if _dia_sweep_tex == null:
		_dia_sweep_tex = preload("res://scripts/dia_style.gd").sweep_texture(48, DIA_SWEEP_FRAMES)
	if _dia_sweep_mat == null:
		var sm := StandardMaterial3D.new()
		sm.shading_mode     = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.transparency     = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.blend_mode       = BaseMaterial3D.BLEND_MODE_MIX
		sm.cull_mode        = BaseMaterial3D.CULL_DISABLED
		sm.depth_draw_mode  = BaseMaterial3D.DEPTH_DRAW_DISABLED
		sm.texture_filter   = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sm.albedo_texture   = _dia_sweep_tex
		sm.albedo_color     = Color(1.0, 1.0, 1.0, 1.0)
		sm.uv1_scale        = Vector3(1.0 / float(DIA_SWEEP_FRAMES), 1.0, 1.0)
		sm.uv1_offset       = Vector3.ZERO
		_dia_sweep_mat = sm
	var parent = _dia_fx_parent()
	if not is_instance_valid(parent):
		return
	if not is_instance_valid(_dia_sweep_root):
		_dia_sweep_root = Node3D.new()
		_dia_sweep_root.name = "DiaSweepArc"
		parent.add_child(_dia_sweep_root)
		if _dia_sweep_quad == null:
			_dia_sweep_quad = QuadMesh.new()
			_dia_sweep_quad.size = Vector2(1.0, 1.0)
		var arc_mi := MeshInstance3D.new()
		arc_mi.name = "Arc"
		arc_mi.mesh = _dia_sweep_quad
		arc_mi.material_override = _dia_sweep_mat
		arc_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Quad acostado en el plano XZ: +V (arriba del sprite) mira al frente (+Z) y +U a la derecha.
		arc_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		arc_mi.position = Vector3(0.0, 0.0, DIA_SWEEP_FORWARD)
		arc_mi.scale = Vector3.ONE * DIA_SWEEP_SCALE
		arc_mi.visible = false
		_dia_sweep_root.add_child(arc_mi)
		_dia_sweep_mi = arc_mi
	if not _dia_sweep_prewarmed:
		_dia_sweep_prewarmed = true
		_dia_prewarm_sweep()

func _dia_fx_parent() -> Node:
	if is_instance_valid(_bullets_node) and _bullets_node.is_inside_tree():
		return _bullets_node
	var par = get_parent()
	return par if is_instance_valid(par) and par.is_inside_tree() else null

# Dibuja el arco una vez con alfa 0 bajo el iris de carga para compilar su pipeline
# antes del primer espadazo (evita tirones en el primer ataque).
func _dia_prewarm_sweep() -> void:
	if not is_instance_valid(_dia_sweep_mi) or _dia_sweep_mat == null:
		return
	# Alfa minimo (1/255): invisible pero el quad se rasteriza y compila su pipeline.
	_dia_sweep_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0 / 255.0)
	_dia_sweep_mi.visible = true
	if is_instance_valid(_dia_sweep_root):
		_dia_sweep_root.global_position = global_position + Vector3(0.0, DIA_SWEEP_HEIGHT + visuals.position.y, 0.0)
	for _i in range(3):
		await get_tree().process_frame
		if not is_instance_valid(self) or not is_instance_valid(_dia_sweep_mi):
			return
	if _dia_sweep_active:
		return
	_dia_sweep_mi.visible = false
	if _dia_sweep_mat != null:
		_dia_sweep_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)

static func _dia_make_sweep_texture() -> ImageTexture:
	var cell: int = DIA_SWEEP_CELL
	var img := Image.create_empty(cell * DIA_SWEEP_FRAMES, cell, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var white := Color(1.0, 1.0, 1.0, 1.0)
	var gray := Color(1.0, 232.0 / 255.0, 232.0 / 255.0, 1.0)
	for f in range(DIA_SWEEP_FRAMES):
		var rows: Array = DIA_SWEEP_ART[f]
		var ox: int = f * cell + 1
		var oy: int = 1 + 11   # filas 11..20 del lienzo de 32x32 (banda centrada)
		for ry in range(rows.size()):
			var row: String = rows[ry]
			for x in range(row.length()):
				var ch: int = row.unicode_at(x)
				if ch == 35:      # '#'
					img.set_pixel(ox + x, oy + ry, white)
				elif ch == 103:   # 'g'
					img.set_pixel(ox + x, oy + ry, gray)
	return ImageTexture.create_from_image(img)

func _dia_start_sweep(yaw: float) -> void:
	var want_parent = _dia_fx_parent()
	if not is_instance_valid(_dia_sweep_root) or not is_instance_valid(_dia_sweep_mi):
		_dia_build_sweep_visual()
	elif is_instance_valid(want_parent) and _dia_sweep_root.get_parent() != want_parent:
		_dia_sweep_root.get_parent().remove_child(_dia_sweep_root)
		want_parent.add_child(_dia_sweep_root)
	if not is_instance_valid(_dia_sweep_root) or not is_instance_valid(_dia_sweep_mi):
		return
	_dia_sweep_active = true
	_dia_sweep_t = 0.0
	_dia_sweep_frame = 0
	_dia_sweep_root.rotation = Vector3(0.0, yaw, 0.0)
	_dia_sweep_root.global_position = global_position + Vector3(0.0, DIA_SWEEP_HEIGHT + visuals.position.y, 0.0)
	if _dia_sweep_mat != null:
		_dia_sweep_mat.uv1_offset = Vector3.ZERO
		_dia_sweep_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	_dia_sweep_mi.visible = true

func _dia_update_sweep(delta: float) -> void:
	if not _dia_sweep_active:
		return
	if not is_instance_valid(_dia_sweep_root) or not is_instance_valid(_dia_sweep_mi):
		_dia_sweep_active = false
		return
	_dia_sweep_t += delta / DIA_SWEEP_DUR
	if _dia_sweep_t >= 1.0:
		_dia_sweep_active = false
		_dia_sweep_mi.visible = false
		if _dia_sweep_mat != null:
			_dia_sweep_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
		return
	# El arco acompana al jugador manteniendo la orientacion del golpe.
	_dia_sweep_root.global_position = global_position + Vector3(0.0, DIA_SWEEP_HEIGHT + visuals.position.y, 0.0)
	var f: int = clampi(int(_dia_sweep_t * float(DIA_SWEEP_FRAMES)), 0, DIA_SWEEP_FRAMES - 1)
	if f != _dia_sweep_frame:
		_dia_sweep_frame = f
		if _dia_sweep_mat != null:
			_dia_sweep_mat.uv1_offset = Vector3(float(f) / float(DIA_SWEEP_FRAMES), 0.0, 0.0)
	# Desvanecido muy corto solo en el ultimo tramo (la cola del arco ya se encoge sola).
	var fade_t: float = clampf((_dia_sweep_t - 0.88) / 0.12, 0.0, 1.0)
	if _dia_sweep_mat != null:
		_dia_sweep_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0 - fade_t)

func _exit_tree() -> void:
	# El arco vive fuera del jugador (contenedor de FX): limpiarlo al morir/salir.
	_dia_sweep_active = false
	if is_instance_valid(_dia_sweep_root):
		_dia_sweep_root.queue_free()
	_dia_sweep_root = null
	_dia_sweep_mi = null
	# Sweep de garras de NEGRO: mismo contenedor externo.
	_negro_claw_active = false
	if is_instance_valid(_negro_claw_root):
		_negro_claw_root.queue_free()
	_negro_claw_root = null
	_negro_claw_mi = null

func try_diamond_block(incoming_dmg: int, hit_dir: Vector3) -> int:
	if character_id != "diamond" or not _dia_blocking or current_hp <= 0:
		return incoming_dmg
	# DaÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â±o 0, pero empuja al jugador un poco
	var pushback_dir = -hit_dir; pushback_dir.y = 0.0
	if pushback_dir.length_squared() > 0.001:
		velocity += pushback_dir.normalized() * DIA_BLOCK_PUSHBACK
	_dia_spawn_block_hit_fx()
	return 0

func _dia_spawn_block_hit_fx() -> void:
	var parent = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	if not is_instance_valid(parent): return
	var flash = MeshInstance3D.new()
	var fm = SphereMesh.new(); fm.radius = 0.3; fm.height = 0.6
	fm.radial_segments = 6; fm.rings = 3
	flash.mesh = fm
	flash.material_override = PS2Materials.make_unshaded_unique(Color(0.55, 0.95, 0.95, 0.85), true)
	flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(flash)
	if is_instance_valid(_dia_shield_node):
		flash.global_position = _dia_shield_node.global_position
	else:
		flash.global_position = global_position + Vector3(0, 0.78, 0)
	var tw = flash.create_tween()
	tw.tween_property(flash, "scale", Vector3(2.5, 2.5, 2.5), 0.12).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_callback(flash.queue_free)
	SoundManager.play_laser()

# Llamado por bullet.gd cuando un proyectil enemigo golpea a negro bloqueando
func _is_guarding() -> bool:
	if character_id == "negro":
		return _negro_blocking
	return character_id == "catknight" and _knight != null and _knight._blocking

# Bloquear justo antes del golpe: sin daño, el enemigo queda herido y aturdido
func try_melee_parry(attacker: Node3D) -> bool:
	var ok := false
	if character_id == "negro":
		ok = _negro_blocking and _negro_parry_timer > 0.0
	elif character_id == "catknight" and _knight != null:
		ok = _knight.try_melee(attacker)
	if not ok:
		return false
	is_invulnerable = true
	invuln_timer = 0.5
	SoundManager.play_upgrade()
	_parry_text(global_position + Vector3(0, 2.4, 0))
	_stun_enemy.call_deferred(attacker, 4 + maxi(bullet_damage - 1, 0))
	return true

func _stun_enemy(enemy: Node3D, damage: int) -> void:
	if not is_instance_valid(enemy):
		return
	var away := enemy.global_position - global_position
	away.y = 0.0
	if enemy is CharacterBody3D:
		enemy.move_and_collide(away.normalized() * 1.8)
	preload("res://scripts/dia_fx.gd").crit(get_tree().current_scene, enemy.global_position + Vector3(0, 1.0, 0))
	if enemy.has_method("take_damage"):
		enemy.take_damage(damage)
	if "is_dead" in enemy and enemy.is_dead:
		return
	enemy.set_physics_process(false)
	var id := enemy.get_instance_id()
	get_tree().create_timer(1.0, false).timeout.connect(func():
		var e = instance_from_id(id)
		if e != null:
			e.set_physics_process(true))

func _parry_text(at: Vector3) -> void:
	var label := Label3D.new()
	label.text = "¡PARRY!"
	label.font_size = 72
	label.outline_size = 18
	label.pixel_size = 0.009
	label.modulate = Color(1.0, 0.82, 0.25)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	get_tree().current_scene.add_child(label)
	label.global_position = at
	var tw := label.create_tween()
	tw.tween_property(label, "global_position", at + Vector3(0, 0.9, 0), 0.6)
	tw.parallel().tween_property(label, "modulate:a", 0.0, 0.25).set_delay(0.35)
	tw.tween_callback(label.queue_free)

func try_negro_block(incoming_dmg: int, hit_node: Node3D, hit_dir: Vector3) -> int:
	if character_id == "catknight" and _knight != null:
		return _knight.try_block(incoming_dmg, hit_dir)
	if character_id != "negro" or not _negro_blocking or current_hp <= 0:
		return incoming_dmg
	if _negro_parry_timer > 0.0:
		_do_parry(hit_node, hit_dir)
		return 0
	else:
		_spawn_block_hit_fx()
		return maxi(1, int(ceil(float(incoming_dmg) * (1.0 - NEGRO_BLOCK_REDUCTION))))

func _do_parry(_ignored_node: Node3D, bullet_dir: Vector3) -> void:
	# Curar 1 de vida
	_heal_exact(1.0)
	# Efecto visual de parry
	var par = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	if _parry_mat == null:
		_parry_mat = PS2Materials.make_unshaded_unique(Color(0.4, 1.0, 0.5, 0.75), true)
	if is_instance_valid(par):
		var flash_m = SphereMesh.new(); flash_m.radius = 0.6; flash_m.height = 1.2
		flash_m.radial_segments = 7; flash_m.rings = 4
		var flash = MeshInstance3D.new(); flash.mesh = flash_m
		flash.material_override = _parry_mat
		flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		par.add_child(flash)
		flash.global_position = global_position + Vector3(0, 0.78, 0)
		var tw = flash.create_tween()
		tw.tween_property(flash, "scale", Vector3(3.0, 3.0, 3.0), 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

		tw.chain().tween_callback(flash.queue_free)
	var back := -bullet_dir
	back.y = 0.0
	reflect_to_nearest(global_position, back, 4 + maxi(bullet_damage - 1, 0))
	SoundManager.play_upgrade()

# Parry: la bala devuelta busca sola al enemigo más cercano
func reflect_to_nearest(from: Vector3, fallback: Vector3, damage: int) -> void:
	var par = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	if not bullet_scene or not is_instance_valid(par):
		return
	var best: Node3D = null
	var best_d := INF
	var enemies_now: Array = get_tree().get_nodes_in_group("enemies") if is_instance_valid(get_tree()) else []
	for e in enemies_now:
		if not is_instance_valid(e) or ("hp" in e and e.hp <= 0):
			continue
		var d: float = e.global_position.distance_squared_to(from)
		if d < best_d:
			best_d = d
			best = e
	var dir: Vector3 = fallback if best == null else best.global_position - from
	dir.y = 0.0
	if dir.length_squared() < 0.01:
		dir = Vector3.FORWARD
	var shot := func():
		if not is_instance_valid(par):
			return
		var b = bullet_scene.instantiate() as Bullet
		par.add_child(b)
		b.global_position = Vector3(from.x, Bullet.BULLET_Y, from.z)
		b.setup(dir.normalized(), false, 24.0, damage, "note", 1.0, 1, 1.4, true)
	shot.call_deferred()

func _spawn_block_hit_fx() -> void:
	if _block_mat == null:
		_block_mat = PS2Materials.make_unshaded_unique(Color(0.2, 0.7, 0.3, 0.45), true)
	var par = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	if not is_instance_valid(par): return
	var spark_m = SphereMesh.new(); spark_m.radius = 0.3; spark_m.height = 0.6
	spark_m.radial_segments = 5; spark_m.rings = 3
	var spark = MeshInstance3D.new(); spark.mesh = spark_m
	spark.material_override = _block_mat
	spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	par.add_child(spark)
	spark.global_position = global_position + Vector3(0, 0.78, 0)
	var tw = spark.create_tween()
	tw.tween_property(spark, "scale", Vector3(2.0, 2.0, 2.0), 0.10).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

	tw.chain().tween_callback(spark.queue_free)

func _build_hakai_visual() -> Node3D:
	var root = Node3D.new(); root.name = "NegrHakai"
	var core_mat = PS2Materials.make_unshaded_unique(Color(0.18, 1.0, 0.28, 0.98))
	var halo_mat = PS2Materials.make_unshaded_unique(Color(0.08, 0.80, 0.18, 0.30), true)
	var arc_mat  = PS2Materials.make_unshaded_unique(Color(0.40, 1.0, 0.50, 0.70), true)
	# NÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Âºcleo: mÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡s grueso que el laser del gato
	var core_m = CylinderMesh.new(); core_m.top_radius = 0.10; core_m.bottom_radius = 0.10
	core_m.height = NEGRO_HAKAI_RANGE; core_m.radial_segments = 6; core_m.rings = 1
	var core_mi = MeshInstance3D.new(); core_mi.name = "HakaiCore"; core_mi.mesh = core_m
	core_mi.material_override = core_mat; core_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	core_mi.rotation_degrees = Vector3(90, 0, 0); core_mi.position = Vector3(0, 0, -NEGRO_HAKAI_RANGE * 0.5)
	root.add_child(core_mi)
	# Halo grande
	var halo_m = CylinderMesh.new(); halo_m.top_radius = 0.55; halo_m.bottom_radius = 0.55
	halo_m.height = NEGRO_HAKAI_RANGE; halo_m.radial_segments = 6; halo_m.rings = 1
	var halo_mi = MeshInstance3D.new(); halo_mi.name = "HakaiHalo"; halo_mi.mesh = halo_m
	halo_mi.material_override = halo_mat; halo_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo_mi.rotation_degrees = Vector3(90, 0, 0); halo_mi.position = Vector3(0, 0, -NEGRO_HAKAI_RANGE * 0.5)
	root.add_child(halo_mi)
	# 3 arcos elÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â©ctricos giratorios
	for i in range(3):
		var arc_m = CylinderMesh.new(); arc_m.top_radius = 0.025; arc_m.bottom_radius = 0.025
		arc_m.height = NEGRO_HAKAI_RANGE * 0.9; arc_m.radial_segments = 4; arc_m.rings = 1
		var arc_mi = MeshInstance3D.new(); arc_mi.name = "Arc%d" % i; arc_mi.mesh = arc_m
		arc_mi.material_override = arc_mat; arc_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arc_mi.rotation_degrees = Vector3(90 + randf_range(-22, 22), i * 60, randf_range(-15, 15))
		arc_mi.position = Vector3(randf_range(-0.18, 0.18), randf_range(-0.18, 0.18), -NEGRO_HAKAI_RANGE * 0.45)
		root.add_child(arc_mi)
	return root

func _process_negro_hakai(delta: float) -> void:
	_negro_hakai_timer -= delta
	if _negro_hakai_timer <= 0.0 or current_hp <= 0 or is_cinematic_frozen:
		_negro_stop_hakai(); return
	var origin = global_position + Vector3(0.0, 0.78, 0.0)
	var to_mouse = _aim_world - origin; to_mouse.y = 0.0
	if to_mouse.length_squared() > 0.01:
		var target_dir = to_mouse.normalized()
		var cur_ang = atan2(-_negro_hakai_dir.x, -_negro_hakai_dir.z)
		var tgt_ang = atan2(-target_dir.x, -target_dir.z)
		var diff = wrapf(tgt_ang - cur_ang, -PI, PI)
		var new_ang = cur_ang + clampf(diff, -NEGRO_HAKAI_TURN_SPEED * delta, NEGRO_HAKAI_TURN_SPEED * delta)
		_negro_hakai_dir = Vector3(-sin(new_ang), 0.0, -cos(new_ang)).normalized()
	if is_instance_valid(_negro_hakai_node):
		_negro_hakai_node.global_position = Vector3(origin.x, 0.78, origin.z)
		_negro_hakai_node.rotation.y = atan2(-_negro_hakai_dir.x, -_negro_hakai_dir.z)
		# Rota los arcos elÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â©ctricos para efecto de relÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡mpago
		var t = Time.get_ticks_msec() * 0.001
		for i in range(3):
			var arc = _negro_hakai_node.get_node_or_null("Arc%d" % i)
			if arc: arc.rotation_degrees.z = sin(t * (8.0 + i * 3.0)) * 25.0
		var halo_mi = _negro_hakai_node.get_node_or_null("HakaiHalo")
		if halo_mi:
			var pulse = 1.0 + sin(t * 22.0) * 0.22
			halo_mi.scale = Vector3(pulse, 1.0, pulse)
	_negro_dmg_acc += delta
	if _negro_dmg_acc >= 0.08:
		_negro_dmg_acc -= 0.08
		_apply_hakai_damage()
	if is_instance_valid(weapon_pivot):
		weapon_pivot.rotation.y = atan2(-_negro_hakai_dir.x, -_negro_hakai_dir.z)

func _apply_hakai_damage() -> void:
	if not is_instance_valid(get_tree()): return
	get_tree().call_group("box_manager", "hit_boxes", global_position, _negro_hakai_dir, NEGRO_HAKAI_RANGE, 0.0, 0.9)
	var origin = global_position
	var enemies_now: Array = get_tree().get_nodes_in_group("enemies") if is_instance_valid(get_tree()) else []
	for e in enemies_now:
		if not is_instance_valid(e) or not e.has_method("take_damage"): continue
		if ("is_dead" in e and e.is_dead) or ("is_dying" in e and e.is_dying): continue
		var to_e = e.global_position - origin; to_e.y = 0.0
		var dist = to_e.length()
		if dist > NEGRO_HAKAI_RANGE or dist < 0.01: continue
		var projected = _negro_hakai_dir.dot(to_e / dist)
		if projected < 0.90:
			var along = _negro_hakai_dir * dist * projected
			if (to_e - along).length() > 0.65: continue
		var dps = NEGRO_HAKAI_BOSS_DPS if not (e is DogBase) else NEGRO_HAKAI_DPS
		e.take_damage(maxi(1, int(round(dps * 0.08 * (1.0 + float(bullet_damage - 2) * 0.14)))))

func _negro_stop_hakai() -> void:
	_negro_hakai_active = false; _negro_hakai_timer = 0.0
	if is_instance_valid(_negro_hakai_node):
		var tw = _negro_hakai_node.create_tween()
		tw.tween_property(_negro_hakai_node, "scale", Vector3(0.0, 1.0, 0.0), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(_negro_hakai_node.queue_free)
		_negro_hakai_node = null
	can_shoot = true
	negro_state_changed.emit(0, NEGRO_HAKAI_CHARGE_MAX, false)

func _shoot() -> void:
	can_shoot = false
	shoot_timer.start()
	_recoil = 1.0

	if not bullet_scene or not is_instance_valid(muzzle):
		return
	var target_parent = _bullets_node if is_instance_valid(_bullets_node) else get_parent()
	var aim_origin = Vector3(global_position.x, Bullet.BULLET_Y, global_position.z)
	var center_dir = _aim_world - aim_origin
	center_dir.y = 0.0
	center_dir = center_dir.normalized() if center_dir.length_squared() > 0.001 else Vector3.FORWARD.rotated(Vector3.UP, cam_yaw)

	var blast = SonicBlast._acquire(target_parent)
	blast.setup(muzzle.global_position, center_dir, Color("#00f0ff"))

	var def = WEAPON_DEFS[current_weapon]
	var total_pellets = int(def["pellets"]) + (multishot_count - 1)
	var spread = float(def["spread"]) if int(def["pellets"]) > 1 else 0.16
	var w_dmg_bonus = int(def["dmg_bonus"])
	var hom = float(def["homing"]) + homing_bonus
	var prc = int(def["pierce"]) + pierce_bonus
	var spd = float(def["spd"]) * (1.30 if perks.has("ranged_velocity") else 1.0)
	var btype: String = def["type"]
	var size_m = bullet_size_mult
	var c_chance = crit_chance
	var custom_life = -1.0
	var b_bounce = 1 if perks.has("ranged_ricochet") else 0
	var b_split = perks.has("ranged_split")

	match current_weapon:
		"guitar":
			total_pellets += guitar_extra_notes
			w_dmg_bonus += guitar_bonus_dmg
			size_m += guitar_size_bonus
		"crossbow":
			total_pellets += crossbow_extra_bolts
			w_dmg_bonus += crossbow_bonus_dmg
			prc += crossbow_pierce_bonus
			if weapon_class_id == "cannon":
				w_dmg_bonus += 2
				spd *= 0.82
				size_m += 0.15
			if total_pellets > 1:
				spread = 0.08
		"staff":
			total_pellets += staff_extra_orbs
			c_chance = minf(0.90, c_chance + staff_crit_bonus)
			spd += staff_spd_bonus
		"bell_shotgun":
			total_pellets += shotgun_extra_pellets
			if shotgun_tighter_spread:
				spread = 0.085
			prc += shotgun_pierce_bonus
			if shotgun_range_bonus:
				custom_life = 1.05

	var half = (total_pellets - 1) * 0.5
	var raw_dmg = float(bullet_damage + w_dmg_bonus) * float(def.get("dmg_mult", 1.0)) * homing_dmg_mult
	var base_dmg = maxi(1, int(floor(raw_dmg)))

	for i in range(total_pellets):
		var ang = (i - half) * spread
		var is_c = (c_chance > 0.0 and randf() < c_chance)
		var dmg = base_dmg * 2 if is_c else base_dmg
		var bullet = bullet_scene.instantiate() as Bullet
		target_parent.add_child(bullet)
		bullet.global_position = Vector3(muzzle.global_position.x, Bullet.BULLET_Y, muzzle.global_position.z)
		bullet.shooter = self
		bullet.setup(center_dir.rotated(Vector3.UP, ang), false, spd, dmg, btype, hom, prc, size_m, is_c, custom_life)
		bullet.player_bounces_left = b_bounce
		bullet.can_split = b_split

func _on_shoot_timer_timeout() -> void:
	can_shoot = true

var _mage_book: CanvasLayer = null
var _knight: Node3D = null
var mage_shield: bool = false
var mage_force_time: float = 0.0

# Efectos de las zonas de runas
func mage_buff(kind: String) -> void:
	match kind:
		"heal":
			if current_hp > 0 and hp_exact < max_hp:
				hp_exact = minf(float(max_hp), hp_exact + 1.0)
				current_hp = int(floor(hp_exact))
				hp_changed.emit(current_hp, max_hp)
				hp_precise_changed.emit(hp_exact, max_hp)
		"shield":
			mage_shield = true
		"force":
			mage_force_time = 6.0

func take_damage(amount: int, kb_dir: Vector3 = Vector3.ZERO, attacker: Node = null) -> void:
	if is_invulnerable or _pelu_sleeping or current_hp <= 0:
		return
	# Parry o guardia contra golpes cuerpo a cuerpo
	if attacker is Node3D:
		if try_melee_parry(attacker):
			return
		if _is_guarding():
			amount = maxi(1, int(amount / 2.0))
	# Escudo de runa: aguanta un golpe
	if mage_shield:
		mage_shield = false
		is_invulnerable = true
		invuln_timer = invuln_duration
		SoundManager.play_hit()
		return
	# Resistencia: -3% de daño recibido por punto (máximo 30%)
	var res_stat := int(Progression.get_data(race_id).get("res", 0))
	if res_stat > 0 and amount > 0:
		var reduccion := minf(0.30, 0.03 * float(res_stat))
		amount = maxi(1, int(round(float(amount) * (1.0 - reduccion))))
	# Espinas (modificador de Diamond): castiga a atacantes cuerpo a cuerpo cercanos.
	if character_id == "diamond" and _dia_thorns and is_instance_valid(attacker) and attacker.has_method("take_damage"):
		var atk_dist: float = attacker.global_position.distance_to(global_position) if attacker is Node3D else 0.0
		if atk_dist <= DIA_THORNS_RANGE:
			attacker.take_damage(DIA_THORNS_DMG)
	if perks.has("second_wind") and not perks.has("second_wind_used") and hp_exact + dia_gold - float(amount) < 1.0:
		perks["second_wind_used"] = true
		hp_exact = 4.0 + float(amount)
	if dia_gold > 0.0:
		var absorbed := minf(dia_gold, float(amount))
		dia_gold -= absorbed
		amount -= int(absorbed)
	hp_exact = maxf(0.0, hp_exact - float(amount))
	preload("res://scripts/perks.gd").hurt(self)
	current_hp = int(floor(hp_exact))
	hp_changed.emit(current_hp, max_hp)
	hp_precise_changed.emit(hp_exact, max_hp)
	SoundManager.play_player_hurt()
	if current_hp <= 0:
		player_died.emit()
		queue_free()
		return
	is_invulnerable = true
	invuln_timer = invuln_duration
	flash_timer = 0.08
	if character_id == "diamond":
		# Tinte rojo breve + retroceso en la direccion del golpe (estilo Minecraft).
		_dia_hurt_flash = DIA_HURT_FLASH_DUR
		var kd := Vector3(kb_dir.x, 0.0, kb_dir.z)
		if kd.length_squared() > 0.0001:
			_dia_hurt_kb = kd.normalized() * DIA_HURT_KB_SPEED

func apply_upgrade(upgrade_id: String) -> void:
	for item in UpgradePanel.ALL_UPGRADES:
		if item["id"] == upgrade_id and item.has("for"):
			perks[upgrade_id] = true
	var extra: Array = preload("res://scripts/perks.gd").EXTRA.get(upgrade_id, ["", 0])
	match extra[0]:
		"hp":
			max_hp += int(extra[1])
			heal(int(extra[1]))
		"spd":
			base_speed += float(extra[1])
			focus_speed += float(extra[1]) * 0.5
		"inv": invuln_duration += float(extra[1])
		"dashcd":
			_dash_cd_mult *= float(extra[1])
			_refresh_dash_stats()
		"glass":
			max_hp = maxi(3, max_hp - 2)
			hp_exact = minf(hp_exact, float(max_hp))
			current_hp = int(floor(hp_exact))
			hp_changed.emit(current_hp, max_hp)
			hp_precise_changed.emit(hp_exact, max_hp)
		"rate":
			shoot_cooldown *= float(extra[1])
			shoot_timer.wait_time = shoot_cooldown
	match upgrade_id:
		"pelu_heavy", "knight_edge": bullet_damage += 1
		"pelu_rapid":
			shoot_cooldown *= 0.82
			shoot_timer.wait_time = shoot_cooldown
	match upgrade_id:
		"faster_attack":
			fire_rate_mult = maxf(0.45, fire_rate_mult * 0.84)
			if character_id == "pelu":
				shoot_cooldown = maxf(0.14, PELU_BASIC_CD * fire_rate_mult * _weapon_level_cooldown_mult())
			elif character_id == "cat":
				var w_cd = float(WEAPON_DEFS[current_weapon]["cd"]) * (guitar_cd_mult if current_weapon == "guitar" else 1.0) * _weapon_class_cooldown_mult() * _weapon_level_cooldown_mult()
				shoot_cooldown = maxf(0.14, w_cd * fire_rate_mult)
			else:
				shoot_cooldown = maxf(0.14, shoot_cooldown * 0.84)
			shoot_timer.wait_time = shoot_cooldown
		"ranged_velocity":
			bullet_damage += 1
		"melee_cleave":
			if character_id == "diamond":
				_dia_sweep_bonus = minf(1.2, _dia_sweep_bonus + 0.7)
		"melee_guard_counter":
			max_hp += 1
			heal(1)
		"negro_night_step":
			negro_wave_dmg_bonus += 2
		"diamond_netherite":
			_dia_bonus_dmg += 2
		"more_damage":
			bullet_damage += 1
		"multishot":
			multishot_count = mini(3, multishot_count + 1)
		"move_speed":
			base_speed += 1.35
			focus_speed += 0.65
		"heal_and_hp":
			max_hp += 3
			hp_exact = minf(float(max_hp), hp_exact + 5.0)
			current_hp = int(floor(hp_exact))
			hp_changed.emit(current_hp, max_hp)
			hp_precise_changed.emit(hp_exact, max_hp)
		"pogo_shield":
			invuln_duration += 0.38
		"homing_shots":
			homing_bonus = minf(0.42, homing_bonus + 0.18)
			homing_dmg_mult = maxf(0.35, homing_dmg_mult * 0.65)
		"piercing_shots":
			pierce_bonus += 1
		"vampiric_fang":
			vampiric_level += 1
		"dash_nova":
			has_dash_nova = true
		"bullet_size":
			bullet_size_mult = minf(2.0, bullet_size_mult + 0.32)
			bullet_damage += 1
		"crit_pact":
			crit_chance = minf(0.85, crit_chance + 0.22)
		"guitar_chord_echo":
			if not (upgrade_id in owned_weapon_mods): owned_weapon_mods.append(upgrade_id)
			guitar_extra_notes += 1
			guitar_cd_mult = maxf(0.65, guitar_cd_mult * 0.88)
			if current_weapon == "guitar" and character_id != "pelu":
				shoot_cooldown = maxf(0.14, float(WEAPON_DEFS["guitar"]["cd"]) * guitar_cd_mult * fire_rate_mult * _weapon_level_cooldown_mult())
				shoot_timer.wait_time = shoot_cooldown
		"guitar_amp_wave":
			if not (upgrade_id in owned_weapon_mods): owned_weapon_mods.append(upgrade_id)
			guitar_bonus_dmg += 1
			guitar_size_bonus += 0.25
		"crossbow_heavy_bolt":
			if not (upgrade_id in owned_weapon_mods): owned_weapon_mods.append(upgrade_id)
			crossbow_bonus_dmg += 2
			crossbow_pierce_bonus += 1
		"crossbow_double_string":
			if not (upgrade_id in owned_weapon_mods): owned_weapon_mods.append(upgrade_id)
			crossbow_extra_bolts += 1
		"staff_arcane_burst":
			if not (upgrade_id in owned_weapon_mods): owned_weapon_mods.append(upgrade_id)
			staff_extra_orbs += 2
		"staff_curse_siphon":
			if not (upgrade_id in owned_weapon_mods): owned_weapon_mods.append(upgrade_id)
			staff_crit_bonus += 0.18
			staff_spd_bonus += 2.6
		"shotgun_choke":
			if not (upgrade_id in owned_weapon_mods): owned_weapon_mods.append(upgrade_id)
			shotgun_extra_pellets += 3
			shotgun_tighter_spread = true
		"shotgun_shrapnel":
			if not (upgrade_id in owned_weapon_mods): owned_weapon_mods.append(upgrade_id)
			shotgun_pierce_bonus += 1
			shotgun_range_bonus = true
		"negro_longer_claws":
			negro_slash_range_bonus += 0.6
		"negro_poison_claws":
			negro_poison_on_hit = true
		"negro_wave_power":
			negro_wave_dmg_bonus += 2
		"negro_double_swipe":
			negro_claw_count = 2
		"negro_vamp_claws":
			vampiric_level += 1
		"negro_faster_slash":
			shoot_cooldown = maxf(0.22, shoot_cooldown * 0.80)
			shoot_timer.wait_time = shoot_cooldown
		# Modificadores de Diamond (encantamientos estilo Minecraft, moderados)
		"diamond_sharpness":
			_dia_bonus_dmg = mini(2, _dia_bonus_dmg + 1)
		"diamond_knockback":
			_dia_knockback_mult = minf(1.69, _dia_knockback_mult * DIA_KB_MOD_MULT)
		"diamond_haste":
			if not _dia_haste_owned:
				_dia_haste_owned = true
				shoot_cooldown = maxf(0.14, shoot_cooldown * DIA_HASTE_CD_MULT)
				shoot_timer.wait_time = shoot_cooldown
		"diamond_sweep":
			_dia_sweep_bonus = minf(0.5, _dia_sweep_bonus + 0.5)
		"diamond_thorns":
			_dia_thorns = true
