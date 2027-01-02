extends Node
class_name Controls

# ==============================================================================
# SINGLETON DE CONTROLES
# ACTION_DEFS es una función (no const) porque KEY_W etc. son enums en GDScript 4
# y no se pueden usar en const arrays estáticos.
# ==============================================================================

const SAVE_PATH = "user://controls.cfg"

static func get_action_defs() -> Array:
	return [
		{"id": "move_up",     "label": "Mover Arriba",           "default_type": "key",          "default_value": KEY_W},
		{"id": "move_down",   "label": "Mover Abajo",            "default_type": "key",          "default_value": KEY_S},
		{"id": "move_left",   "label": "Mover Izquierda",        "default_type": "key",          "default_value": KEY_A},
		{"id": "move_right",  "label": "Mover Derecha",          "default_type": "key",          "default_value": KEY_D},
		{"id": "shoot",       "label": "Disparar / Zarpazo",     "default_type": "mouse_button", "default_value": MOUSE_BUTTON_LEFT},
		{"id": "dash",        "label": "Especial",              "default_type": "mouse_button", "default_value": MOUSE_BUTTON_RIGHT},
		{"id": "dash_key",    "label": "Dash / Salto",           "default_type": "key",          "default_value": KEY_SPACE},
		{"id": "focus_block", "label": "Foco / Bloquear",        "default_type": "key",          "default_value": KEY_SHIFT},
		{"id": "special",     "label": "Especial (alternativo)", "default_type": "key",          "default_value": KEY_F},
		{"id": "cam_lock",    "label": "Bloquear cursor / Girar cámara", "default_type": "key",    "default_value": KEY_C},
		{"id": "weapon_next", "label": "Cambiar Arma",           "default_type": "key",          "default_value": KEY_Q},
		{"id": "weapon_1",    "label": "Arma 1",                 "default_type": "key",          "default_value": KEY_1},
		{"id": "weapon_2",    "label": "Arma 2",                 "default_type": "key",          "default_value": KEY_2},
		{"id": "weapon_3",    "label": "Arma 3",                 "default_type": "key",          "default_value": KEY_3},
		{"id": "weapon_4",    "label": "Arma 4",                 "default_type": "key",          "default_value": KEY_4},
		{"id": "stats",       "label": "Menú de estadísticas",   "default_type": "key",          "default_value": KEY_T},
		{"id": "interact",    "label": "Interactuar",            "default_type": "key",          "default_value": KEY_E},
	]

# Bindings actuales: action_id -> { "type": "key"|"mouse_button", "value": int }
static var bindings: Dictionary = {}
static var _instance: Controls = null

func _init() -> void:
	if _instance != null:
		return
	_instance = self
	_load_or_default()

# ── CARGA / GUARDADO ──────────────────────────────────────────────────────────

static func _load_or_default() -> void:
	for def in get_action_defs():
		bindings[def["id"]] = {"type": def["default_type"], "value": def["default_value"]}
	var cfg = ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		for def in get_action_defs():
			var id: String = def["id"]
			if cfg.has_section_key("controls", id + "_type") and cfg.has_section_key("controls", id + "_value"):
				bindings[id] = {
					"type":  cfg.get_value("controls", id + "_type"),
					"value": cfg.get_value("controls", id + "_value"),
				}

static func save() -> void:
	var cfg = ConfigFile.new()
	for id in bindings:
		cfg.set_value("controls", id + "_type",  bindings[id]["type"])
		cfg.set_value("controls", id + "_value", bindings[id]["value"])
	cfg.save(SAVE_PATH)

static func reset_to_defaults() -> void:
	for def in get_action_defs():
		bindings[def["id"]] = {"type": def["default_type"], "value": def["default_value"]}
	save()

# ── HELPERS DE LECTURA ───────────────────────────────────────────────────────

static func is_pressed(action_id: String) -> bool:
	var b = bindings.get(action_id, {})
	var t: String = b.get("type", "key")
	var v: int = b.get("value", 0)
	if t == "mouse_button":
		return Input.is_mouse_button_pressed(v)
	else:
		return Input.is_key_pressed(v)

static func matches_event(action_id: String, event: InputEvent) -> bool:
	var b = bindings.get(action_id, {})
	var t: String = b.get("type", "key")
	var v: int = b.get("value", 0)
	if t == "mouse_button" and event is InputEventMouseButton:
		return (event as InputEventMouseButton).button_index == v
	elif t == "key" and event is InputEventKey:
		return (event as InputEventKey).keycode == v
	return false

static func is_move_up()    -> bool: return is_pressed("move_up")    or Input.is_key_pressed(KEY_UP)
static func is_move_down()  -> bool: return is_pressed("move_down")  or Input.is_key_pressed(KEY_DOWN)
static func is_move_left()  -> bool: return is_pressed("move_left")  or Input.is_key_pressed(KEY_LEFT)
static func is_move_right() -> bool: return is_pressed("move_right") or Input.is_key_pressed(KEY_RIGHT)
static func is_shoot()      -> bool: return is_pressed("shoot")
static func is_focus()      -> bool: return is_pressed("focus_block")

static func binding_name(action_id: String) -> String:
	var b = bindings.get(action_id, {})
	var t: String = b.get("type", "key")
	var v: int = b.get("value", 0)
	if t == "mouse_button":
		match v:
			MOUSE_BUTTON_LEFT:   return "CLICK IZQ"
			MOUSE_BUTTON_RIGHT:  return "CLICK DER"
			MOUSE_BUTTON_MIDDLE: return "CLICK MED"
			_: return "MOUSE %d" % v
	else:
		return OS.get_keycode_string(v)
