extends Node2D

var body_sprite: Sprite2D = null
var tail_sprite: Sprite2D = null

var walk_time: float = 0.0
var idle_time: float = 0.0
var is_moving: bool = false

func _ready() -> void:
	tail_sprite = Sprite2D.new()
	tail_sprite.name = "Tail"
	tail_sprite.texture = SpriteFactory.get_tex("cat_tail")
	tail_sprite.position = Vector2(-8, 4)
	tail_sprite.offset = Vector2(-4, -4)
	add_child(tail_sprite)
	
	body_sprite = Sprite2D.new()
	body_sprite.name = "Body"
	body_sprite.texture = SpriteFactory.get_tex("cat_body")
	add_child(body_sprite)

func update_animation(delta: float, moving: bool) -> void:
	if not body_sprite or not tail_sprite:
		return
		
	is_moving = moving
	if is_moving:
		walk_time += delta * 14.0
		body_sprite.position.y = -abs(sin(walk_time)) * 2.5
		body_sprite.rotation = sin(walk_time) * 0.07
		tail_sprite.rotation = sin(walk_time * 0.8) * 0.35
		body_sprite.scale = Vector2(1.0 + cos(walk_time) * 0.04, 1.0 - cos(walk_time) * 0.04)
	else:
		idle_time += delta * 3.0
		body_sprite.position.y = lerp(body_sprite.position.y, 0.0, delta * 8.0)
		body_sprite.rotation = lerp(body_sprite.rotation, 0.0, delta * 8.0)
		body_sprite.scale.y = 1.0 + sin(idle_time) * 0.03
		body_sprite.scale.x = 1.0 - sin(idle_time) * 0.02
		tail_sprite.rotation = sin(idle_time * 0.6) * 0.2
