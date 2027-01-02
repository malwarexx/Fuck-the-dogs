extends RefCounted
class_name Progression
# Progreso persistente por personaje: nivel, experiencia y estadísticas elegidas.
# La experiencia se gana con orbes que sueltan los enemigos; cada nivel da 1 punto
# para repartir entre DAÑO / ENERGÍA / RESISTENCIA.

const SAVE_PATH := "user://progreso.cfg"
const STAT_KEYS: Array[String] = ["dmg", "energy", "res"]

static var persist_enabled: bool = true
static var _data: Dictionary = {}
static var _loaded: bool = false

static func _default() -> Dictionary:
	return {"xp": 0, "pending": 0, "dmg": 0, "energy": 0, "res": 0}

static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	_data.clear()
	if not persist_enabled:
		return
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	for cid in cfg.get_sections():
		if not cfg.has_section_key(cid, "dmg"):
			continue
		var d := _default()
		for k in d.keys():
			d[k] = int(cfg.get_value(cid, k, 0))
		_data[str(cid)] = d

# Deja a todas las clases como nuevas (nivel inicial, armas chafas)
static func borrar() -> void:
	_loaded = true
	_data.clear()
	_save()

static func reset_cache() -> void:
	_loaded = false
	_data.clear()

static func get_data(char_id: String) -> Dictionary:
	_ensure_loaded()
	if not _data.has(char_id):
		_data[char_id] = _default()
	return _data[char_id]

static func get_stats(char_id: String) -> Dictionary:
	return get_data(char_id)

static func level_of(char_id: String) -> int:
	# Los puntos ya repartidos y los pendientes cuentan igual: el nivel no baja al elegir.
	var d := get_data(char_id)
	return 1 + int(d["dmg"]) + int(d["energy"]) + int(d["res"]) + int(d["pending"])

# Coste progresivo: crece más rápido que lineal en cada nivel.
static func xp_needed(level: int) -> int:
	return int(round(16.0 * pow(float(maxi(1, level)), 1.35) + 10.0 * float(maxi(0, level - 1))))

# Experiencia según dificultad de la sala, cuartos purgados y élite.
static func exp_for_enemy(base: int, diff: int, cleared: int, elite: bool = false) -> int:
	var mult := 1.0 + 0.25 * float(maxi(0, diff - 1)) + 0.05 * float(maxi(0, cleared))
	if elite:
		mult *= 2.5
	return maxi(1, int(round(float(base) * mult)))

# Devuelve {gained, levels, level, xp, need, pending}. levels > 0 = subió de nivel.
static func add_exp(char_id: String, amount: int) -> Dictionary:
	var d := get_data(char_id)
	var gain: int = maxi(0, amount)
	d["xp"] = int(d["xp"]) + gain
	var levels := 0
	while true:
		var need := xp_needed(level_of(char_id))
		if int(d["xp"]) < need:
			break
		d["xp"] = int(d["xp"]) - need
		d["pending"] = int(d["pending"]) + 1
		levels += 1
	if gain > 0:
		_save()
	var lv := level_of(char_id)
	return {
		"gained": gain,
		"levels": levels,
		"level": lv,
		"xp": int(d["xp"]),
		"need": xp_needed(lv),
		"pending": int(d["pending"]),
	}

static func pending(char_id: String) -> int:
	return int(get_data(char_id)["pending"])

static func choose_stat(char_id: String, kind: String) -> bool:
	if not kind in STAT_KEYS:
		return false
	var d := get_data(char_id)
	if int(d["pending"]) <= 0:
		return false
	d["pending"] = int(d["pending"]) - 1
	d[kind] = int(d[kind]) + 1
	_save()
	return true

static func _save() -> void:
	if not persist_enabled:
		return
	var cfg := ConfigFile.new()
	for cid in _data.keys():
		for k in _data[cid].keys():
			cfg.set_value(cid, k, int(_data[cid][k]))
	cfg.save(SAVE_PATH)
