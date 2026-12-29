extends Control

var cat_sprite: Sprite2D = null
var tail_sprite: Sprite2D = null
var guitar_sprite: Sprite2D = null

var time: float = 0.0
var _spawned: bool = false

func _ready() -> void:
	call_deferred("_spawn_sprites")

func _spawn_sprites() -> void:
	if _spawned:
		return
	_spawned = true
	
	var ctrl_size = size if size.length() > 10.0 else Vector2(200, 120)
	var center = ctrl_size / 2.0
	
	tail_sprite = Sprite2D.new()
	tail_sprite.name = "TailSprite"
	tail_sprite.texture = SpriteFactory.get_tex("cat_tail")
	tail_sprite.position = center + Vector2(-16, 12)
	tail_sprite.scale = Vector2(2.8, 2.8)
	add_child(tail_sprite)
	
	cat_sprite = Sprite2D.new()
	cat_sprite.name = "CatSprite"
	cat_sprite.texture = SpriteFactory.get_tex("cat_body")
	cat_sprite.position = center + Vector2(0, 10)
	cat_sprite.scale = Vector2(2.8, 2.8)
	add_child(cat_sprite)
	
	guitar_sprite = Sprite2D.new()
	guitar_sprite.name = "GuitarSprite"
	guitar_sprite.texture = SpriteFactory.get_tex("guitar")
	guitar_sprite.position = center + Vector2(24, 14)
	guitar_sprite.scale = Vector2(2.8, 2.8)
	guitar_sprite.rotation = deg_to_rad(-18)
	add_child(guitar_sprite)
	
	queue_redraw()

func _process(delta: float) -> void:
	time += delta * 4.5
	if cat_sprite:
		# Animación de cabeceo rockero (headbanging rítmico)
		cat_sprite.scale.y = 2.8 + sin(time) * 0.12
		cat_sprite.scale.x = 2.8 - sin(time) * 0.08
		cat_sprite.position.y = (size.y / 2.0 + 10) + abs(sin(time)) * 3.0
	if tail_sprite:
		tail_sprite.rotation = sin(time * 0.7) * 0.35
		tail_sprite.position.y = (size.y / 2.0 + 12) + abs(sin(time)) * 2.5
	if guitar_sprite:
		guitar_sprite.rotation = deg_to_rad(-18) + sin(time * 1.5) * 0.12
		guitar_sprite.position.y = (size.y / 2.0 + 14) + abs(sin(time)) * 3.0

	queue_redraw()

func _draw() -> void:
	var ctrl_size = size if size.length() > 10.0 else Vector2(200, 120)
	var center = ctrl_size / 2.0
	
	# Pedestal de escenario neón elíptico
	var ring_col = Color(0.0, 0.94, 1.0, 0.3 + sin(time * 2.0) * 0.15)
	draw_circle(center + Vector2(0, 44), 36.0, Color(0, 0, 0, 0.55))
	draw_arc(center + Vector2(0, 44), 38.0, 0.0, TAU, 32, ring_col, 2.5)

	# Ondas sónicas expansivas que salen de la guitarra
	var wave_rad = fmod(time * 22.0, 60.0)
	var wave_alpha = clamp(1.0 - (wave_rad / 60.0), 0.0, 1.0) * 0.4
	draw_arc(center + Vector2(24, 14), wave_rad, -PI * 0.6, PI * 0.4, 16, Color(1.0, 0.16, 0.55, wave_alpha), 2.0)

	# Chispas y destellos rítmicos alrededor
	_draw_spark(center + Vector2(65, -30), Color("#00f0ff"), time + 1.0)
	_draw_spark(center + Vector2(-65, -20), Color("#ff007f"), time + 2.5)
	_draw_spark(center + Vector2(75, 20), Color("#ffd166"), time + 4.0)

func _draw_spark(pos: Vector2, col: Color, t: float) -> void:
	var sz = 3.5 + sin(t * 3.0) * 1.5
	var c = Color(col.r, col.g, col.b, 0.7 + sin(t * 3.0) * 0.25)
	draw_line(pos - Vector2(sz, 0), pos + Vector2(sz, 0), c, 1.8)
	draw_line(pos - Vector2(0, sz), pos + Vector2(0, sz), c, 1.8)
	draw_circle(pos, sz * 0.5, Color.WHITE)
