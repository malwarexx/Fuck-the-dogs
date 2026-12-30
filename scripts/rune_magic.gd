extends RefCounted
# Reconoce runas dibujadas. No importa por dónde empieces ni el sentido.

const ORDER: Array[String] = ["damage", "heal", "shield", "force", "power"]
const INFO := {
	"damage": {"name": "Daño", "color": Color(1.0, 0.30, 0.25), "pts": [Vector2(0.5, 0), Vector2(1, 0.9), Vector2(0, 0.9), Vector2(0.5, 0)]},
	"heal": {"name": "Curación", "color": Color(0.35, 1.0, 0.45), "pts": []},
	"shield": {"name": "Escudo", "color": Color(0.35, 0.75, 1.0), "pts": [Vector2(0, 0), Vector2(0.5, 1), Vector2(1, 0)]},
	"force": {"name": "Fuerza", "color": Color(1.0, 0.70, 0.15), "pts": [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]},
	"power": {"name": "Poder", "color": Color(0.80, 0.45, 1.0), "pts": [Vector2(0.5, 0), Vector2(0.5, 1)]},
}

# Forma ideal de cada runa (el círculo se calcula)
static func shape(id: String) -> PackedVector2Array:
	var out := PackedVector2Array()
	if id == "heal":
		for i in 33:
			var a = i * TAU / 32.0
			out.append(Vector2(0.5 + cos(a) * 0.5, 0.5 + sin(a) * 0.5))
	else:
		for p in INFO[id]["pts"]:
			out.append(p)
	return out

# 48 puntos repartidos parejo, centrados y a escala 1
static func _normalize(points: PackedVector2Array) -> PackedVector2Array:
	var length := 0.0
	for i in range(1, points.size()):
		length += points[i - 1].distance_to(points[i])
	var out := PackedVector2Array()
	for n in 48:
		var want := length * n / 47.0
		var walked := 0.0
		var p := points[points.size() - 1]
		for i in range(1, points.size()):
			var seg := points[i - 1].distance_to(points[i])
			if walked + seg >= want and seg > 0.0:
				p = points[i - 1].lerp(points[i], (want - walked) / seg)
				break
			walked += seg
		out.append(p)
	var box := Rect2(out[0], Vector2.ZERO)
	for p in out:
		box = box.expand(p)
	var k := maxf(maxf(box.size.x, box.size.y), 0.001)
	for i in out.size():
		out[i] = (out[i] - box.get_center()) / k
	return out

static func _chamfer(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var total := 0.0
	for p in a:
		var best := 9.0
		for q in b:
			best = minf(best, p.distance_to(q))
		total += best
	return total / a.size()

# Devuelve la runa reconocida o "" si no se parece a ninguna
static func recognize(stroke: PackedVector2Array) -> String:
	if stroke.size() < 4:
		return ""
	var box := Rect2(stroke[0], Vector2.ZERO)
	for p in stroke:
		box = box.expand(p)
	if maxf(box.size.x, box.size.y) < 35.0:
		return ""
	var drawn := _normalize(stroke)
	var best_id := ""
	var best := 0.11
	for id in ORDER:
		var ideal := _normalize(shape(id))
		var score := (_chamfer(drawn, ideal) + _chamfer(ideal, drawn)) * 0.5
		if score < best:
			best = score
			best_id = id
	return best_id
