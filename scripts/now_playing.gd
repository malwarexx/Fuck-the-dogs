extends SubViewportContainer
# Cartel "DUNGEONS by TeoDev": mismo modelo animado del menú con otra textura.

const MODEL := "res://assets/animated cartels/Cartel-Catrock-animated.gltf"
const TEXTURE := "res://assets/animated cartels/cartel_dungeons.png"

func _ready() -> void:
	size = Vector2(380, 190)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate.a = 0.0
	var vp := SubViewport.new()
	vp.size = Vector2i(380, 190)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 1.2
	vp.add_child(env)
	var cam := Camera3D.new()
	cam.look_at_from_position(Vector3(0, 0.4, 2.5), Vector3(0, 0.4, 0), Vector3.UP)
	cam.fov = 40.0
	vp.add_child(cam)
	var cartel := (load(MODEL) as PackedScene).instantiate() as Node3D
	cartel.rotation_degrees.y = 180.0
	vp.add_child(cartel)
	_swap_texture(cartel)
	var anim := cartel.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim and anim.get_animation_list().size() > 0:
		anim.play(anim.get_animation_list()[0])

	# mismas condiciones que en el menú: espera, entra deslizando, 6 s y se va
	position = Vector2((get_viewport_rect().size.x - size.x) * 0.5 + 40.0, 8)
	var tw := create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(self, "modulate:a", 1.0, 0.4)
	tw.parallel().tween_property(self, "position:x", position.x - 40.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_interval(6.0)
	tw.tween_property(self, "modulate:a", 0.0, 0.6)
	tw.tween_callback(queue_free)

func _swap_texture(cartel: Node3D) -> void:
	var texture := load(TEXTURE) as Texture2D
	if texture == null:
		return
	for mi in cartel.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var mat = mi.get_active_material(i)
			if mat is BaseMaterial3D and mat.albedo_texture and mat.albedo_texture.get_width() == 512:
				var copy = mat.duplicate()
				copy.albedo_texture = texture
				if copy.emission_enabled and copy.emission_texture:
					copy.emission_texture = texture
				mi.set_surface_override_material(i, copy)
