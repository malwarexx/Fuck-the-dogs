extends RefCounted
# Reconoce runas de un solo trazo. No importa por dónde empieces, el sentido ni si la dibujas estirada.

const ORDER: Array[String] = ["damage", "heal", "shield", "force", "power", "ice"]
const INFO := {
	"damage": {"name": "Daño", "hint": "estrella", "color": Color(1.0, 0.30, 0.25)},
	"heal": {"name": "Curación", "hint": "corazón", "color": Color(0.35, 1.0, 0.45)},
	"shield": {"name": "Escudo", "hint": "reloj de arena", "color": Color(0.35, 0.65, 1.0)},
	"force": {"name": "Fuerza", "hint": "corona W", "color": Color(1.0, 0.70, 0.15)},
	"power": {"name": "Poder", "hint": "espiral", "color": Color(0.80, 0.45, 1.0)},
	"ice": {"name": "Hielo", "hint": "infinito", "color": Color(0.70, 0.97, 1.0)},
}
const SAMPLES := 64

static var _templates: Dictionary = {}

# Forma ideal de cada runa, dentro de un cuadrado de 0 a 1
static func shape(id: String) -> PackedVector2Array:
	var out := PackedVector2Array()
	match id:
		"damage":
			for i in 6:
				var a := -PI * 0.5 + i * TAU * 2.0 / 5.0
				out.append(Vector2(0.5, 0.53) + Vector2(cos(a), sin(a)) * 0.52)
		"heal":
			for i in 49:
				var t := i * TAU / 48.0
				var x := 16.0 * pow(sin(t), 3.0)
				var y := 13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t)
				out.append(Vector2(0.5 + x / 34.0, 0.45 - y / 32.0))
		"shield":
			out = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1), Vector2(0, 0)])
		"force":
			out = PackedVector2Array([Vector2(0, 0), Vector2(0.25, 1), Vector2(0.5, 0.25), Vector2(0.75, 1), Vector2(1, 0)])
		"power":
			for i in 65:
				var k := i / 64.0
				out.append(Vector2(0.5, 0.5) + Vector2.from_angle(k * TAU * 2.25) * (0.05 + 0.47 * k))
		"ice":
			for i in 49:
				var t := i * TAU / 48.0
				out.append(Vector2(0.5 + 0.5 * cos(t), 0.5 + 0.28 * sin(2.0 * t)))
	return out

# Puntos repartidos parejo y llevados a un cuadrado de 1x1
static func _normalize(points: PackedVector2Array, angle: float = 0.0) -> PackedVector2Array:
	var length := 0.0
	for i in range(1, points.size()):
		length += points[i - 1].distance_to(points[i])
	var out := PackedVector2Array()
	var seg := 1
	var walked := 0.0
	for n in SAMPLES:
		var want := length * n / float(SAMPLES - 1)
		while seg < points.size() - 1 and walked + points[seg - 1].distance_to(points[seg]) < want:
			walked += points[seg - 1].distance_to(points[seg])
			seg += 1
		var d := points[seg - 1].distance_to(points[seg])
		out.append(points[seg - 1].lerp(points[seg], clampf((want - walked) / maxf(d, 0.001), 0.0, 1.0)).rotated(angle))
	var box := Rect2(out[0], Vector2.ZERO)
	for p in out:
		box = box.expand(p)
	var size := Vector2(maxf(box.size.x, 0.001), maxf(box.size.y, 0.001))
	# se estira hasta cuadrado, pero sin inflar un trazo que es casi una línea
	var big := maxf(size.x, size.y)
	size = Vector2(maxf(size.x, big * 0.35), maxf(size.y, big * 0.35))
	for i in out.size():
		out[i] = (out[i] - box.get_center()) / size
	return out

static func _chamfer(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var total := 0.0
	for p in a:
		var best := 9.0
		for q in b:
			best = minf(best, p.distance_squared_to(q))
		total += sqrt(best)
	return total / a.size()

static func _variants(id: String) -> Array:
	var out: Array = [shape(id)]
	match id:
		"damage":   # también vale dibujar solo el contorno de la estrella
			var outline := PackedVector2Array()
			for i in 11:
				outline.append(Vector2(0.5, 0.53) + Vector2.from_angle(-PI * 0.5 + i * TAU / 10.0) * (0.52 if i % 2 == 0 else 0.22))
			out.append(outline)
		"shield":   # reloj de arena como dos triángulos
			out.append(PackedVector2Array([Vector2(0.5, 0.5), Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 0.5), Vector2(0, 1), Vector2(1, 1), Vector2(0.5, 0.5)]))
		"force":   # corona con el pico central alto o bajo
			for mid in [0.0, 0.55]:
				out.append(PackedVector2Array([Vector2(0, 0), Vector2(0.25, 1), Vector2(0.5, mid), Vector2(0.75, 1), Vector2(1, 0)]))
		"power":   # espirales de menos o más vueltas
			for turns in [1.8, 2.8]:
				var sp := PackedVector2Array()
				for i in 65:
					sp.append(Vector2(0.5, 0.5) + Vector2.from_angle(i / 64.0 * TAU * turns) * (0.05 + 0.47 * i / 64.0))
				out.append(sp)
	return out

static func _build_templates() -> void:
	for id in ORDER:
		var list: Array = []
		for base in _variants(id):
			var mirrored := PackedVector2Array()
			for p in base:
				mirrored.append(Vector2(1.0 - p.x, p.y))
			for k in (8 if id == "power" else 1):
				list.append(_normalize(base, k * TAU / 8.0))
				list.append(_normalize(mirrored, k * TAU / 8.0))
		_templates[id] = list

# Cuánto gira el trazo en total (con signo, así el temblor se cancela)
static func _turning(p: PackedVector2Array) -> float:
	var total := 0.0
	for i in range(8, SAMPLES, 4):
		total += (p[i - 4] - p[i - 8]).angle_to(p[i] - p[i - 4])
	return total

# Media móvil para quitar el temblor del mouse
static func _smooth(p: PackedVector2Array) -> PackedVector2Array:
	var out := p.duplicate()
	for i in range(1, p.size() - 1):
		out[i] = (p[i - 1] + p[i] + p[i + 1]) / 3.0
	return out

# {"id": runa o "", "near": la más parecida}
static func analyze(stroke: PackedVector2Array) -> Dictionary:
	var out := {"id": "", "near": ""}
	if stroke.size() < 8:
		return out
	var box := Rect2(stroke[0], Vector2.ZERO)
	var length := 0.0
	for i in stroke.size():
		box = box.expand(stroke[i])
		if i > 0:
			length += stroke[i - 1].distance_to(stroke[i])
	var big := maxf(box.size.x, box.size.y)
	if big < 45.0 or length < big * 1.6:
		return out
	if _templates.is_empty():
		_build_templates()
	var clean := _smooth(_smooth(stroke))
	var drawn: Array = []
	for angle in [0.0, 0.17, -0.17, 0.34, -0.34]:
		drawn.append(_normalize(clean, angle))
	var scores := {}
	for id in ORDER:
		var best := 9.0
		if id != "power" or absf(_turning(drawn[0])) > TAU * 1.3:
			for ideal in _templates[id]:
				for d in drawn:
					var there := _chamfer(d, ideal)
					if there * 0.5 >= best:
						continue
					best = minf(best, (there + _chamfer(ideal, d)) * 0.5)
		scores[id] = best
	var ids := ORDER.duplicate()
	ids.sort_custom(func(a, b): return scores[a] < scores[b])
	out["near"] = ids[0]
	var first: float = scores[ids[0]]
	# claramente buena, o aceptable y muy distinta de las demás
	if first < 0.072 or (first < 0.092 and scores[ids[1]] > first * 1.3):
		out["id"] = ids[0]
	return out

static func recognize(stroke: PackedVector2Array) -> String:
	return analyze(stroke)["id"]
