extends Control
# ==============================================================================
# SPLASH SCREEN — Solo logo + "Made with Godot"
# ==============================================================================

const NEXT_SCENE := "res://scenes/start_menu.tscn"
const ICON_PATH  := "res://assets/icons/game_icon.png"

var _t: float = 0.0
var _phase: String = "fade_in"
var _alpha: float = 0.0
var _icon_tex: Texture2D = null

const T_FADE_IN  := 1.0
const T_HOLD     := 2.4
const T_FADE_OUT := 0.8

func _ready() -> void:
	anchor_right  = 1.0
	anchor_bottom = 1.0
	_icon_tex = load(ICON_PATH) as Texture2D
	SoundManager.play_menu_music()

func _process(delta: float) -> void:
	_t += delta
	match _phase:
		"fade_in":
			_alpha = clampf(_t / T_FADE_IN, 0.0, 1.0)
			if _t >= T_FADE_IN:
				_phase = "hold"
				_t = 0.0
		"hold":
			_alpha = 1.0
			if _t >= T_HOLD:
				_phase = "fade_out"
				_t = 0.0
		"fade_out":
			_alpha = clampf(1.0 - _t / T_FADE_OUT, 0.0, 1.0)
			if _t >= T_FADE_OUT and _phase != "done":
				_phase = "done"
				var overlay = ColorRect.new()
				overlay.color = Color(0, 0, 0, 0)
				overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
				overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
				add_child(overlay)
				var tw = create_tween()
				tw.tween_property(overlay, "color:a", 1.0, 0.4).set_trans(Tween.TRANS_QUAD)
				tw.tween_callback(func(): get_tree().change_scene_to_file(NEXT_SCENE))
	queue_redraw()

func _draw() -> void:
	var W := size.x
	var H := size.y
	var a  := _alpha

	# Fondo negro
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 1))

	# Logo centrado
	if _icon_tex != null:
		var icon_size := minf(W, H) * 0.32
		var icon_rect := Rect2(
			W * 0.5 - icon_size * 0.5,
			H * 0.5 - icon_size * 0.5 - 30,
			icon_size, icon_size
		)
		draw_texture_rect(_icon_tex, icon_rect, false, Color(1, 1, 1, a))

	# "Made with Godot"
	var font       := ThemeDB.fallback_font
	var godot_str  := "MADE WITH GODOT"
	var godot_size := 11
	var godot_w    := font.get_string_size(godot_str, HORIZONTAL_ALIGNMENT_LEFT, -1, godot_size).x
	var lx := W * 0.5 - godot_w * 0.5 - 24.0
	draw_line(Vector2(lx - 30, H * 0.88), Vector2(lx, H * 0.88), Color(0.35, 0.35, 0.35, a), 1.0)
	draw_string(font, Vector2(W * 0.5 - godot_w * 0.5, H * 0.88 + 5),
		godot_str, HORIZONTAL_ALIGNMENT_LEFT, -1, godot_size, Color(0.45, 0.45, 0.45, a))
	var rx := W * 0.5 + godot_w * 0.5 + 4.0
	draw_line(Vector2(rx, H * 0.88), Vector2(rx + 30, H * 0.88), Color(0.35, 0.35, 0.35, a), 1.0)
