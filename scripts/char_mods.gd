extends RefCounted
# Modificadores propios de cada gato (cartas nuevas) y sus efectos de partículas.

const FX = preload("res://scripts/fx_particles.gd")

const CARDS := [
	{"id": "cat_encore", "who": "cat", "title": "¡Otra, otra!", "desc": "Cada 4º ataque suelta un acorde que daña alrededor.", "tex_id": "icon_multishot"},
	{"id": "cat_amp", "who": "cat", "title": "Amplificador", "desc": "Cada golpe carga el láser el doble.", "tex_id": "icon_faster_attack"},
	{"id": "pelu_static", "who": "pelu", "title": "Pelo Estático", "desc": "20% de que salte una chispa a otro enemigo.", "tex_id": "icon_multishot"},
	{"id": "pelu_dream", "who": "pelu", "title": "Sueño Pesado", "desc": "Cada baja carga 4 de Siesta.", "tex_id": "icon_heal_and_hp"},
	{"id": "negro_blackflash", "who": "negro", "title": "Destello Negro", "desc": "15% de golpe crítico con +4 de daño.", "tex_id": "icon_more_damage"},
	{"id": "negro_hunger", "who": "negro", "title": "Hambre Maldita", "desc": "Cada baja carga 6 de HAKAI.", "tex_id": "icon_faster_attack"},
	{"id": "diamond_emerald", "who": "diamond", "title": "Botín de Aldeano", "desc": "20% de curar 1 de vida al matar.", "tex_id": "icon_heal_and_hp"},
	{"id": "diamond_quake", "who": "diamond", "title": "Golpe de Mazo", "desc": "Cada 5º ataque sacude el piso.", "tex_id": "icon_more_damage"},
	{"id": "mago_ink", "who": "mago", "title": "Tinta Viva", "desc": "Cada baja recorta 2 s la recarga de zona.", "tex_id": "icon_faster_attack"},
	{"id": "mago_familiar", "who": "mago", "title": "Familiar Arcano", "desc": "Un espíritu muerde al enemigo cercano.", "tex_id": "icon_multishot"},
	{"id": "knight_counter", "who": "catknight", "title": "Contraataque", "desc": "Al recibir daño, el stand barre alrededor.", "tex_id": "icon_pogo_shield"},
	{"id": "knight_oath", "who": "catknight", "title": "Juramento", "desc": "Cada baja recorta 1.5 s la Ráfaga.", "tex_id": "icon_faster_attack"},
]

static var _inside: bool = false   # evita que un efecto se dispare a sí mismo

static func cards_for(player: Node) -> Array:
	var out: Array = []
	for c in CARDS:
		if c["who"] == player.character_id and not player.mods.has(c["id"]):
			var item: Dictionary = c.duplicate()
			item["category"] = "MODIFICADOR"
			item["color"] = FX.THEMES[c["who"]]["a"]
			out.append(item)
	return out

static func _area(player: Node, center: Vector3, radius: float, damage: int) -> void:
	_inside = true
	for e in player.get_tree().get_nodes_in_group("enemies"):
		if e.global_position.distance_to(center) <= radius and e.has_method("take_damage"):
			e.take_damage(damage)
	_inside = false
	for i in 8:
		var a := i * TAU / 8.0
		FX.burst(player.get_tree(), player.character_id, center + Vector3(cos(a) * radius * 0.7, 0.4, sin(a) * radius * 0.7), 1.2)

static func _nearest(player: Node, from: Vector3, reach: float, skip: Node) -> Node3D:
	var best: Node3D = null
	for e in player.get_tree().get_nodes_in_group("enemies"):
		var d: float = e.global_position.distance_to(from)
		if e != skip and d < reach and e.has_method("take_damage"):
			reach = d
			best = e
	return best

static func on_hit(enemy: Node3D, amount_left: int) -> void:
	var tree := enemy.get_tree()
	var player = tree.get_first_node_in_group("player")
	if player == null:
		return
	var dead := amount_left <= 0
	FX.burst(tree, player.character_id, enemy.global_position + Vector3(0, 0.9, 0), 1.8 if dead else 1.0)
	if _inside:
		return
	var mods: Dictionary = player.mods
	if mods.has("cat_amp"):
		player.cat_laser_charge = mini(player.CAT_LASER_CHARGE_MAX, player.cat_laser_charge + player.energy_charge_gain(1))
	if not dead and mods.has("negro_blackflash") and randf() < 0.15:
		FX.burst(tree, "negro", enemy.global_position + Vector3(0, 1.2, 0), 2.2)
		_inside = true
		enemy.take_damage.call_deferred(4)
		_inside = false
	if mods.has("pelu_static") and randf() < 0.20:
		var other := _nearest(player, enemy.global_position, 5.0, enemy)
		if other != null:
			FX.burst(tree, "pelu", other.global_position + Vector3(0, 0.9, 0), 1.6)
			_inside = true
			other.take_damage(2)
			_inside = false
	if not dead:
		return
	if mods.has("pelu_dream"):
		player.pelu_charge = mini(player.PELU_CHARGE_MAX, player.pelu_charge + player.energy_charge_gain(4))
	if mods.has("negro_hunger"):
		player.negro_hakai_charge = mini(player.NEGRO_HAKAI_CHARGE_MAX, player.negro_hakai_charge + player.energy_charge_gain(6))
	if mods.has("diamond_emerald") and randf() < 0.20:
		player.mage_buff("heal")
	if mods.has("mago_ink") and player._mage_book != null:
		player._mage_book.zone_cooldown = maxf(0.0, player._mage_book.zone_cooldown - 2.0)
	if mods.has("knight_oath") and player._knight != null:
		player._knight.cooldown = maxf(0.0, player._knight.cooldown - 1.5)

# Se llama después de cada ataque básico
static func on_attack(player: Node) -> void:
	player.attack_count += 1
	if player.mods.has("cat_encore") and player.attack_count % 4 == 0:
		_area(player, player.global_position, 3.5, 2)
	if player.mods.has("diamond_quake") and player.attack_count % 5 == 0:
		_area(player, player.global_position, 3.5, 3)

static func on_hurt(player: Node) -> void:
	if player.mods.has("knight_counter"):
		_area(player, player.global_position, 4.0, 4)

static func on_tick(player: Node, delta: float) -> void:
	if not player.mods.has("mago_familiar"):
		return
	player.familiar_timer -= delta
	if player.familiar_timer <= 0.0:
		player.familiar_timer = 2.0
		var e := _nearest(player, player.global_position, 7.0, null)
		if e != null:
			FX.burst(player.get_tree(), "mago", e.global_position + Vector3(0, 1.0, 0), 1.3)
			e.take_damage(1)
