extends Node
# R guarda o saca el arma. Cada gatito tiene su propia animación; se aparece sin arma.
var player: Node3D = null
var fuera := false    # ¿la quiere afuera?
var t := 0.0          # 0 guardada, 1 en la mano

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
	var ver := t > 0.01
	var falta := 1.0 - t
	var rebote := t + sin(t * PI) * 0.25   # se pasa un poco y vuelve
	# nivel 1: arma chiquita y chafa; tamaño completo al nivel 8
	rebote *= clampf(0.62 + 0.055 * float(player.class_level() - 1), 0.62, 1.0)
	match player.character_id:
		"cat":   # la guitarra sale de la espalda dando una vuelta
			player.weapon_pivot.visible = ver
			var rig: Dictionary = player._weapon_rig
			if rig.has("root") and is_instance_valid(rig["root"]):
				var w: Node3D = rig["root"]
				w.position = Vector3(0.38, 0.0, 0.0).lerp(Vector3(0.0, 0.35, -0.35), falta)
				w.rotation.z = falta * TAU
				w.scale = Vector3.ONE * maxf(0.01, rebote)
		"negro":   # las garras salen de golpe
			for c in player.visuals.find_children("Claws*", "MeshInstance3D", true, false):
				c.visible = ver
				c.scale = Vector3(1.0, maxf(0.01, rebote + sin(t * PI) * 0.6), 1.0)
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
				r.scale = Vector3(maxf(0.01, t), maxf(0.01, rebote), maxf(0.01, t))
				k._body.position.y = -falta * 1.6
				if t < 1.0:
					k._body.rotation.y = falta * TAU
