extends Node3D
# Círculo mágico que sigue al mago. Buffs para los gatos; el hielo frena y daña enemigos.

const Runes = preload("res://scripts/rune_magic.gd")
const Bolt = preload("res://scripts/rune_bolt.gd")

var buffs: Array[String] = []
var owner_cat: Node3D = null
var radius: float = 3.8
var duration: float = 6.0
var _age := 0.0
var _tick := 0.0
var _count := 0
var _shielded: Array = []
var _disc: MeshInstance3D

static var _textures: Dictionary = {}

# Dibuja el círculo una sola vez por combinación y lo guarda
static func _texture(ids: Array) -> ImageTexture:
	var key := "+".join(ids)
	if not _textures.has(key):
		var img := Image.create_empty(160, 160, false, Image.FORMAT_RGBA8)
		var first: Color = Runes.INFO[ids[0]]["color"]
		var last: Color = Runes.INFO[ids[-1]]["color"]
		for y in 160:
			for x in 160:
				var d := Vector2(x - 79.5, y - 79.5).length()
				if d > 79.0: continue
				var c := first if x < 80 else last
				var a := 0.95 if (d > 74.0 or absf(d - 62.0) < 1.6) else 0.10 + 0.12 * d / 79.0
				img.set_pixel(x, y, Color(c, a))
		for i in 6:   # runas alrededor
			var id: String = ids[i % ids.size()]
			var at := Vector2(80, 80) + Vector2.from_angle(i * TAU / 6.0) * 45.0 - Vector2(11, 11)
			var pts := Runes.shape(id)
			for j in range(1, pts.size()):
				for k in 24:
					var p := at + pts[j - 1].lerp(pts[j], k / 23.0) * 22.0
					img.fill_rect(Rect2i(Vector2i(p), Vector2i(2, 2)), Color(Runes.INFO[id]["color"], 1.0))
		_textures[key] = ImageTexture.create_from_image(img)
	return _textures[key]

func _ready() -> void:
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE * radius * 2.0
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _texture(buffs)
	_disc = MeshInstance3D.new()
	_disc.mesh = quad
	_disc.material_override = m
	_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_disc)

func _process(delta: float) -> void:
	_age += delta
	if _age >= duration or not is_instance_valid(owner_cat):
		queue_free()
		return
	global_position = Vector3(owner_cat.global_position.x, 0.06, owner_cat.global_position.z)
	_disc.rotation.y += delta * 0.9
	var grow := minf(1.0, _age * 5.0) * clampf((duration - _age) * 3.0, 0.0, 1.0)
	_disc.scale = Vector3.ONE * maxf(0.01, grow * (1.0 + sin(_age * 5.0) * 0.025))
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.5
	_count += 1
	# chispas que suben desde el borde
	var id: String = buffs[_count % buffs.size()]
	var a := randf() * TAU
	Bolt.burst(get_parent(), global_position + Vector3(cos(a), 0, sin(a)) * radius * 0.8 + Vector3(0, 0.3, 0), Runes.INFO[id]["color"], 3, 0.6)
	for cat in get_tree().get_nodes_in_group("player"):
		if not cat.has_method("mage_buff") or Vector2(cat.global_position.x - global_position.x, cat.global_position.z - global_position.z).length() > radius:
			continue
		if "heal" in buffs and _count % 5 == 0:   # 1 de vida cada 2.5 s
			cat.mage_buff("heal")
		if "shield" in buffs and not cat in _shielded:
			_shielded.append(cat)
			cat.mage_buff("shield")
		if "force" in buffs:
			cat.mage_buff("force")
	if "force" in buffs:
		# Tormenta Felina: cae un rayo dorado sobre hasta 2 enemigos cercanos y los empuja
		var zapped := 0
		for e in get_tree().get_nodes_in_group("enemies"):
			if zapped >= 2:
				break
			if not is_instance_valid(e) or not e.has_method("take_damage"):
				continue
			if ("is_dead" in e and e.is_dead) or ("is_dying" in e and e.is_dying):
				continue
			var d_vec: Vector3 = e.global_position - global_position
			d_vec.y = 0.0
			if d_vec.length() <= radius + 1.8:
				zapped += 1
				e.take_damage(2)
				if d_vec.length_squared() > 0.01:
					var push: Vector3 = d_vec.normalized() * 6.5
					if e.has_method("apply_knockback"):
						e.apply_knockback(push)
					elif "velocity" in e:
						e.velocity += push
				Bolt.burst(get_parent(), e.global_position + Vector3(0, 1.0, 0), Runes.INFO["force"]["color"], 7, 1.1)
				SoundManager.play_hit()
	if "ice" in buffs:
		for e in get_tree().get_nodes_in_group("enemies"):
			if Vector2(e.global_position.x - global_position.x, e.global_position.z - global_position.z).length() <= radius:
				Bolt.slow(e)
				if _count % 2 == 0:
					e.take_damage(1)
