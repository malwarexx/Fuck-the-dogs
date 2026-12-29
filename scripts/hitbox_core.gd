extends Node2D

func _draw() -> void:
	draw_circle(Vector2.ZERO, 6.0, Color(0.1, 0.85, 1.0, 0.45))
	draw_circle(Vector2.ZERO, 3.5, Color(0.2, 0.95, 1.0, 1.0))
	draw_circle(Vector2.ZERO, 1.5, Color.WHITE)
