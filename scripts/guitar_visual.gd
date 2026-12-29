extends Node2D

var sprite: Sprite2D = null
var kick: float = 0.0

func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = SpriteFactory.get_tex("guitar")
	sprite.position = Vector2(12, 1)
	add_child(sprite)

func trigger_recoil() -> void:
	kick = 1.0

func _process(delta: float) -> void:
	if kick > 0.0:
		kick = max(0.0, kick - delta * 9.0)
		if sprite:
			sprite.position.x = 12.0 - kick * 5.0
			sprite.rotation = -kick * 0.15
	else:
		if sprite:
			sprite.position.x = 12.0
			sprite.rotation = 0.0
