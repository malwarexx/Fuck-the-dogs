extends RefCounted
# Mejoras que actúan al golpear o matar enemigos (cada personaje tiene las suyas)

static func _has(perks: Dictionary, list: Array) -> bool:
	return list.any(func(id): return perks.has(id))

# Mejoras sencillas: id -> [efecto, valor]
const EXTRA := {
	"cat_o0": ["healthy", 1],
	"cat_o1": ["dashcd", 0.75],
	"cat_o2": ["kspd", 2.5],
	"cat_o3": ["combo", 3],
	"cat_o4": ["kch", 3],
	"cat_o5": ["frenzy", 3],
	"cat_o6": ["shield", 25],
	"cat_o7": ["pulse", 6],
	"cat_o8": ["dashhit", 3],
	"cat_o9": ["glass", 2],
	"pelu_o0": ["healthy", 1],
	"pelu_o1": ["dashcd", 0.75],
	"pelu_o2": ["kspd", 2.5],
	"pelu_o3": ["combo", 3],
	"pelu_o4": ["kch", 3],
	"pelu_o5": ["frenzy", 3],
	"pelu_o6": ["shield", 25],
	"pelu_o7": ["pulse", 6],
	"pelu_o8": ["dashhit", 3],
	"pelu_o9": ["glass", 2],
	"negro_o0": ["healthy", 1],
	"negro_o1": ["dashcd", 0.75],
	"negro_o2": ["kspd", 2.5],
	"negro_o3": ["combo", 3],
	"negro_o4": ["kch", 3],
	"negro_o5": ["frenzy", 3],
	"negro_o6": ["shield", 25],
	"negro_o7": ["pulse", 6],
	"negro_o8": ["dashhit", 3],
	"negro_o9": ["glass", 2],
	"diamond_o0": ["healthy", 1],
	"diamond_o1": ["inv", 0.3],
	"diamond_o2": ["kspd", 2.5],
	"diamond_o3": ["combo", 3],
	"diamond_o4": ["kch", 3],
	"diamond_o5": ["frenzy", 3],
	"diamond_o6": ["shield", 25],
	"diamond_o7": ["pulse", 6],
	"diamond_o8": ["dashhit", 3],
	"diamond_o9": ["glass", 2],
	"mago_o0": ["healthy", 1],
	"mago_o1": ["dashcd", 0.75],
	"mago_o2": ["kspd", 2.5],
	"mago_o3": ["combo", 3],
	"mago_o4": ["kch", 3],
	"mago_o5": ["frenzy", 3],
	"mago_o6": ["shield", 25],
	"mago_o7": ["pulse", 6],
	"mago_o8": ["dashhit", 3],
	"mago_o9": ["glass", 2],
	"catknight_o0": ["healthy", 1],
	"catknight_o1": ["dashcd", 0.75],
	"catknight_o2": ["kspd", 2.5],
	"catknight_o3": ["combo", 3],
	"catknight_o4": ["kch", 3],
	"catknight_o5": ["frenzy", 3],
	"catknight_o6": ["shield", 25],
	"catknight_o7": ["pulse", 6],
	"catknight_o8": ["dashhit", 3],
	"catknight_o9": ["glass", 2],
	"cat_x0": ["regen", 30],
	"cat_x1": ["thorns", 3],
	"cat_x2": ["slow", 0.18],
	"cat_x3": ["chain", 0.18],
	"cat_x4": ["rate", 0.9],
	"pelu_x0": ["regen", 30],
	"pelu_x1": ["thorns", 3],
	"pelu_x2": ["slow", 0.18],
	"pelu_x3": ["chain", 0.18],
	"pelu_x4": ["rate", 0.9],
	"negro_x0": ["regen", 30],
	"negro_x1": ["thorns", 3],
	"negro_x2": ["slow", 0.18],
	"negro_x3": ["chain", 0.18],
	"negro_x4": ["spd", 1.0],
	"diamond_x0": ["regen", 30],
	"diamond_x1": ["thorns", 3],
	"diamond_x2": ["slow", 0.18],
	"diamond_x3": ["chain", 0.18],
	"diamond_x4": ["spd", 1.0],
	"mago_x0": ["regen", 30],
	"mago_x1": ["thorns", 3],
	"mago_x2": ["slow", 0.18],
	"mago_x3": ["chain", 0.18],
	"mago_x4": ["spd", 1.0],
	"catknight_x0": ["regen", 30],
	"catknight_x1": ["thorns", 3],
	"catknight_x2": ["slow", 0.18],
	"catknight_x3": ["chain", 0.18],
	"catknight_x4": ["inv", 0.35],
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
	"melee_guard_counter": ["thorns", 4],
	"cat_bass_drop": ["near", 1],
	"diamond_netherite": ["hp", 2],
	"knight_royal_guard": ["rate", 0.85],
}

static func total(perks: Dictionary, kind: String) -> float:
	var sum := 0.0
	for id in perks:
		if EXTRA.has(id) and EXTRA[id][0] == kind:
			sum += float(EXTRA[id][1])
	return sum

static func _charge(p: Node, amount: int) -> void:
	# La estadística de ENERGÍA aumenta la carga ganada (+8% por punto).
	var amt: int = p.energy_charge_gain(amount) if p.has_method("energy_charge_gain") else amount
	match p.character_id:
		"cat": p.cat_laser_charge = mini(p.CAT_LASER_CHARGE_MAX, p.cat_laser_charge + amt)
		"negro": p.negro_hakai_charge = mini(p.NEGRO_HAKAI_CHARGE_MAX, p.negro_hakai_charge + amt)
		"mago":
			if p._mage_book != null:
				p._mage_book.zone_cooldown = maxf(0.0, p._mage_book.zone_cooldown - float(amt) * 0.5)
		"pelu": p.pelu_charge = mini(p.PELU_CHARGE_MAX, p.pelu_charge + amt)
		"diamond":
			# dia_add_hit aplica internamente el bonus de energía por golpe
			for i in amount: p.dia_add_hit()
		"catknight":
			if p._knight != null:
				p._knight.cooldown = maxf(0.0, p._knight.cooldown - float(amt) * 0.5)

static var _chaining := false

static func _around(p: Node, radius: float, dmg: int) -> void:
	for e in p.get_tree().get_nodes_in_group("enemies"):
		if e.has_method("take_damage") and e.global_position.distance_to(p.global_position) < radius:
			preload("res://scripts/dia_fx.gd").crit(p.get_tree().current_scene, e.global_position + Vector3(0, 0.8, 0))
			e.take_damage(dmg)

static func dashed(p: Node) -> void:
	var dmg := int(total(p.perks, "dashhit"))
	if dmg <= 0:
		return
	var boom := func():
		if is_instance_valid(p):
			_around(p, 3.0, dmg)
	p.get_tree().create_timer(0.18, false).timeout.connect(boom)

# true cada `every` segundos mientras se tenga una mejora de ese efecto
static func _every(p: Node, kind: String, delta: float) -> bool:
	var every := total(p.perks, kind)
	if every <= 0.0:
		return false
	var t := float(p.get_meta(kind, 0.0)) + delta
	p.set_meta(kind, 0.0 if t >= every else t)
	return t >= every

static func tick(p: Node, delta: float) -> void:
	p.perk_speed_t = maxf(0.0, p.perk_speed_t - delta)
	p.perk_rage_t = maxf(0.0, p.perk_rage_t - delta)
	if _every(p, "shield", delta):
		p.mage_shield = true
	if _every(p, "pulse", delta):
		_around(p, 3.5, 2)
	var every := 0.0
	for id in p.perks:
		if EXTRA.has(id) and EXTRA[id][0] == "regen":
			every = float(EXTRA[id][1])
	if every <= 0.0:
		return
	p.set_meta("regen", float(p.get_meta("regen", 0.0)) + delta)
	if p.get_meta("regen") >= every:
		p.set_meta("regen", 0.0)
		p.heal(1)

static func hurt(p: Node) -> void:
	var dmg := int(total(p.perks, "thorns"))
	if dmg <= 0:
		return
	var tree := p.get_tree()
	var boom := func():
		if not is_instance_valid(p):
			return
		for e in tree.get_nodes_in_group("enemies"):
			if e.has_method("take_damage") and e.global_position.distance_to(p.global_position) < 3.5:
				e.take_damage(dmg)
	boom.call_deferred()

static func _chain(from: Node3D) -> void:
	if not is_instance_valid(from):
		return
	for e in from.get_tree().get_nodes_in_group("enemies"):
		if e != from and e.has_method("take_damage") and e.global_position.distance_to(from.global_position) < 5.0:
			preload("res://scripts/dia_fx.gd").crit(from.get_tree().current_scene, e.global_position + Vector3(0, 0.8, 0))
			_chaining = true
			e.take_damage(2)
			_chaining = false
			return

static func damage(enemy: Node3D, amount: int) -> int:
	var p = Main.player_ref
	if not is_instance_valid(p):
		return amount
	# Estadística de DAÑO: +7% por punto (se aplica aunque no haya perks)
	var stat_dmg := int(Progression.get_data(p.character_id).get("dmg", 0))
	if stat_dmg > 0:
		amount = int(round(float(amount) * (1.0 + 0.07 * float(stat_dmg))))
	if p.perks.is_empty():
		return amount
	var perks: Dictionary = p.perks
	var d: float = enemy.global_position.distance_to(p.global_position)
	if enemy.hp >= enemy.max_hp:
		amount += int(total(perks, "full"))
	if p.current_hp <= 3:
		amount += int(total(perks, "low"))
	if d < 3.5:
		amount += int(total(perks, "near"))
	if p.current_hp >= p.max_hp:
		amount += int(total(perks, "healthy"))
	if p.perk_rage_t > 0.0:
		amount += 1
	amount += int(total(perks, "glass"))
	var combo := int(total(perks, "combo"))
	if combo > 0:
		var hits := int(p.get_meta("combo", 0)) + 1
		p.set_meta("combo", hits % 5)
		if hits >= 5:
			amount += combo
	if randf() < total(perks, "crit"):
		amount += 2
	if randf() < total(perks, "slow"):
		preload("res://scripts/rune_bolt.gd").slow(enemy)
	if not _chaining and randf() < total(perks, "chain"):
		_chain.call_deferred(enemy)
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
	p.perk_speed_t = maxf(p.perk_speed_t, total(p.perks, "kspd"))
	p.perk_rage_t = maxf(p.perk_rage_t, total(p.perks, "frenzy"))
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
