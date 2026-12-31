extends RefCounted
# Mejoras que actúan al golpear o matar enemigos (cada personaje tiene las suyas)

static func _has(perks: Dictionary, list: Array) -> bool:
	return list.any(func(id): return perks.has(id))

static func damage(enemy: Node3D, amount: int) -> int:
	var p = Main.player_ref
	if not is_instance_valid(p) or p.perks.is_empty():
		return amount
	var perks: Dictionary = p.perks
	var d: float = enemy.global_position.distance_to(p.global_position)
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
	if not is_instance_valid(p) or not _has(p.perks, ["pelu_bomb", "mago_burst"]):
		return
	var pos := enemy.global_position
	var tree := enemy.get_tree()
	preload("res://scripts/dia_fx.gd").crit(tree.current_scene, pos + Vector3(0, 0.8, 0))
	var boom := func():
		for e in tree.get_nodes_in_group("enemies"):
			if is_instance_valid(e) and e is DogBase and e.global_position.distance_to(pos) < 2.8:
				e.take_damage(2)
	boom.call_deferred()
