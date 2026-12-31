extends RefCounted
# Rarezas de las mejoras: qué tan seguido salen y cómo se ve su carta.

const TIERS := {
	"comun": {"name": "COMÚN", "color": Color(0.75, 0.78, 0.82), "weight": 100.0, "stars": 1},
	"rara": {"name": "RARA", "color": Color(0.30, 0.62, 1.0), "weight": 55.0, "stars": 2},
	"epica": {"name": "ÉPICA", "color": Color(0.75, 0.35, 1.0), "weight": 25.0, "stars": 3},
	"legendaria": {"name": "LEGENDARIA", "color": Color(1.0, 0.75, 0.15), "weight": 9.0, "stars": 4},
}

# Lo que no está aquí es común
const BY_ID := {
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

# Borde del color de la rareza, etiqueta con estrellas y brillo en las mejores
static func decorate(card: Control, id: String, w: float, h: float) -> void:
	var tier := of(id)
	var color: Color = tier["color"]
	# la legendaria conserva el borde holográfico; las demás lo tapan con su color
	if tier["stars"] < 4:
		_rect(card, Vector2(0, 0), Vector2(w, 9), color)
		_rect(card, Vector2(0, h - 9), Vector2(w, 9), color)
		_rect(card, Vector2(0, 9), Vector2(9, h - 18), color)
		_rect(card, Vector2(w - 9, 9), Vector2(9, h - 18), color)
	else:
		_rect(card, Vector2(-5, -5), Vector2(w + 10, 4), color)
		_rect(card, Vector2(-5, h + 1), Vector2(w + 10, 4), color)
		_rect(card, Vector2(-5, -1), Vector2(4, h + 2), color)
		_rect(card, Vector2(w + 1, -1), Vector2(4, h + 2), color)

	var tag := Label.new()
	tag.text = "%s %s" % ["★".repeat(tier["stars"]), tier["name"]]
	tag.position = Vector2(48, 16)
	tag.size = Vector2(w - 62, 20)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tag.add_theme_font_size_override("font_size", 12)
	tag.add_theme_color_override("font_color", color)
	tag.add_theme_color_override("font_outline_color", Color.BLACK)
	tag.add_theme_constant_override("outline_size", 6)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(tag)

	if tier["stars"] >= 3:   # destello que cruza la carta
		var clip := Control.new()
		clip.size = Vector2(w, 188)
		clip.clip_contents = true
		clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(clip)
		var shine := _rect(clip, Vector2(-90, -40), Vector2(34, 300), Color(1, 1, 1, 0.28))
		shine.rotation = 0.45
		var tw := shine.create_tween().set_loops()
		tw.tween_property(shine, "position:x", w + 150.0, 0.7).from(-90.0)
		tw.tween_interval(0.9 if tier["stars"] == 4 else 1.8)
