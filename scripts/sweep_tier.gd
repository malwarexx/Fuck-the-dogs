extends RefCounted
# Barridos con dibujo propio por nivel: 0 basurita, 1 el de siempre, 2 imponente.
# Arcos centrados en la textura, frente = arriba, borde exterior a 0.49 del centro.
const Tier = preload("res://scripts/armas_tier.gd")
const FRAMES := 8
const ESTILO := {   # medio ángulo, cuchillas, colores de afuera hacia adentro
	"dia":    {"half": 107.5, "n": 1, "c": [Color(1, 1, 1), Color(0.55, 1.0, 1.0), Color(0.1, 0.65, 1.0), Color(0.5, 0.15, 0.9)]},
	"garra":  {"half": 80.0,  "n": 3, "c": [Color(0.95, 1.0, 0.95), Color(0.45, 1.0, 0.5), Color(0.05, 0.75, 0.35), Color(0.35, 0.05, 0.5)]},
	"knight": {"half": 100.0, "n": 1, "c": [Color(1, 1, 1), Color(1.0, 0.9, 0.35), Color(0.3, 0.65, 1.0), Color(0.15, 0.15, 0.75)]},
	"onda":   {"half": 78.0,  "n": 3, "c": [Color(0.95, 1.0, 0.95), Color(0.45, 1.0, 0.5), Color(0.05, 0.75, 0.35), Color(0.35, 0.05, 0.5)]},
}
const MUGRE := [Color(0.72, 0.63, 0.47), Color(0.48, 0.38, 0.26)]

static var _tex := {}
static var _aro: TorusMesh = null
static var _caja: BoxMesh = null
static var _quad: QuadMesh = null

static func textura(tipo: String, t: int) -> ImageTexture:
	var clave := "%s%d" % [tipo, t]
	if not _tex.has(clave):
		_tex[clave] = _estocada(t) if tipo == "estocada" else _arco(tipo, t)
	return _tex[clave]

static func _arco(tipo: String, t: int) -> ImageTexture:
	var e: Dictionary = ESTILO[tipo]
	var cell := 32 if t == 0 else 96
	var half: float = e.half * (0.6 if t == 0 else 1.0)
	var cols: Array = e.c
	var onda := tipo == "onda"
	var img := Image.create_empty(cell * FRAMES, cell, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for f in FRAMES:
		var p := float(f + 1) / FRAMES
		var head := half if onda else lerpf(-half * 0.3, half, minf(1.0, p * 2.0))
		var tail := -half if onda else lerpf(-half, half * 0.5, clampf(p * 1.4 - 0.55, 0.0, 1.0))
		var fade := 1.0 if onda else clampf(1.0 - maxf(0.0, p - 0.7) * 2.2, 0.0, 1.0)
		for y in cell:
			for x in cell:
				var v := Vector2(x + 0.5 - cell * 0.5, y + 0.5 - cell * 0.5) / cell
				var d := v.length()
				var deg := wrapf(rad_to_deg(v.angle()) + 90.0, -180.0, 180.0)
				if d > 0.49 or deg < tail or deg > head:
					continue
				var k := clampf((deg - tail) / maxf(1.0, head - tail), 0.0, 1.0)
				var punta := maxf(0.0, sin((k if not onda else (deg + half) / (half * 2.0)) * PI * 0.92))
				var col: Color
				if t == 0:   # un rayón chueco, cortado y color tierra
					var r := 0.40 + sin(deg * 0.11 + f) * 0.025
					if absf(d - r) > 0.022 or int(deg + 200.0) % 23 < 8:
						if rng.randf() > 0.006 or d < 0.28:
							continue
					col = MUGRE[0] if d > r else MUGRE[1]
					col.a = fade * 0.9
				else:
					var llama := 0.5 + 0.5 * sin(deg * 0.22 - f * 1.9) * sin(deg * 0.09 + f * 1.3)
					var borde := 0.43 + 0.06 * llama   # lenguas de fuego en el filo
					var grosor := 0.04 + 0.17 * punta
					var u := (borde - d) / grosor
					if u >= 0.0 and u <= 1.0:
						col = cols[mini(3, int(u * 4.0))]
						if e.n == 3 and u > 0.25 and int(u * 11.0) % 3 == 0:
							col = Color(0.02, 0.06, 0.03)   # separa las tres garras
						col.a = 1.0
					elif d > borde and d < 0.49 and rng.randf() < 0.22 * punta:
						col = cols[rng.randi_range(0, 1)]
					elif absf(d - (borde - grosor - 0.07)) < 0.012 and punta > 0.4:
						col = cols[1]   # eco interior
						col.a = 0.85
					elif d > 0.12 and d < borde - grosor and absf(fmod(deg + 360.0, 19.0) - 9.5) < 0.9 and rng.randf() < 0.5 * k:
						col = cols[2]   # líneas de velocidad
						col.a = 0.6
					elif d < borde - grosor and d > borde - grosor - 0.16:
						col = cols[3]   # resplandor
						col.a = 0.28 * punta
					else:
						continue
					col.a *= fade * clampf(0.35 + k * 1.2, 0.0, 1.0) if not onda else 1.0
				img.set_pixel(f * cell + x, y, col)
	return ImageTexture.create_from_image(img)

# Estocada: el +X del dibujo apunta al frente
static func _estocada(t: int) -> ImageTexture:
	var w := 24 if t == 0 else 96
	var h := 7 if t == 0 else 32
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for x in w:
		var k := float(x) / (w - 1)
		for y in h:
			if t == 0:   # palito chueco y cortado
				if x > 3 and x < 17 and y == 3 + int(round(sin(x * 0.8))) and x % 6 != 5:
					img.set_pixel(x, y, MUGRE[x % 2])
				continue
			var a := absf(y - (h - 1) * 0.5) / (h * 0.5)
			var cuerpo := (0.08 + 0.5 * k) if k < 0.82 else (1.0 - k) * 3.2   # lanza con punta
			cuerpo += 0.14 * sin(x * 0.55) * sin(x * 0.23)
			var col: Color
			if a < cuerpo * 0.35:
				col = Color(1, 1, 1)
			elif a < cuerpo * 0.65:
				col = Color(1.0, 0.9, 0.35)
			elif a < cuerpo:
				col = Color(0.3, 0.65, 1.0, 0.9)
			elif rng.randf() < 0.07 * k or (absf(a - 0.8) < 0.04 and x % 9 < 5):
				col = Color(0.7, 0.9, 1.0, 0.8)
			else:
				continue
			col.a *= clampf(k * 2.5, 0.0, 1.0)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

static func _mat(color: Color, tex: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.albedo_texture = tex
	m.albedo_color = color
	return m

static func _nodo(escena: Node, malla: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = malla
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	escena.add_child(mi)
	mi.global_position = pos
	return mi

# Extras del nivel imponente: arco fantasma, onda en el piso, colmillos de luz y destello
static func imponente(escena: Node, pos: Vector3, yaw: float, tipo: String, radio: float) -> void:
	if escena == null or Ajustes.particulas == 0:
		return
	if _aro == null:
		_aro = TorusMesh.new()
		_aro.inner_radius = 0.9
		_aro.outer_radius = 1.0
		_aro.rings = 24
		_aro.ring_segments = 4
		_caja = BoxMesh.new()
		_quad = QuadMesh.new()
	var e: Dictionary = ESTILO[tipo]
	var cols: Array = e.c

	var em := _mat(Color(cols[2], 0.75), textura(tipo, 2))
	em.uv1_scale = Vector3(1.0 / FRAMES, 1, 1)
	var eco := _nodo(escena, _quad, em, Vector3(pos.x, pos.y + 0.35, pos.z))
	eco.rotation = Vector3(PI / 2.0, yaw, 0.0)
	eco.scale = Vector3.ONE * (radio * 1.2 / 0.49)
	eco.visible = false
	var tw := eco.create_tween()
	tw.tween_interval(0.07)
	tw.tween_callback(eco.show)
	tw.tween_method(func(v: float): em.uv1_offset.x = mini(int(v), FRAMES - 1) / float(FRAMES), 0.0, float(FRAMES), 0.3)
	tw.tween_callback(eco.queue_free)

	var am := _mat(Color(cols[1], 0.9))
	var aro := _nodo(escena, _aro, am, Vector3(pos.x, 0.12, pos.z))
	aro.scale = Vector3(0.4, 0.4, 0.4)
	var ta := aro.create_tween().set_parallel(true)
	ta.tween_property(aro, "scale", Vector3(radio, 0.4, radio), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	ta.tween_property(am, "albedo_color:a", 0.0, 0.28)
	ta.chain().tween_callback(aro.queue_free)

	var n := 9 if Ajustes.particulas == 2 else 5
	var half := deg_to_rad(e.half * 0.9)
	for i in n:
		var ang := yaw + lerpf(-half, half, i / float(n - 1))
		var pm := _mat(Color(cols[1 + i % 2], 0.95))
		var base := Vector3(pos.x + sin(ang) * radio, 0.0, pos.z + cos(ang) * radio)
		var c := _nodo(escena, _caja, pm, base)
		c.rotation = Vector3(0.0, ang, 0.0)
		c.scale = Vector3(0.45, 0.05, 0.45)
		c.visible = false
		var alto := randf_range(1.4, 2.6)
		var tc := c.create_tween()
		tc.tween_interval(i * 0.018)   # brotan en cadena siguiendo el tajo
		tc.tween_callback(c.show)
		tc.tween_property(c, "scale", Vector3(0.28, alto, 0.28), 0.09).set_ease(Tween.EASE_OUT)
		tc.parallel().tween_property(c, "position:y", alto * 0.5, 0.09)
		tc.tween_property(c, "scale", Vector3(0.01, alto * 1.5, 0.01), 0.18)
		tc.parallel().tween_property(pm, "albedo_color:a", 0.0, 0.18)
		tc.tween_callback(c.queue_free)

	if Ajustes.luz_real:
		var luz := OmniLight3D.new()
		luz.light_color = cols[1]
		luz.light_energy = 3.0
		luz.omni_range = radio * 1.6
		escena.add_child(luz)
		luz.global_position = pos + Vector3(sin(yaw), 0.6, cos(yaw)) * 1.5
		var tl := luz.create_tween()
		tl.tween_property(luz, "light_energy", 0.0, 0.22)
		tl.tween_callback(luz.queue_free)
