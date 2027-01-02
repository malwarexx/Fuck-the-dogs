extends Node
const Tier = preload("res://scripts/armas_tier.gd")
# R guarda o saca el arma. Cada gatito tiene su propia animación; se aparece sin arma.
var player: Node3D = null
var fuera := false    # ¿la quiere afuera?
var t := 0.0          # 0 guardada, 1 en la mano
var _fx := 0.0
var exhibir := false   # durante la animación de subida se muestra sola

# Tira el modelo del nivel anterior; _process arma el nuevo y sale otra vez
func rehacer() -> void:
	for raiz in [player.weapon_pivot, player.visuals, player._knight]:
		if raiz != null and is_instance_valid(raiz):
			Tier.quitar(raiz)
	for c in player.visuals.find_children("Claws*", "MeshInstance3D", true, false):
		if c.has_meta("tier"):
			c.material_override = c.get_meta("original")
			c.remove_meta("tier")
	t = 0.0

func lista() -> bool:
	return t >= 0.7 or player.character_id == "pelu"   # Pelu muerde: no saca nada

func sacar() -> void:
	if not fuera:
		fuera = true
		SoundManager.play_laser()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R \
			and not player.is_cinematic_frozen and player.current_hp > 0 and player.character_id != "pelu":
		if fuera:
			fuera = false
		else:
			sacar()

func _process(delta: float) -> void:
	# el arma se queda como la dejaste, también al cambiar de cuarto
	if not player.is_cinematic_frozen:
		if Controls.is_shoot():   # atacar la saca sola
			sacar()
		t = move_toward(t, 1.0 if fuera else 0.0, delta * 2.8)
	elif exhibir:
		t = move_toward(t, 1.0, delta * 2.8)
	# destello del arma al atacar
	_fx -= delta
	if _fx <= 0.0 and t >= 0.7 and not player.is_cinematic_frozen and Controls.is_shoot():
		_fx = 0.25
		var frente: Vector3 = player.visuals.global_basis.z.normalized()
		preload("res://scripts/efectos_tier.gd").lanzar(get_tree().current_scene,
			player.global_position + frente * 0.9 + Vector3(0, 0.8, 0), player.character_id, player.weapon_level(), 0.5)
	var ver := t > 0.01
	var falta := 1.0 - t
	var rebote := t + sin(t * PI) * 0.25   # se pasa un poco y vuelve
	var nv := Tier.tier(player.weapon_level())
	var aura: Node = player._cat_rig["body"].get_node_or_null("Poder")
	if aura != null:
		aura.rotation.y += delta * 2.5
	elif ver:
		Tier.poder(player._cat_rig["body"], nv)
	match player.character_id:
		"cat":   # la guitarra sale de la espalda dando una vuelta
			player.weapon_pivot.visible = ver
			var rig: Dictionary = player._weapon_rig
			if rig.has("root") and is_instance_valid(rig["root"]):
				var w: Node3D = rig["root"]
				w.position = Vector3(0.38, 0.0, 0.0).lerp(Vector3(0.0, 0.35, -0.35), falta)
				w.rotation.z = falta * TAU
				w.scale = Vector3.ONE * maxf(0.01, rebote)
				Tier.guitarra(w, nv)
		"negro":   # las garras salen de golpe
			for c in player.visuals.find_children("Claws*", "MeshInstance3D", true, false):
				# chafa: un clavo oxidado; imponente: cuchillas largas de luz
				c.visible = ver and (nv > 0 or str(c.name).begins_with("Claws1"))
				c.scale = Vector3(1.0, maxf(0.01, rebote + sin(t * PI) * 0.6) * [0.5, 1.0, 2.6][nv], 1.0)
				c.position.y = -0.41 - 0.065 * c.scale.y   # siempre pegadas a la pata
				if nv != 1 and not c.has_meta("tier"):
					c.set_meta("tier", true)
					c.set_meta("original", c.material_override)
					var m := StandardMaterial3D.new()
					m.albedo_color = Color(0.45, 0.28, 0.16) if nv == 0 else Color(0.5, 1.0, 1.0)
					if nv == 2:
						m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					c.material_override = m
		"diamond":   # la espada se forja de abajo hacia arriba, girando
			var s: Node3D = player._dia_sword_node
			if is_instance_valid(s):
				s.visible = s.visible and ver if t >= 1.0 else ver
				s.scale = Vector3(minf(1.0, t * 3.0), maxf(0.01, rebote), minf(1.0, t * 3.0))
				if t < 1.0:
					s.rotate_object_local(Vector3.UP, falta * 0.6)
		"mago":   # el libro aparece cerrado en su lado y se abre
			var rig_m: Dictionary = player._cat_rig
			if rig_m.has("book"):
				var b: Node3D = rig_m["book"]
				b.visible = ver
				Tier.libro(rig_m, nv)
				b.scale = Vector3.ONE * maxf(0.01, minf(1.0, t * 2.0))
				if t < 1.0:
					var cierre := clampf(2.0 - t * 2.0, 0.0, 1.0) * 1.4
					rig_m["book_l"].rotation.z = -cierre
					rig_m["book_r"].rotation.z = cierre
		"catknight":   # el caballero sube desde el suelo girando
			var k = player._knight
			if k != null and is_instance_valid(k._root_node):
				var r: Node3D = k._root_node
				r.visible = ver
				r.scale = Vector3(maxf(0.01, t), maxf(0.01, rebote), maxf(0.01, t)) * [0.8, 1.0, 1.22][nv]
				Tier.caballero(k, nv)
				k._body.position.y = -falta * 1.6
				if t < 1.0:
					k._body.rotation.y = falta * TAU
