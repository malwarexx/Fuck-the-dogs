extends RefCounted
# Reconoce runas de un solo trazo. No importa por dónde empieces, el sentido ni si la dibujas estirada.

const ORDER: Array[String] = ["damage", "heal", "shield", "force", "power", "ice"]
const INFO := {
	"damage": {"name": "Colmillo", "hint": "rayo / Z", "color": Color(1.0, 0.30, 0.25)},
	"heal": {"name": "Luna", "hint": "arco C", "color": Color(0.35, 1.0, 0.45)},
	"shield": {"name": "Égida", "hint": "cuadrado", "color": Color(0.35, 0.65, 1.0)},
	"force": {"name": "Tormenta", "hint": "M / orejas", "color": Color(1.0, 0.72, 0.16)},
	"power": {"name": "Orbe", "hint": "círculo O", "color": Color(0.80, 0.45, 1.0)},
	"ice": {"name": "Cristal", "hint": "triángulo", "color": Color(0.70, 0.97, 1.0)},
}
const SAMPLES := 64

static var _templates: Dictionary = {}

# Formas súper simples de un solo trazo, pensadas para dibujar rápido moviendo la cámara
static func shape(id: String) -> PackedVector2Array:
	var out := PackedVector2Array()
	match id:
		"damage":   # Rayo / Z simple
			out = PackedVector2Array([
				Vector2(0.72, 0.08), Vector2(0.24, 0.48),
				Vector2(0.76, 0.52), Vector2(0.28, 0.92),
			])
		"heal":   # Luna: simple arco C
			for i in 29:
				var a := lerpf(-PI * 0.58, PI * 0.58, i / 28.0)
				out.append(Vector2(0.68 - cos(a) * 0.52, 0.50 + sin(a) * 0.44))
		"shield":   # Égida: simple cuadrado
			out = PackedVector2Array([
				Vector2(0.12, 0.12), Vector2(0.88, 0.12),
				Vector2(0.88, 0.88), Vector2(0.12, 0.88),
				Vector2(0.12, 0.12),
			])
		"force":   # Tormenta: simple M (orejas de michi)
			out = PackedVector2Array([
				Vector2(0.10, 0.86), Vector2(0.18, 0.14),
				Vector2(0.50, 0.54), Vector2(0.82, 0.14),
				Vector2(0.90, 0.86),
			])
		"power":   # Orbe: simple círculo O
			for i in 37:
				var a := i * TAU / 36.0
				out.append(Vector2(0.50 + cos(a) * 0.44, 0.50 + sin(a) * 0.44))
		"ice":   # Cristal: simple triángulo
			out = PackedVector2Array([
				Vector2(0.50, 0.10), Vector2(0.90, 0.88),
				Vector2(0.10, 0.88), Vector2(0.50, 0.10),
			])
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
		"damage":   # Rayo, Z o N
			out.append(PackedVector2Array([Vector2(0.14, 0.16), Vector2(0.86, 0.16), Vector2(0.14, 0.84), Vector2(0.86, 0.84)]))
			out.append(PackedVector2Array([Vector2(0.16, 0.86), Vector2(0.16, 0.14), Vector2(0.84, 0.86), Vector2(0.84, 0.14)]))
			out.append(PackedVector2Array([Vector2(0.32, 0.06), Vector2(0.72, 0.06), Vector2(0.28, 0.48), Vector2(0.74, 0.50), Vector2(0.24, 0.94)]))
		"heal":   # C abierta, C más cerrada o arco U
			for lim in [0.46, 0.72]:
				var arc := PackedVector2Array()
				for i in 25:
					var a := lerpf(-PI * lim, PI * lim, i / 24.0)
					arc.append(Vector2(0.68 - cos(a) * 0.52, 0.50 + sin(a) * 0.44))
				out.append(arc)
			var u_arc := PackedVector2Array()
			for i in 25:
				var a := lerpf(0.0, PI, i / 24.0)
				u_arc.append(Vector2(0.50 + cos(a) * 0.42, 0.18 + sin(a) * 0.68))
			out.append(u_arc)
		"shield":   # Cuadrado o rectángulo (acepta también un poco abierto o esquinas redondeadas)
			out.append(PackedVector2Array([Vector2(0.12, 0.12), Vector2(0.88, 0.12), Vector2(0.88, 0.88), Vector2(0.12, 0.88)]))
			out.append(PackedVector2Array([Vector2(0.50, 0.08), Vector2(0.88, 0.22), Vector2(0.80, 0.72), Vector2(0.50, 0.92), Vector2(0.20, 0.72), Vector2(0.12, 0.22), Vector2(0.50, 0.08)]))
		"force":   # M, W o dos picos
			out.append(PackedVector2Array([Vector2(0.10, 0.14), Vector2(0.22, 0.86), Vector2(0.50, 0.46), Vector2(0.78, 0.86), Vector2(0.90, 0.14)]))
			out.append(PackedVector2Array([Vector2(0.12, 0.84), Vector2(0.20, 0.16), Vector2(0.42, 0.44), Vector2(0.58, 0.44), Vector2(0.80, 0.16), Vector2(0.88, 0.84)]))
		"power":   # Círculo O abierto o elipse
			var c_open := PackedVector2Array()
			for i in 31:
				var a := i * TAU / 36.0
				c_open.append(Vector2(0.50 + cos(a) * 0.44, 0.50 + sin(a) * 0.44))
			out.append(c_open)
		"ice":   # Triángulo invertido o un poco abierto
			out.append(PackedVector2Array([Vector2(0.50, 0.90), Vector2(0.90, 0.12), Vector2(0.10, 0.12), Vector2(0.50, 0.90)]))
			out.append(PackedVector2Array([Vector2(0.50, 0.10), Vector2(0.90, 0.88), Vector2(0.10, 0.88)]))
	return out

static func _build_templates() -> void:
	for id in ORDER:
		var list: Array = []
		for base in _variants(id):
			var mirrored := PackedVector2Array()
			for p in base:
				mirrored.append(Vector2(1.0 - p.x, p.y))
			list.append(_normalize(base, 0.0))
			list.append(_normalize(mirrored, 0.0))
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
	if big < 34.0 or length < big * 1.22:
		return out
	if _templates.is_empty():
		_build_templates()
	var clean := _smooth(_smooth(stroke))
	var drawn: Array = []
	for angle in [0.0, 0.16, -0.16, 0.32, -0.32, 0.48, -0.48]:
		drawn.append(_normalize(clean, angle))
	var scores := {}
	for id in ORDER:
		var best := 9.0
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
	# súper tolerante para dibujar rápido mientras giras la cámara
	if first < 0.135 or (first < 0.165 and scores[ids[1]] > first * 1.12):
		out["id"] = ids[0]
	return out

static func recognize(stroke: PackedVector2Array) -> String:
	return analyze(stroke)["id"]
