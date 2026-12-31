extends Node
# Aplica la tipografía "Cripta PS2" a todo el juego (menús, HUD y textos dibujados)

func _enter_tree() -> void:
	# la interpolación física solo la activa el jugador (ver player.gd)
	get_tree().root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var font := load("res://assets/fonts/cripta_ps2.ttf") as FontFile
	if font == null:
		return
	font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	font.hinting = TextServer.HINTING_NONE
	font.fallbacks = [ThemeDB.fallback_font]   # símbolos que la fuente no tenga
	ThemeDB.fallback_font = font
