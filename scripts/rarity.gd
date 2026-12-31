extends RefCounted
# Rarezas de las mejoras: qué tan seguido salen y cómo se ve su carta.

const TIERS := {
	"comun": {"name": "COMÚN", "color": Color(0.75, 0.78, 0.82), "weight": 60.0, "stars": 1},
	"rara": {"name": "RARA", "color": Color(0.30, 0.62, 1.0), "weight": 65.0, "stars": 2},
	"epica": {"name": "ÉPICA", "color": Color(0.75, 0.35, 1.0), "weight": 55.0, "stars": 3},
	"legendaria": {"name": "LEGENDARIA", "color": Color(1.0, 0.75, 0.15), "weight": 30.0, "stars": 4},
}

# Lo que no está aquí es común
const BY_ID := {
	"cat_o3": "rara",
	"cat_o4": "rara",
	"cat_o5": "rara",
	"cat_o6": "legendaria",
	"cat_o7": "legendaria",
	"cat_o8": "legendaria",
	"cat_o9": "legendaria",
	"pelu_o3": "rara",
	"pelu_o4": "rara",
	"pelu_o5": "rara",
	"pelu_o6": "legendaria",
	"pelu_o7": "legendaria",
	"pelu_o8": "legendaria",
	"pelu_o9": "legendaria",
	"negro_o3": "rara",
	"negro_o4": "rara",
	"negro_o5": "rara",
	"negro_o6": "legendaria",
	"negro_o7": "legendaria",
	"negro_o8": "legendaria",
	"negro_o9": "legendaria",
	"diamond_o3": "rara",
	"diamond_o4": "rara",
	"diamond_o5": "rara",
	"diamond_o6": "legendaria",
	"diamond_o7": "legendaria",
	"diamond_o8": "legendaria",
	"diamond_o9": "legendaria",
	"mago_o3": "rara",
	"mago_o4": "rara",
	"mago_o5": "rara",
	"mago_o6": "legendaria",
	"mago_o7": "legendaria",
	"mago_o8": "legendaria",
	"mago_o9": "legendaria",
	"catknight_o3": "rara",
	"catknight_o4": "rara",
	"catknight_o5": "rara",
	"catknight_o6": "legendaria",
	"catknight_o7": "legendaria",
	"catknight_o8": "legendaria",
	"catknight_o9": "legendaria",
	"cat_x0": "epica",
	"cat_x1": "rara",
	"cat_x2": "rara",
	"cat_x3": "epica",
	"cat_x4": "rara",
	"pelu_x0": "epica",
	"pelu_x1": "rara",
	"pelu_x2": "rara",
	"pelu_x3": "epica",
	"pelu_x4": "rara",
	"negro_x0": "epica",
	"negro_x1": "rara",
	"negro_x2": "rara",
	"negro_x3": "epica",
	"negro_x4": "rara",
	"diamond_x0": "epica",
	"diamond_x1": "rara",
	"diamond_x2": "rara",
	"diamond_x3": "epica",
	"diamond_x4": "rara",
	"mago_x0": "epica",
	"mago_x1": "rara",
	"mago_x2": "rara",
	"mago_x3": "epica",
	"mago_x4": "rara",
	"catknight_x0": "epica",
	"catknight_x1": "rara",
	"catknight_x2": "rara",
	"catknight_x3": "epica",
	"catknight_x4": "rara",
	"cat_stage": "rara",
	"pelu_claws": "rara",
	"negro_pounce": "rara",
	"diamond_crit": "rara",
	"mago_arcane": "rara",
	"knight_crit": "rara",
	"cat_vinyl": "epica",
	"negro_void": "epica",
	"diamond_tnt": "epica",
	"pelu_dodge": "epica",
	"mago_ward": "epica",
	"knight_armor": "epica",
	"cat_solo": "legendaria",
	"negro_rage": "legendaria",
	"homing_shots": "rara", "piercing_shots": "rara", "bullet_size": "rara", "crit_pact": "rara",
	"guitar_chord_echo": "rara", "guitar_amp_wave": "rara", "crossbow_heavy_bolt": "rara", "crossbow_double_string": "rara",
	"staff_arcane_burst": "rara", "staff_curse_siphon": "rara", "shotgun_choke": "rara", "shotgun_shrapnel": "rara",
	"negro_longer_claws": "rara", "negro_wave_power": "rara", "negro_faster_slash": "rara",
	"diamond_sharpness": "rara", "diamond_knockback": "rara", "diamond_haste": "rara",
	"multishot": "epica", "vampiric_fang": "epica", "dash_nova": "epica", "negro_poison_claws": "epica",
	"negro_vamp_claws": "epica", "diamond_sweep": "epica", "cat_amp": "epica", "pelu_static": "epica",
	"pelu_dream": "epica", "negro_hunger": "epica", "diamond_emerald": "epica", "mago_ink": "epica", "knight_oath": "epica",
	"negro_double_swipe": "legendaria", "diamond_thorns": "legendaria", "cat_encore": "legendaria",
	"negro_blackflash": "legendaria", "diamond_quake": "legendaria", "mago_familiar": "legendaria", "knight_counter": "legendaria",
	"ranged_velocity": "rara", "ranged_ricochet": "epica", "ranged_split": "legendaria",
	"melee_cleave": "rara", "melee_momentum": "epica", "melee_guard_counter": "rara",
	"cat_bass_drop": "rara", "pelu_triple_hair": "epica", "negro_night_step": "rara",
	"diamond_netherite": "legendaria", "mago_double_ink": "epica", "knight_royal_guard": "epica",
}

static func of(id: String) -> Dictionary:
	return TIERS[BY_ID.get(id, "comun")]

# Sortea cartas sin repetir: las raras salen menos
static func pick(pool: Array, amount: int) -> Array:
	var rest := pool.duplicate()
	var out: Array = []
	while out.size() < amount and not rest.is_empty():
		var total := 0.0
		for item in rest:
			total += of(item["id"])["weight"]
		var roll := randf() * total
		var chosen := rest.size() - 1
		for i in rest.size():
			roll -= of(rest[i]["id"])["weight"]
			if roll <= 0.0:
				chosen = i
				break
		out.append(rest[chosen])
		rest.remove_at(chosen)
	return out

static func _rect(card: Control, pos: Vector2, size: Vector2, color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = pos
	r.size = size
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(r)
	return r

# La rareza solo cambia el marco de la carta
static func decorate(card: Control, id: String, w: float, h: float) -> void:
	var tier := of(id)
	var color: Color = tier["color"]
	_rect(card, Vector2(0, 0), Vector2(w, 9), color)
	_rect(card, Vector2(0, h - 9), Vector2(w, 9), color)
	_rect(card, Vector2(0, 9), Vector2(9, h - 18), color)
	_rect(card, Vector2(w - 9, 9), Vector2(9, h - 18), color)
	# línea interior y esquinas, más claras
	var light := color.lightened(0.45)
	_rect(card, Vector2(3, 3), Vector2(w - 6, 2), light)
	_rect(card, Vector2(3, h - 5), Vector2(w - 6, 2), light)
	_rect(card, Vector2(3, 5), Vector2(2, h - 10), light)
	_rect(card, Vector2(w - 5, 5), Vector2(2, h - 10), light)
	for corner in [Vector2(-2, -2), Vector2(w - 14, -2), Vector2(-2, h - 14), Vector2(w - 14, h - 14)]:
		_rect(card, corner, Vector2(16, 16), color)
		_rect(card, corner + Vector2(5, 5), Vector2(6, 6), light)
