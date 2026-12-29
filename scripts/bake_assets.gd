@tool
extends EditorScript
# ==============================================================================
# BAKE DE ASSETS — correr UNA VEZ desde Godot: Archivo → Ejecutar
# Guarda todas las texturas procedurales y mallas en disco.
# Después de correrlo, el juego cargará desde disco en vez de regenerar.
# ==============================================================================

func _run() -> void:
	print("=== BAKE ASSETS INICIADO ===")
	_bake_textures()
	_bake_meshes()
	print("=== BAKE COMPLETADO ===")

func _bake_textures() -> void:
	var tex_ids = [
		"cobble", "dead_grass", "stone_wall", "limbo_marble", "mandala",
		"shadow_blob", "bark", "wood_sign", "fur_cat", "fur_golden",
		"fur_dalmatian", "fur_calico", "fur_boxer", "fur_husky",
		"scarf_cloth", "boss_armor", "boss_wing", "rust_iron", "ps2_vignette"
	]
	var saved = 0
	for id in tex_ids:
		var path = "res://assets/baked/textures/%s.png" % id
		if ResourceLoader.exists(path):
			print("  SKIP tex: %s (ya existe)" % id)
			continue
		var tex = PS2Materials.get_texture(id)
		if tex == null:
			print("  WARN: no se pudo generar %s" % id)
			continue
		# Guardar la imagen como PNG
		var img = tex.get_image()
		var err = img.save_png(ProjectSettings.globalize_path(path))
		if err == OK:
			print("  OK tex: %s" % id)
			saved += 1
		else:
			print("  ERR tex: %s (error %d)" % [id, err])
	print("Texturas guardadas: %d" % saved)

func _bake_meshes() -> void:
	# Forzar generación de todos los caches de mallas
	PS2Materials.get_texture("fur_cat")  # asegurar que las texturas estén listas
	
	var saved = 0
	
	# --- Dog body meshes (la geometría más cara de regenerar) ---
	for skin_id in ["dog_golden", "dog_dalmatian", "dog_boxer", "dog_husky"]:
		var path = "res://assets/baked/meshes/dog_body_%s.res" % skin_id
		if ResourceLoader.exists(path):
			print("  SKIP mesh: dog_body_%s" % skin_id)
			continue
		# Triggear la generación del cache
		var rig = MeshFactory3D.build_dog_rig(skin_id)
		# El body cache ya está en _dog_body_cache[skin_id]
		if MeshFactory3D._dog_body_cache.has(skin_id):
			var mesh = MeshFactory3D._dog_body_cache[skin_id]
			var err = ResourceSaver.save(mesh, path)
			if err == OK:
				print("  OK mesh: dog_body_%s" % skin_id)
				saved += 1
			else:
				print("  ERR mesh: dog_body_%s" % skin_id)
		# Liberar el rig temporal
		if rig.has("root") and is_instance_valid(rig["root"]):
			rig["root"].queue_free()
	
	# --- Snout mesh por skin ---
	for skin_id in ["dog_golden", "dog_dalmatian", "dog_boxer", "dog_husky"]:
		var snout_path = "res://assets/baked/meshes/dog_snout_%s.res" % skin_id
		if not ResourceLoader.exists(snout_path) and MeshFactory3D._dog_snout_cache.has(skin_id):
			var err = ResourceSaver.save(MeshFactory3D._dog_snout_cache[skin_id], snout_path)
			if err == OK:
				print("  OK mesh: dog_snout_%s" % skin_id)
				saved += 1
	
	# --- Eye mesh ---
	var eye_path = "res://assets/baked/meshes/dog_eye.res"
	if not ResourceLoader.exists(eye_path) and MeshFactory3D._dog_eye_cache.has("default"):
		var err = ResourceSaver.save(MeshFactory3D._dog_eye_cache["default"], eye_path)
		if err == OK:
			print("  OK mesh: dog_eye")
			saved += 1
	
	# --- Weapon rigs: guardar cada ArrayMesh de las partes ---
	for wid in ["guitar", "crossbow", "staff", "bell_shotgun"]:
		var wpath = "res://assets/baked/meshes/weapon_%s.res" % wid
		if ResourceLoader.exists(wpath):
			print("  SKIP mesh: weapon_%s" % wid)
			continue
		var wrig = MeshFactory3D.build_weapon_rig(wid)
		# Serializar el nodo completo como PackedScene
		var scene = PackedScene.new()
		var pack_err = scene.pack(wrig["root"])
		if pack_err == OK:
			var err = ResourceSaver.save(scene, wpath.replace(".res", ".tscn"))
			if err == OK:
				print("  OK weapon scene: %s" % wid)
				saved += 1
		if wrig.has("root") and is_instance_valid(wrig["root"]):
			wrig["root"].queue_free()
	
	# --- Cat/Pelu/Negro rigs: guardar cada ArrayMesh individual ---
	for char_id in ["cat", "pelu", "negro", "diamond"]:
		# Forzar generación del cache de assets
		var _a = MeshFactory3D._get_cat_assets(char_id) if char_id != "negro" else MeshFactory3D._get_negro_assets()
		var assets = MeshFactory3D._cat_assets_cache.get(char_id, {})
		for mesh_key in assets:
			var val = assets[mesh_key]
			if not (val is ArrayMesh):
				continue
			var mpath = "res://assets/baked/meshes/char_%s_%s.res" % [char_id, mesh_key]
			if ResourceLoader.exists(mpath):
				continue
			var err = ResourceSaver.save(val, mpath)
			if err == OK:
				print("  OK char mesh: %s/%s" % [char_id, mesh_key])
				saved += 1
	
	# --- Mage hat, charger armor, bomber sack ---
	var extras = {
		"mage_hat": MeshFactory3D.build_mage_hat_mesh(),
		"charger_armor": MeshFactory3D.build_charger_armor_mesh(),
		"bomber_sack": MeshFactory3D.build_bomber_sack_mesh(),
		"mage_staff": MeshFactory3D.build_mage_staff_mesh(),
	}
	for key in extras:
		var epath = "res://assets/baked/meshes/extra_%s.tscn" % key
		if ResourceLoader.exists(epath):
			print("  SKIP extra: %s" % key)
			extras[key].queue_free()
			continue
		var scene = PackedScene.new()
		var pack_err = scene.pack(extras[key])
		if pack_err == OK:
			var err = ResourceSaver.save(scene, epath)
			if err == OK:
				print("  OK extra: %s" % key)
				saved += 1
		extras[key].queue_free()
	
	print("Mallas/escenas guardadas: %d" % saved)
