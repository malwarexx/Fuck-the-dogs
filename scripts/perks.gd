extends RefCounted
# Mejoras que actúan al golpear o matar enemigos (cada personaje tiene las suyas)

static func _has(perks: Dictionary, list: Array) -> bool:
	return list.any(func(id): return perks.has(id))

# Mejoras sencillas: id -> [efecto, valor]
const EXTRA := {
	"cat_stage": ["full", 1],
	"cat_solo": ["low", 2],
	"cat_fans": ["khe", 0.08],
	"cat_vinyl": ["kboom", 0.18],
	"cat_tempo": ["spd", 0.9],
	"pelu_fluff": ["hp", 3],
	"pelu_claws": ["crit", 0.2],
	"pelu_cuddle": ["near", 1],
	"pelu_yawn": ["kch", 2],
	"pelu_dodge": ["inv", 0.35],
	"negro_shadow": ["spd", 1.2],
	"negro_hide": ["hp", 4],
	"negro_pounce": ["full", 1],
	"negro_rage": ["low", 2],
	"negro_void": ["kboom", 0.2],
	"diamond_heart": ["hp", 3],
	"diamond_crit": ["crit", 0.22],
	"diamond_looting": ["khe", 0.1],
	"diamond_xp": ["kch", 2],
	"diamond_tnt": ["kboom", 0.18],
	"mago_tea": ["hp", 3],
	"mago_slippers": ["spd", 1.0],
	"mago_arcane": ["crit", 0.2],
	"mago_ward": ["inv", 0.35],
	"mago_siphon": ["khe", 0.08],
	"knight_armor": ["hp", 4],
	"knight_dash": ["spd", 1.0],
	"knight_duel": ["near", 1],
	"knight_crit": ["crit", 0.22],
	"knight_charge": ["kch", 2],
}

static func total(perks: Dictionary, kind: String) -> float:
	var sum := 0.0
	for id in perks:
		if EXTRA.has(id) and EXTRA[id][0] == kind:
			sum += float(EXTRA[id][1])
	return sum

static func _charge(p: Node, amount: int) -> void:
	match p.character_id:
		"pelu": p.pelu_charge = mini(p.PELU_CHARGE_MAX, p.pelu_charge + amount)
		"diamond":
			for i in amount: p.dia_add_hit()
		"catknight":
			if p._knight != null:
				p._knight.cooldown = maxf(0.0, p._knight.cooldown - amount * 0.5)

static func damage(enemy: Node3D, amount: int) -> int:
	var p = Main.player_ref
	if not is_instance_valid(p) or p.perks.is_empty():
		return amount
	var perks: Dictionary = p.perks
	var d: float = enemy.global_position.distance_to(p.global_position)
	if enemy.hp >= enemy.max_hp:
		amount += int(total(perks, "full"))
	if p.current_hp <= 3:
		amount += int(total(perks, "low"))
	if d < 3.5:
		amount += int(total(perks, "near"))
	if randf() < total(perks, "crit"):
		amount += 2
	if perks.has("mago_sniper") and d > 7.0:
		amount += 1
	if perks.has("negro_fury") and d < 3.5:
		amount += 1
	if _has(perks, ["negro_reaper", "knight_execute"]) and enemy.hp - amount <= enemy.max_hp * 0.25:
		amount = enemy.hp
	if _has(perks, ["pelu_sticky", "mago_frost"]) and randf() < 0.2:
		preload("res://scripts/rune_bolt.gd").slow(enemy)
	if _has(perks, ["pelu_fish", "knight_blood"]):
		p.perk_hits += 1
		if p.perk_hits >= 12:
			p.perk_hits = 0
			p.heal(1)
	return amount

static func killed(enemy: Node3D) -> void:
	var p = Main.player_ref
	if not is_instance_valid(p):
		return
	if randf() < total(p.perks, "khe"):
		p.heal(1)
	var charge := int(total(p.perks, "kch"))
	if charge > 0:
		_charge(p, charge)
	if not _has(p.perks, ["pelu_bomb", "mago_burst"]) and randf() >= total(p.perks, "kboom"):
		return
	var pos := enemy.global_position
	var tree := enemy.get_tree()
	preload("res://scripts/dia_fx.gd").crit(tree.current_scene, pos + Vector3(0, 0.8, 0))
	var boom := func():
		for e in tree.get_nodes_in_group("enemies"):
			if is_instance_valid(e) and e is DogBase and e.global_position.distance_to(pos) < 2.8:
				e.take_damage(2)
	boom.call_deferred()
