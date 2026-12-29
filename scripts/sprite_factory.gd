extends Node
class_name SpriteFactory

# ==============================================================================
# GENERADOR PROCEDURAL DE TEXTURAS PIXEL ART (CERO ARCHIVOS EXTERNOS, 60 FPS)
# ==============================================================================

static var _cache_tex: Dictionary = {}
static var _cache_img: Dictionary = {}

static func get_tex(id: String) -> ImageTexture:
	if _cache_tex.has(id):
		return _cache_tex[id]
	var img = get_image(id)
	var tex = ImageTexture.create_from_image(img)
	_cache_tex[id] = tex
	return tex

static func get_image(id: String) -> Image:
	if _cache_img.has(id):
		return _cache_img[id]
	var img = _create_raw_image(id)
	_cache_img[id] = img
	return img

static func _create_raw_image(id: String) -> Image:
	var img: Image = null
	match id:
		"cat_body":
			img = _draw_cat_body()
		"cat_tail":
			img = _draw_cat_tail()
		"guitar":
			img = _draw_guitar()
		"dog_golden":
			img = _draw_dog(Color("#ffb703"), Color("#fb8500"), Color("#ffeaa7"), false)
		"dog_dalmatian":
			img = _draw_dog(Color("#ffffff"), Color("#141419"), Color("#e8eaed"), true)
		"dog_boxer":
			img = _draw_dog(Color("#9c5123"), Color("#5c2d12"), Color("#3d1d0a"), false)
		"dog_husky":
			img = _draw_dog(Color("#5a6b7c"), Color("#243342"), Color("#ffffff"), false)
		"bow":
			img = _draw_bow()
		"sword":
			img = _draw_sword()
		"tree_pine":
			img = _draw_pine_tree()
		"tree_pink":
			img = _draw_fantasy_tree(Color("#ff3377"), Color("#b8004f"), Color("#ff85b3"))
		"tree_blue":
			img = _draw_fantasy_tree(Color("#00bbf9"), Color("#005f73"), Color("#70e0ff"))
		"tree_gold":
			img = _draw_fantasy_tree(Color("#ffaa00"), Color("#ba5500"), Color("#ffe066"))
		"tree_green":
			img = _draw_fantasy_tree(Color("#00e676"), Color("#007e33"), Color("#69f0ae"))
		"bush":
			img = _draw_bush()
		"stump":
			img = _draw_stump()
		"rock":
			img = _draw_rock()
		"mushroom":
			img = _draw_mushroom()
		"flower":
			img = _draw_flower()
		"note_single":
			img = _draw_note_single()
		"note_double":
			img = _draw_note_double()
		"note_quarter":
			img = _draw_note_quarter()
		"arrow":
			img = _draw_arrow()
		"sonic_burst":
			img = _draw_sonic_burst()
		"boss_angel_body":
			img = _draw_boss_angel_body()
		"boss_angel_wings":
			img = _draw_boss_angel_wings()
		"boss_halo":
			img = _draw_boss_halo()
		"holy_orb":
			img = _draw_holy_orb()
		"holy_feather":
			img = _draw_holy_feather()
		"holy_pillar":
			img = _draw_holy_pillar()
		"icon_faster_attack":
			img = _draw_icon_faster_attack()
		"icon_more_damage":
			img = _draw_icon_more_damage()
		"icon_multishot":
			img = _draw_icon_multishot()
		"icon_move_speed":
			img = _draw_icon_move_speed()
		"icon_heal_and_hp":
			img = _draw_icon_heal_and_hp()
		"icon_pogo_shield":
			img = _draw_icon_pogo_shield()
		"icon_soy_gay":
			img = _draw_icon_soy_gay()
		_:
			img = Image.create(16, 16, false, Image.FORMAT_RGBA8)
			img.fill(Color.WHITE)
			
	return img

# ==============================================================================
# SPRITES DEL JUGADOR (GATITO NEGRO Y GUITARRA)
# ==============================================================================

static func _draw_cat_body() -> Image:
	var w = 24
	var h = 26
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	
	var c_black = Color("#14151a")
	var c_dark = Color("#22242e")
	var c_outline = Color("#0d0d12")
	var c_pink = Color("#f47b93")
	var c_eye = Color("#00ff88") # Esmeralda brillante anime neón
	var c_pupil = Color("#042f1a")
	var c_white = Color("#ffffff")
	var c_chest = Color("#ffffff")
	
	# Orejas puntiagudas (Y: 2 a 8)
	_rect(img, 3, 2, 3, 6, c_dark)
	_rect(img, 4, 3, 1, 4, c_pink)
	_rect(img, 3, 2, 1, 6, c_outline)
	_rect(img, 18, 2, 3, 6, c_dark)
	_rect(img, 19, 3, 1, 4, c_pink)
	_rect(img, 20, 2, 1, 6, c_outline)
	
	# Cabeza chibi (Y: 7 a 17, X: 4 a 19)
	_rect(img, 4, 7, 16, 10, c_dark)
	_rect(img, 5, 8, 14, 8, c_black)
	
	# Ojos grandes brillantes (Y: 10 a 13)
	_rect(img, 6, 10, 3, 3, c_eye)
	_rect(img, 7, 11, 2, 2, c_pupil)
	img.set_pixel(6, 10, c_white)
	
	_rect(img, 15, 10, 3, 3, c_eye)
	_rect(img, 15, 11, 2, 2, c_pupil)
	img.set_pixel(15, 10, c_white)
	
	# Nariz rosa y boca
	img.set_pixel(11, 13, c_pink)
	img.set_pixel(12, 13, c_pink)
	img.set_pixel(10, 14, c_white)
	img.set_pixel(13, 14, c_white)
	
	# Bigotes blancos en los lados
	_line_h(img, 1, 11, 3, c_white)
	_line_h(img, 0, 13, 4, c_white)
	_line_h(img, 20, 11, 3, c_white)
	_line_h(img, 20, 13, 4, c_white)
	
	# Cuerpo (Y: 17 a 23, X: 6 a 17)
	_rect(img, 6, 17, 12, 6, c_dark)
	_rect(img, 7, 18, 10, 5, c_black)
	_rect(img, 10, 17, 4, 4, c_chest)
	img.set_pixel(11, 21, c_chest)
	img.set_pixel(12, 21, c_chest)
	
	# Patitas (Y: 23 a 25)
	_rect(img, 7, 23, 3, 3, c_dark)
	_rect(img, 14, 23, 3, 3, c_dark)
	
	return img

static func _draw_cat_tail() -> Image:
	var img = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c_black = Color("#14151a")
	var c_dark = Color("#22242e")
	
	_rect(img, 12, 12, 3, 3, c_dark)
	_rect(img, 9, 9, 4, 4, c_black)
	_rect(img, 6, 6, 4, 4, c_black)
	_rect(img, 4, 3, 4, 4, c_dark)
	_rect(img, 5, 1, 3, 3, c_black)
	return img

static func _draw_guitar() -> Image:
	var w = 26
	var h = 14
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	
	var c_red = Color("#ff1744")
	var c_darkred = Color("#b71c1c")
	var c_wood = Color("#e0a96d")
	var c_white = Color("#ffffff")
	var c_black = Color("#111116")
	
	_rect(img, 2, 3, 9, 8, c_red)
	_rect(img, 4, 1, 4, 3, c_red)
	_rect(img, 4, 10, 4, 3, c_red)
	_rect(img, 1, 4, 2, 6, c_darkred)
	
	_rect(img, 6, 4, 4, 5, c_white)
	_rect(img, 7, 5, 2, 1, c_black)
	_rect(img, 7, 7, 2, 1, c_black)
	
	_rect(img, 11, 5, 11, 3, c_wood)
	_line_h(img, 11, 6, 11, c_black)
	
	_rect(img, 22, 4, 4, 5, c_black)
	img.set_pixel(23, 3, c_white)
	img.set_pixel(25, 3, c_white)
	img.set_pixel(23, 9, c_white)
	img.set_pixel(25, 9, c_white)
	
	return img

# ==============================================================================
# SPRITES DE LOS PERROS (4 SKINS)
# ==============================================================================

static func _draw_dog(primary: Color, secondary: Color, muzzle: Color, has_spots: bool) -> Image:
	var w = 24
	var h = 26
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	
	var c_nose = Color("#141419")
	var c_tongue = Color("#f47b93")
	var c_white = Color("#ffffff")
	var c_eye = Color("#191a24")
	
	_rect(img, 2, 7, 3, 8, secondary)
	_rect(img, 19, 7, 3, 8, secondary)
	_rect(img, 4, 5, 16, 11, primary)
	
	if has_spots:
		_rect(img, 6, 7, 2, 3, secondary)
		_rect(img, 16, 12, 3, 2, secondary)
		_rect(img, 11, 20, 2, 2, secondary)
		
	_rect(img, 6, 8, 3, 3, c_eye)
	img.set_pixel(6, 8, c_white)
	_rect(img, 15, 8, 3, 3, c_eye)
	img.set_pixel(15, 8, c_white)
	
	_rect(img, 8, 11, 8, 4, muzzle)
	_rect(img, 10, 11, 4, 2, c_nose)
	_rect(img, 12, 14, 2, 2, c_tongue)
	
	_rect(img, 6, 16, 12, 7, primary)
	_rect(img, 6, 23, 4, 3, secondary)
	_rect(img, 14, 23, 4, 3, secondary)
	
	return img

static func _draw_bow() -> Image:
	var img = Image.create(16, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c_wood = Color("#8f562b")
	var c_string = Color("#e5e7eb")
	
	_rect(img, 3, 2, 3, 3, c_wood)
	_rect(img, 6, 5, 3, 4, c_wood)
	_rect(img, 8, 9, 3, 6, c_wood)
	_rect(img, 6, 15, 3, 4, c_wood)
	_rect(img, 3, 19, 3, 3, c_wood)
	_line_v(img, 3, 4, 16, c_string)
	return img

static func _draw_sword() -> Image:
	var img = Image.create(12, 28, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c_steel = Color("#d8dbe2")
	var c_shine = Color("#ffffff")
	var c_gold = Color("#e5a84b")
	var c_hilt = Color("#543417")
	
	_rect(img, 4, 2, 4, 17, c_steel)
	_line_v(img, 5, 3, 15, c_shine)
	img.set_pixel(5, 1, c_steel)
	img.set_pixel(6, 1, c_steel)
	
	_rect(img, 1, 19, 10, 3, c_gold)
	_rect(img, 4, 22, 4, 4, c_hilt)
	_rect(img, 3, 26, 6, 2, c_gold)
	return img

# ==============================================================================
# ELEMENTOS DEL BOSQUE Y ÁRBOLES DE FANTASÍA (ESTILO COLORIDO PASTEL)
# ==============================================================================

static func _draw_fantasy_tree(primary: Color, shadow: Color, highlight: Color) -> Image:
	var w = 46
	var h = 60
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	
	var c_trunk = Color("#4a2e18")
	var c_trunk_dark = Color("#321d0d")
	var c_trunk_light = Color("#664124")
	
	# Tronco visible abajo (X: 19 a 27, Y: 40 a 58)
	_rect(img, 20, 38, 6, 20, c_trunk)
	_rect(img, 18, 52, 10, 6, c_trunk) # Raíces
	_rect(img, 20, 38, 2, 20, c_trunk_light) # Brillo lateral
	_rect(img, 24, 38, 2, 20, c_trunk_dark) # Sombra
	
	# Capa Inferior de Copa Esponjosa (Y: 22 a 42)
	_circle_filled(img, 13, 32, 11, shadow)
	_circle_filled(img, 13, 30, 10, primary)
	_circle_filled(img, 33, 32, 11, shadow)
	_circle_filled(img, 33, 30, 10, primary)
	_circle_filled(img, 23, 34, 13, shadow)
	_circle_filled(img, 23, 32, 12, primary)
	
	# Capa Media de Copa (Y: 14 a 30)
	_circle_filled(img, 16, 20, 10, shadow)
	_circle_filled(img, 16, 18, 9, primary)
	_circle_filled(img, 30, 20, 10, shadow)
	_circle_filled(img, 30, 18, 9, primary)
	_circle_filled(img, 23, 22, 12, shadow)
	_circle_filled(img, 23, 20, 11, primary)
	
	# Capa Superior / Punta Esponjosa (Y: 4 a 18)
	_circle_filled(img, 23, 11, 10, shadow)
	_circle_filled(img, 23, 9, 9, primary)
	
	# Brillos superiores de luz natural (highlight pastel)
	_circle_filled(img, 22, 7, 5, highlight)
	_circle_filled(img, 15, 16, 4, highlight)
	_circle_filled(img, 28, 16, 4, highlight)
	_circle_filled(img, 13, 28, 4, highlight)
	_circle_filled(img, 32, 28, 4, highlight)
	
	return img

static func _circle_filled(img: Image, cx: int, cy: int, r: int, col: Color) -> void:
	var r2 = r * r
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			if x * x + y * y <= r2:
				var px = cx + x
				var py = cy + y
				if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
					img.set_pixel(px, py, col)

static func _draw_pine_tree() -> Image:
	var w = 36
	var h = 56
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	
	var c_trunk = Color("#4a2e18")
	var c_leaf1 = Color("#112413")
	var c_leaf2 = Color("#1b4720")
	var c_leaf3 = Color("#2a6a32")
	var c_highlight = Color("#429c4e")
	
	_rect(img, 15, 42, 6, 14, c_trunk)
	_triangle(img, 18, 28, 32, 16, c_leaf1, c_leaf2, c_highlight)
	_triangle(img, 18, 16, 26, 15, c_leaf1, c_leaf2, c_highlight)
	_triangle(img, 18, 4, 18, 14, c_leaf2, c_leaf3, c_highlight)
	return img

static func _draw_bush() -> Image:
	var img = Image.create(24, 20, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c_dark = Color("#18381c")
	var c_mid = Color("#285c2e")
	var c_light = Color("#3a8242")
	var c_berry = Color("#f47b93")
	
	_rect(img, 2, 6, 20, 12, c_dark)
	_rect(img, 4, 4, 16, 14, c_mid)
	_rect(img, 6, 3, 12, 14, c_light)
	
	img.set_pixel(6, 7, c_berry)
	img.set_pixel(14, 6, c_berry)
	img.set_pixel(9, 12, c_berry)
	img.set_pixel(17, 11, c_berry)
	return img

static func _draw_stump() -> Image:
	var img = Image.create(20, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c_bark = Color("#4a2e18")
	var c_top = Color("#a3794f")
	var c_ring = Color("#755333")
	var c_moss = Color("#3a8242")
	
	_rect(img, 3, 5, 14, 10, c_bark)
	_rect(img, 4, 2, 12, 6, c_top)
	_rect(img, 7, 3, 6, 4, c_ring)
	img.set_pixel(3, 11, c_moss)
	img.set_pixel(4, 12, c_moss)
	img.set_pixel(16, 10, c_moss)
	return img

static func _draw_rock() -> Image:
	var img = Image.create(22, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c_dark = Color("#2b303c")
	var c_mid = Color("#4a5160")
	var c_light = Color("#7b8599")
	var c_moss = Color("#387342")
	
	_rect(img, 2, 5, 18, 10, c_dark)
	_rect(img, 3, 3, 16, 11, c_mid)
	_rect(img, 5, 3, 10, 5, c_light)
	img.set_pixel(3, 11, c_moss)
	img.set_pixel(4, 12, c_moss)
	img.set_pixel(17, 10, c_moss)
	return img

static func _draw_mushroom() -> Image:
	var img = Image.create(14, 14, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c_cap = Color("#f47b93")
	var c_white = Color("#ffffff")
	var c_stem = Color("#e5e7eb")
	
	_rect(img, 5, 7, 4, 6, c_stem)
	_rect(img, 2, 3, 10, 5, c_cap)
	_rect(img, 4, 1, 6, 3, c_cap)
	img.set_pixel(4, 4, c_white)
	img.set_pixel(9, 3, c_white)
	img.set_pixel(10, 5, c_white)
	return img

static func _draw_flower() -> Image:
	var img = Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c_yellow = Color("#ffea00")
	var c_petal = Color("#ff007f")
	var c_stem = Color("#00e676")
	
	_rect(img, 5, 7, 2, 5, c_stem)
	_rect(img, 3, 3, 6, 5, c_petal)
	_rect(img, 5, 4, 2, 3, c_yellow)
	return img

# ==============================================================================
# PROYECTILES CON BRILLO PIXEL ART (BATCHEADOS A 60 FPS, CERO DRAW CALLS EXTRAS)
# ==============================================================================

static func _draw_note_single() -> Image:
	var w = 22
	var h = 22
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var col = Color("#00f0ff")
	var glow = Color(0.0, 0.94, 1.0, 0.4)
	var c_white = Color("#ffffff")
	
	# Halo de brillo neón exterior
	_rect(img, 3, 11, 9, 8, glow)
	_rect(img, 7, 3, 6, 14, glow)
	
	# Cabeza de la nota
	_rect(img, 5, 13, 5, 4, col)
	_rect(img, 6, 14, 2, 2, c_white)
	# Plica
	_rect(img, 9, 5, 2, 10, col)
	# Corchete
	_rect(img, 11, 5, 4, 3, col)
	_rect(img, 14, 7, 2, 4, col)
	return img

static func _draw_note_double() -> Image:
	var w = 24
	var h = 22
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var col = Color("#ff007f")
	var glow = Color(1.0, 0.0, 0.5, 0.4)
	var c_white = Color("#ffffff")
	
	# Halo de brillo exterior
	_rect(img, 2, 11, 20, 8, glow)
	_rect(img, 6, 3, 15, 14, glow)
	
	# Cabeza 1
	_rect(img, 4, 13, 5, 4, col)
	_rect(img, 5, 14, 2, 2, c_white)
	# Cabeza 2
	_rect(img, 14, 13, 5, 4, col)
	_rect(img, 15, 14, 2, 2, c_white)
	# Plicas
	_rect(img, 8, 5, 2, 10, col)
	_rect(img, 18, 5, 2, 10, col)
	# Barra de unión
	_rect(img, 8, 5, 12, 3, col)
	return img

static func _draw_note_quarter() -> Image:
	var w = 20
	var h = 22
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var col = Color("#ffd166")
	var glow = Color(1.0, 0.82, 0.4, 0.4)
	var c_white = Color("#ffffff")
	
	# Halo de brillo exterior
	_rect(img, 3, 11, 9, 8, glow)
	_rect(img, 7, 3, 6, 14, glow)
	
	_rect(img, 5, 13, 5, 4, col)
	_rect(img, 6, 14, 2, 2, c_white)
	_rect(img, 9, 5, 2, 10, col)
	return img

static func _draw_arrow() -> Image:
	var img = Image.create(28, 14, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var glow = Color(1.0, 0.4, 0.1, 0.45)
	
	# Halo de brillo ardiente en punta y cuerpo
	_rect(img, 18, 3, 9, 8, glow)
	_rect(img, 6, 5, 16, 4, glow)
	
	# Punta afilada brillante
	_rect(img, 20, 5, 5, 4, Color("#ff2a2a"))
	_rect(img, 25, 6, 2, 2, Color("#ffea00"))
	# Vástago de madera
	_rect(img, 8, 6, 14, 2, Color("#c47b3b"))
	# Plumas traseras
	_rect(img, 4, 3, 4, 3, Color("#ffffff"))
	_rect(img, 4, 8, 4, 3, Color("#ffffff"))
	_rect(img, 1, 4, 4, 3, Color("#ffb703"))
	_rect(img, 1, 7, 4, 3, Color("#ffb703"))
	return img

static func _draw_sonic_burst() -> Image:
	var sz = 38
	var img = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	
	var c_gold = Color("#ffe600")
	var c_cyan = Color("#00f0ff")
	var c_pink = Color("#ff007f")
	var c_white = Color("#ffffff")
	
	var center = Vector2i(14, sz / 2)
	
	# Anillo acústico central (el 'O' del dibujo)
	_circle_filled(img, center.x, center.y, 8, Color(0, 0.94, 1.0, 0.4))
	_circle_filled(img, center.x, center.y, 6, c_cyan)
	_circle_filled(img, center.x, center.y, 3, c_white)
	
	# Púas puntiagudas de estallido sónico (las puntas '/\/\/\' del dibujo)
	_triangle(img, 28, center.y - 10, 8, 12, c_gold, c_gold, c_white)
	_triangle(img, 32, center.y - 3, 10, 14, c_gold, c_gold, c_white)
	_triangle(img, 28, center.y + 6, 8, 12, c_gold, c_gold, c_white)
	
	# Pequeña nota musical saliendo despedida hacia arriba (del dibujo)
	_rect(img, 24, 4, 3, 2, c_pink)
	_rect(img, 26, 2, 1, 3, c_pink)
	_rect(img, 28, 4, 3, 2, c_pink)
	_rect(img, 30, 2, 1, 3, c_pink)
	_rect(img, 26, 2, 5, 1, c_pink)
	
	return img

# ==============================================================================
# SPRITES DEL JEFE: CAN-GELUS (EL PERRO ÁNGEL DIVINO) Y PROYECTILES SAGRADOS
# ==============================================================================

static func _draw_boss_angel_body() -> Image:
	var w = 44
	var h = 48
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var c_white = Color("#ffffff")
	var c_fur_soft = Color("#fff8ea")
	var c_gold = Color("#ffd700")
	var c_gold_light = Color("#fff3a3")
	var c_armor = Color("#f4b41a")
	var c_gem = Color("#00f0ff")
	var c_eye = Color("#00ffff")
	var c_nose = Color("#22232a")

	# Orejas divinas doradas y blancas (Y: 6 a 20)
	_rect(img, 6, 8, 6, 12, c_gold)
	_rect(img, 7, 9, 4, 10, c_gold_light)
	_rect(img, 32, 8, 6, 12, c_gold)
	_rect(img, 33, 9, 4, 10, c_gold_light)

	# Cabeza sagrada (Y: 10 a 28, X: 10 a 34)
	_rect(img, 10, 10, 24, 18, c_fur_soft)
	_rect(img, 12, 11, 20, 16, c_white)

	# Marca sagrada dorada en la frente
	_rect(img, 21, 11, 2, 6, c_gold)
	_rect(img, 19, 13, 6, 2, c_gold)
	img.set_pixel(21, 13, c_white)

	# Ojos celestiales brillantes anime
	_rect(img, 13, 16, 5, 4, c_eye)
	_rect(img, 14, 17, 3, 2, Color("#003844"))
	img.set_pixel(14, 16, c_white)

	_rect(img, 26, 16, 5, 4, c_eye)
	_rect(img, 27, 17, 3, 2, Color("#003844"))
	img.set_pixel(27, 16, c_white)

	# Hocico divino y nariz
	_rect(img, 17, 21, 10, 6, c_fur_soft)
	_rect(img, 20, 21, 4, 3, c_nose)
	_line_h(img, 19, 25, 6, Color("#d4b896"))

	# Pectoral / Armadura divina con gema celestial
	_rect(img, 12, 28, 20, 12, c_armor)
	_rect(img, 14, 29, 16, 10, c_gold)
	_rect(img, 16, 30, 12, 2, c_gold_light)
	_rect(img, 20, 32, 4, 4, c_gem)
	img.set_pixel(21, 33, c_white)

	# Patitas celestiales con brazaletes dorados
	_rect(img, 10, 38, 7, 8, c_white)
	_rect(img, 10, 39, 7, 2, c_gold)
	_rect(img, 27, 38, 7, 8, c_white)
	_rect(img, 27, 39, 7, 2, c_gold)

	return img

static func _draw_boss_angel_wings() -> Image:
	var w = 64
	var h = 40
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var c_base = Color("#d8ebf2")
	var c_mid = Color("#f4fafc")
	var c_white = Color("#ffffff")
	var c_tip = Color("#ffe57f")

	# Ala Izquierda (curvada hacia arriba y extendida)
	for i in range(5):
		var y_off = i * 6
		var len_x = 26 - i * 3
		_rect(img, 6 + i * 2, 8 + y_off, len_x, 5, c_base)
		_rect(img, 7 + i * 2, 9 + y_off, len_x - 2, 4, c_mid)
		_rect(img, 8 + i * 2, 10 + y_off, len_x - 4, 2, c_white)
		# Plumas punteadas doradas
		_rect(img, 4 + i, 8 + y_off, 3, 3, c_tip)

	# Ala Derecha (simétrica)
	for i in range(5):
		var y_off = i * 6
		var len_x = 26 - i * 3
		var start_x = 34 + i
		_rect(img, start_x, 8 + y_off, len_x, 5, c_base)
		_rect(img, start_x + 1, 9 + y_off, len_x - 2, 4, c_mid)
		_rect(img, start_x + 2, 10 + y_off, len_x - 4, 2, c_white)
		_rect(img, start_x + len_x - 2, 8 + y_off, 3, 3, c_tip)

	return img

static func _draw_boss_halo() -> Image:
	var w = 36
	var h = 18
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var c_glow = Color(1.0, 0.85, 0.2, 0.3)
	var c_gold = Color("#ffd700")
	var c_bright = Color("#fff8cc")
	var c_white = Color("#ffffff")

	# Elipse dorada flotante
	_rect(img, 4, 4, 28, 10, c_glow)
	_rect(img, 6, 5, 24, 8, c_gold)
	_rect(img, 8, 6, 20, 6, Color(0, 0, 0, 0)) # Hueco central
	_rect(img, 8, 5, 20, 2, c_bright) # Brillo superior
	img.set_pixel(18, 5, c_white)
	img.set_pixel(17, 5, c_white)

	# 4 destellos en cruz
	_rect(img, 17, 1, 2, 4, c_bright)
	_rect(img, 17, 13, 2, 4, c_bright)
	_rect(img, 1, 8, 4, 2, c_bright)
	_rect(img, 31, 8, 4, 2, c_bright)

	return img

static func _draw_holy_orb() -> Image:
	var sz = 22
	var img = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var c_outer = Color(1.0, 0.85, 0.1, 0.4)
	var c_gold = Color("#ffc107")
	var c_cyan = Color("#00e5ff")
	var c_white = Color("#ffffff")

	_circle_filled(img, 11, 11, 10, c_outer)
	_circle_filled(img, 11, 11, 8, c_gold)
	_circle_filled(img, 11, 11, 6, c_cyan)
	_circle_filled(img, 11, 11, 3, c_white)

	return img

static func _draw_holy_feather() -> Image:
	var w = 26
	var h = 14
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var c_glow = Color(0.0, 0.9, 1.0, 0.35)
	var c_base = Color("#e0f7fa")
	var c_white = Color("#ffffff")
	var c_gold = Color("#ffd700")

	# Halo exterior
	_rect(img, 2, 3, 22, 8, c_glow)
	# Vástago central
	_line_h(img, 3, 7, 20, c_gold)
	# Barbas de pluma
	_rect(img, 6, 4, 14, 6, c_base)
	_rect(img, 9, 5, 10, 4, c_white)
	# Punta afilada
	_rect(img, 20, 6, 4, 2, c_gold)
	img.set_pixel(24, 7, c_white)

	return img

static func _draw_holy_pillar() -> Image:
	var w = 36
	var h = 110
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var c_glow = Color(1.0, 0.88, 0.2, 0.25)
	var c_mid = Color(0.2, 0.95, 1.0, 0.65)
	var c_core = Color("#ffffff")

	_rect(img, 2, 0, 32, 110, c_glow)
	_rect(img, 8, 0, 20, 110, c_mid)
	_rect(img, 14, 0, 8, 110, c_core)

	return img


# ==============================================================================
# ICONOS DE MEJORAS (PROCEDURALES, ESTILO ARCADE ORIGINAL, CERO EMOJIS)
# ==============================================================================

static func _draw_icon_faster_attack() -> Image:
	var w = 36
	var h = 36
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	# Fondo circular aura cian
	var c_bg = Color(0.0, 0.94, 1.0, 0.15)
	var c_neon = Color("#00f0ff")
	var c_gold = Color("#ffd166")
	var c_white = Color("#ffffff")
	var c_dark = Color("#0d1b2a")

	_rect(img, 6, 6, 24, 24, c_bg)
	_rect(img, 4, 8, 28, 20, c_bg)
	_rect(img, 8, 4, 20, 28, c_bg)

	# Rayos de velocidad en fondo
	_line_h(img, 2, 8, 8, Color(c_neon.r, c_neon.g, c_neon.b, 0.6))
	_line_h(img, 0, 16, 10, Color(c_neon.r, c_neon.g, c_neon.b, 0.8))
	_line_h(img, 3, 24, 7, Color(c_neon.r, c_neon.g, c_neon.b, 0.5))

	# Guitarra eléctrica diagonal rápida
	# Mástil (diagonal de abajo izq a arriba der)
	for i in range(16):
		var x = 12 + i
		var y = 24 - i
		img.set_pixel(x, y, c_white)
		img.set_pixel(x + 1, y, c_dark)

	# Cuerpo de guitarra
	_rect(img, 8, 20, 8, 8, c_neon)
	_rect(img, 10, 18, 5, 4, c_neon)
	_rect(img, 11, 21, 3, 3, c_dark) # Pastilla
	_rect(img, 12, 22, 1, 1, c_white)

	# Rayo eléctrico reluciente sobre el mástil
	_line_v(img, 24, 8, 5, c_gold)
	_line_h(img, 22, 12, 4, c_gold)
	_line_v(img, 22, 12, 5, c_white)

	return img

static func _draw_icon_more_damage() -> Image:
	var w = 36
	var h = 36
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var c_bg = Color(1.0, 0.16, 0.33, 0.15)
	var c_red = Color("#ff2a55")
	var c_orange = Color("#ff7b00")
	var c_gold = Color("#ffd166")
	var c_dark = Color("#180309")
	var c_white = Color("#ffffff")

	_rect(img, 6, 6, 24, 24, c_bg)

	# Ondas de choque sónicas expansivas
	_rect(img, 4, 10, 2, 16, c_orange)
	_rect(img, 30, 10, 2, 16, c_orange)
	_rect(img, 1, 6, 2, 24, Color(c_red.r, c_red.g, c_red.b, 0.5))
	_rect(img, 33, 6, 2, 24, Color(c_red.r, c_red.g, c_red.b, 0.5))

	# Calavera / Púa de metal abrasiva
	_rect(img, 11, 8, 14, 12, c_red)
	_rect(img, 13, 20, 10, 6, c_red)
	_rect(img, 15, 26, 6, 3, c_red)

	# Ojos y detalles metálicos
	_rect(img, 13, 12, 3, 4, c_dark)
	_rect(img, 20, 12, 3, 4, c_dark)
	img.set_pixel(14, 13, c_gold)
	img.set_pixel(21, 13, c_gold)

	# Grieta eléctrica de distorsión
	img.set_pixel(18, 9, c_white)
	img.set_pixel(17, 10, c_white)
	img.set_pixel(18, 11, c_white)
	img.set_pixel(17, 14, c_white)
	img.set_pixel(18, 17, c_white)

	return img

static func _draw_icon_multishot() -> Image:
	var w = 36
	var h = 36
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var c_bg = Color(0.8, 0.0, 1.0, 0.15)
	var c_cyan = Color("#00f0ff")
	var c_gold = Color("#ffd166")
	var c_pink = Color("#ff2a8d")
	var c_white = Color("#ffffff")

	_rect(img, 6, 6, 24, 24, c_bg)

	# Arco conector armónico
	_line_h(img, 6, 8, 24, Color(1, 1, 1, 0.4))
	_line_h(img, 8, 7, 20, c_white)

	# 3 Notas en abanico (Izquierda: Cyan, Centro: Oro, Derecha: Rosa)
	# Nota Izquierda
	_rect(img, 5, 20, 6, 5, c_cyan)
	_line_v(img, 10, 8, 12, c_cyan)
	img.set_pixel(6, 21, c_white)

	# Nota Centro (más alta y prominente)
	_rect(img, 15, 17, 6, 5, c_gold)
	_line_v(img, 20, 7, 11, c_gold)
	img.set_pixel(16, 18, c_white)

	# Nota Derecha
	_rect(img, 25, 20, 6, 5, c_pink)
	_line_v(img, 30, 8, 12, c_pink)
	img.set_pixel(26, 21, c_white)

	# Destellos radiantes de abanico
	_line_v(img, 9, 27, 4, c_cyan)
	_line_v(img, 18, 26, 6, c_gold)
	_line_v(img, 27, 27, 4, c_pink)

	return img

static func _draw_icon_move_speed() -> Image:
	var w = 36
	var h = 36
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var c_bg = Color(1.0, 0.7, 0.0, 0.15)
	var c_gold = Color("#ffb703")
	var c_cyan = Color("#00f0ff")
	var c_white = Color("#ffffff")

	_rect(img, 6, 6, 24, 24, c_bg)

	# Estelas cinéticas veloces
	_line_h(img, 2, 10, 10, c_cyan)
	_line_h(img, 0, 17, 14, c_cyan)
	_line_h(img, 3, 24, 9, c_cyan)

	# Huella felina cibernética dorada
	# Almohadilla principal
	_rect(img, 17, 16, 11, 9, c_gold)
	_rect(img, 19, 14, 7, 2, c_gold)
	_rect(img, 20, 17, 5, 5, c_white)

	# 4 Almohadillas de garras
	_rect(img, 14, 11, 4, 4, c_gold)
	_rect(img, 19, 7, 4, 4, c_gold)
	_rect(img, 25, 7, 4, 4, c_gold)
	_rect(img, 29, 11, 4, 4, c_gold)

	img.set_pixel(15, 12, c_white)
	img.set_pixel(20, 8, c_white)
	img.set_pixel(26, 8, c_white)
	img.set_pixel(30, 12, c_white)

	return img

static func _draw_icon_heal_and_hp() -> Image:
	var w = 36
	var h = 36
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var c_bg = Color(0.0, 1.0, 0.5, 0.15)
	var c_emerald = Color("#00ff88")
	var c_silver = Color("#8d99ae")
	var c_dark = Color("#1b263b")
	var c_white = Color("#ffffff")

	_rect(img, 6, 6, 24, 24, c_bg)

	# Destellos de curación en cruz
	_rect(img, 7, 7, 3, 1, c_emerald)
	_rect(img, 8, 6, 1, 3, c_emerald)
	_rect(img, 27, 8, 3, 1, c_emerald)
	_rect(img, 28, 7, 1, 3, c_emerald)

	# Lata de atún metálica estilizada
	# Base de la lata
	_rect(img, 9, 17, 18, 12, c_silver)
	_rect(img, 11, 19, 14, 8, c_dark)

	# Tapa levantada
	_rect(img, 11, 12, 14, 4, c_silver)
	_line_h(img, 12, 11, 12, c_white)

	# Emblema de pez / cruz vital en la lata
	_line_h(img, 14, 23, 8, c_emerald)
	_line_v(img, 17, 21, 5, c_emerald)
	img.set_pixel(17, 23, c_white)

	return img

static func _draw_icon_pogo_shield() -> Image:
	var w = 36
	var h = 36
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var c_bg = Color(0.2, 0.8, 1.0, 0.15)
	var c_cyan = Color("#00f0ff")
	var c_silver = Color("#adb5bd")
	var c_dark = Color("#10141e")
	var c_gold = Color("#ffd166")
	var c_white = Color("#ffffff")

	_rect(img, 6, 6, 24, 24, c_bg)

	# Escudo aegis pesado
	_rect(img, 9, 7, 18, 12, c_silver)
	_rect(img, 11, 19, 14, 6, c_silver)
	_rect(img, 14, 25, 8, 4, c_silver)
	_rect(img, 16, 29, 4, 3, c_silver)

	# Interior oscuro blindado
	_rect(img, 11, 9, 14, 9, c_dark)
	_rect(img, 13, 18, 10, 5, c_dark)
	_rect(img, 15, 23, 6, 4, c_dark)

	# Runa rítmica central (Ojo de gato / púa brillante)
	_rect(img, 16, 13, 4, 6, c_cyan)
	_rect(img, 17, 12, 2, 8, c_cyan)
	img.set_pixel(17, 15, c_white)
	img.set_pixel(18, 15, c_white)

	# Remaches dorados en esquinas
	img.set_pixel(10, 8, c_gold)
	img.set_pixel(25, 8, c_gold)
	img.set_pixel(17, 28, c_gold)

	return img

static func _draw_icon_soy_gay() -> Image:
	var w = 36
	var h = 36
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	# Fondo aura circular fucsia / arcoíris
	var c_aura = Color("#ff1493", 0.18)
	_rect(img, 6, 6, 24, 24, c_aura)
	_rect(img, 4, 8, 28, 20, c_aura)
	_rect(img, 8, 4, 20, 28, c_aura)

	var c_pink = Color("#ff1493")
	var c_magenta = Color("#e040fb")
	var c_cyan = Color("#00f0ff")
	var c_yellow = Color("#ffd166")
	var c_white = Color("#ffffff")

	# Flecha curva orbital / teledirigida (arcoiris dinámico)
	for i in range(14):
		var ang = (PI * 0.75) - (float(i) / 13.0) * (PI * 0.85)
		var cx = 17 + int(cos(ang) * 11.0)
		var cy = 19 - int(sin(ang) * 11.0)
		var col = c_pink if i < 4 else (c_magenta if i < 8 else (c_cyan if i < 11 else c_yellow))
		_rect(img, cx - 1, cy - 1, 3, 3, col)

	# Punta de flecha / corazón teledirigido en el extremo superior derecho
	_rect(img, 24, 7, 5, 5, c_white)
	_rect(img, 23, 8, 7, 3, c_pink)
	_rect(img, 25, 6, 3, 7, c_magenta)
	img.set_pixel(28, 6, c_yellow)
	img.set_pixel(29, 5, c_white)

	# Nota musical con destello en el centro de la órbita
	_rect(img, 13, 16, 4, 3, c_pink)
	_line_v(img, 16, 11, 6, c_white)
	_line_h(img, 16, 11, 4, c_cyan)

	return img


# ==============================================================================
# HELPERS DE DIBUJADO DE PÍXELES
# ==============================================================================

static func _rect(img: Image, x: int, y: int, w: int, h: int, col: Color) -> void:
	for ix in range(x, x + w):
		for iy in range(y, y + h):
			if ix >= 0 and ix < img.get_width() and iy >= 0 and iy < img.get_height():
				img.set_pixel(ix, iy, col)

static func _line_h(img: Image, x: int, y: int, len_px: int, col: Color) -> void:
	_rect(img, x, y, len_px, 1, col)

static func _line_v(img: Image, x: int, y: int, len_px: int, col: Color) -> void:
	_rect(img, x, y, 1, len_px, col)

static func _triangle(img: Image, cx: int, top_y: int, width: int, height: int, dark: Color, mid: Color, light: Color) -> void:
	for row in range(height):
		var y = top_y + row
		var half_w = int((float(row) / height) * (width / 2.0))
		for x in range(cx - half_w, cx + half_w + 1):
			if x >= 0 and x < img.get_width() and y >= 0 and y < img.get_height():
				if x < cx - 1:
					img.set_pixel(x, y, dark)
				elif x > cx + 1:
					img.set_pixel(x, y, light)
				else:
					img.set_pixel(x, y, mid)
