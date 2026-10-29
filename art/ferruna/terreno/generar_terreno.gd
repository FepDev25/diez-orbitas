# Receta ejecutada DENTRO de Pixelorama mediante Pixelorama-MCP.
# Dos propuestas nativas; 32 no es un reescalado del atlas de 16.
extends RefCounted

const ROOT = "/home/felipep/Software/games/diez-orbitas/"
const P = {
	"ink": Color("211c1a"), "rock": Color("51493f"),
	"rock_dark": Color("3b3733"), "rock_mid": Color("655b4a"),
	"rock_light": Color("82705a"), "iron_dark": Color("343938"),
	"iron": Color("555b58"), "steel": Color("7c8780"),
	"light": Color("aeb3a1"), "brown": Color("80542e"),
	"bronze": Color("ad7538"), "gold": Color("d5a353"),
	"rust": Color("794936"), "teal_dark": Color("289d94"),
	"teal": Color("47d4be"), "glow": Color("b8f5dc")
}
var img: Image
var s: int
var ox: int
var oy: int
var part: int

func rect(x: int, y: int, w: int, h: int, c: String) -> void:
	var r = Rect2i(x, y, w, h).intersection(Rect2i(0, 0, s, s))
	if r.has_area():
		img.fill_rect(Rect2i(r.position + Vector2i(ox, oy), r.size), P[c])

func dot(x: int, y: int, c: String) -> void:
	rect(x, y, 1, 1, c)

func bolt(x: int, y: int) -> void:
	rect(x, y, 2, 2, "ink")
	dot(x, y, "light")

func rock(id: int) -> void:
	var top = id in [0, 1, 2, 11]
	var left = id in [0, 3, 6, 11]
	var right = id in [2, 5, 7, 11]
	var bottom = id in [6, 7, 8, 11]
	if part == 0:
		rect(0, 0, s, s, "rock")
		# Facetas escalonadas de roca, no ruido suelto ni bloques reescalados.
		for k in range(s / 8):
			var x = 2 + ((k * 9 + id * 3) % (s - 9))
			var y = 5 + ((k * 7 + id * 5) % (s - 10))
			rect(x, y, 6, 3, "rock_mid")
			rect(x + 1, y - 1, 4, 1, "rock_light")
			rect(x - 1, y + 1, 1, 3, "rock_dark")
			rect(x, y + 3, 5, 1, "rock_dark")
			dot(x + 5, y + 2, "rock_dark")
		if id in [9, 10]:
			rect(4, s / 2, s - 8, 2, "rock_mid")
			rect(6, s / 2 + 2, s - 11, 1, "rock_dark")
	elif part == 1:
		if top:
			rect(0, 0, s, 1, "ink")
			rect(0, 1, s, 2, "rock_light")
			rect(0, 3, s, 2, "rock_mid")
			for x in range(4, s - 2, 8):
				rect(x, 3, 3, 1, "rock_light")
		if bottom:
			rect(0, s - 3, s, 2, "rock_dark")
			rect(0, s - 1, s, 1, "ink")
		if left:
			rect(0, 0, 1, s, "ink")
			rect(1, 3 if top else 0, 1, s - (6 if top and bottom else 3 if top or bottom else 0), "rock_mid")
		if right:
			rect(s - 2, 3 if top else 0, 1, s - (3 if top else 0), "rock_dark")
			rect(s - 1, 0, 1, s, "ink")
		# Esquinas interiores: sin hueco; dan continuidad al borde de una concavidad.
		if id >= 12:
			var x = 0 if id in [12, 14] else s - 3
			var y = 0 if id in [12, 13] else s - 3
			rect(x, y, 3, 3, "ink")
			rect(x + (1 if x == 0 else 0), y + (1 if y == 0 else 0), 2, 2, "rock_light")
	elif part == 2 and id == 10:
		# Veta de hierro apagada, no confundible con un coleccionable.
		rect(s / 2, s / 2 + 3, 3, 1, "iron")
		dot(s / 2 + 2, s / 2 + 2, "steel")

func deck(id: int, lift: bool = false) -> void:
	var h = 8 if not lift else 10
	var l = id in [0, 3, 4]
	var r = id in [2, 3, 6]
	if part == 0:
		rect(0, 0, s, h, "ink")
		rect(0, 2, s, h - 3, "iron_dark")
		for x in range(1, s, 4):
			rect(x, 4, 2, 2, "iron")
		if l: rect(0, 1, 3, h - 1, "brown")
		if r: rect(s - 3, 1, 3, h - 1, "brown")
	elif part == 1:
		rect(0, 1, s, 1, "light")
		rect(0, 2, s, 1, "steel")
		rect(0, h - 2, s, 1, "bronze")
		if lift:
			for x in range(0, s, 8):
				rect(x, 4, 4, 2, "brown")
				rect(x, 4, 2, 1, "gold")
	elif part == 2:
		if l: bolt(1, 4)
		if r: bolt(s - 3, 4)

func wall(id: int) -> void:
	var c = id % 3
	var row = id / 3
	if part == 0:
		rect(0, 0, s, s, "iron_dark")
		rect(4, 4, s - 8, s - 8, "iron")
		for y in range(7, s - 4, 5):
			rect(6, y, s - 12, 1, "iron_dark")
	elif part == 1:
		if row == 0:
			rect(0, 0, s, 1, "ink")
			rect(0, 1, s, 2, "brown")
			rect(0, 1, s, 1, "bronze")
		if row == 2:
			rect(0, s - 3, s, 2, "brown")
			rect(0, s - 1, s, 1, "ink")
		if c == 0:
			rect(0, 0, 1, s, "ink")
			rect(1, 0, 2, s, "brown")
			rect(1, 0, 1, s, "bronze")
		if c == 2:
			rect(s - 3, 0, 2, s, "brown")
			rect(s - 1, 0, 1, s, "ink")
	elif part == 2:
		if c == 0: bolt(1, s / 2)
		if c == 2: bolt(s - 3, s / 2)
		if row == 0: bolt(s / 2, 1)

func beam(id: int) -> void:
	var m = s / 2
	if id in [0, 2, 3]:
		if part == 0: rect(m - 3, 0, 6, s, "ink")
		if part == 1:
			rect(m - 2, 0, 4, s, "brown")
			rect(m - 2, 0, 1, s, "bronze")
			rect(m + 1, 0, 1, s, "rust")
	if id in [1, 2]:
		if part == 0: rect(0, m - 3, s, 6, "ink")
		if part == 1:
			rect(0, m - 2, s, 4, "brown")
			rect(0, m - 2, s, 1, "bronze")
	if id == 3:
		if part == 0: rect(2, s - 5, s - 4, 5, "ink")
		if part == 1:
			rect(3, s - 4, s - 6, 3, "iron")
			rect(3, s - 4, s - 6, 1, "steel")
	if id in [4, 5]:
		for y in range(s):
			var x = y if id == 4 else s - y - 1
			if part == 0: rect(x - 2, y, 5, 1, "ink")
			if part == 1:
				rect(x - 1, y, 3, 1, "brown")
				dot(x - 1, y, "bronze")
	if id == 6:
		if part == 0:
			rect(0, 0, 5, s, "ink")
			rect(0, 0, s, 5, "ink")
		if part == 1:
			rect(1, 1, 3, s - 1, "brown")
			rect(1, 1, s - 1, 3, "bronze")
	if part == 2 and id in [0, 1, 2, 6]: bolt(m - 1, m - 1)

func rail(id: int) -> void:
	# Perfil lateral: una línea de rodadura, no dos raíles en perspectiva cenital.
	if part == 0:
		rect(0, 3, s, 7, "ink")
		rect(0, 5, s, 3, "iron")
		for x in range(3, s, 8):
			rect(x, 10, 5, 4, "ink")
			rect(x + 1, 10, 3, 3, "brown")
		if id in [3, 4]:
			var x = 2 if id == 3 else s - 6
			rect(x, 0, 4, 12, "ink")
			rect(x + 1, 1, 2, 9, "rust")
	elif part == 1:
		rect(0, 4, s, 1, "light")
		rect(0, 8, s, 1, "steel")
		if id in [0, 2]:
			var x = 0 if id == 0 else s - 2
			rect(x, 3, 2, 7, "iron_dark")
		if id == 5:
			for x in range(0, s, 4): rect(x, 11, 2, 2, "bronze")
	elif part == 2:
		for x in range(3, s, 8): dot(x + 1, 9, "gold")
		if id in [6, 7]:
			var x = s / 2
			rect(x, 0, 2, 10, "bronze")
			rect(x - 3 if id == 6 else x + 1, 0, 4, 2, "steel")

func lift_piece(id: int) -> void:
	var m = s / 2
	if id < 3:
		deck(id, true)
	elif id in [3, 4, 5, 6]:
		var x = 2 if id in [3, 5] else s - 7
		if part == 0: rect(x, 0, 5, s, "ink")
		if part == 1:
			rect(x + 1, 0, 3, s, "iron")
			rect(x + 1, 0, 1, s, "steel")
		if id >= 5 and part == 2:
			rect(x - 2, m - 4, 9, 8, "ink")
			rect(x - 1, m - 3, 7, 6, "brown")
			bolt(x + 1, m - 1)
	elif id == 7:
		if part == 0: rect(m - 1, 0, 3, s, "ink")
		if part == 1:
			rect(m, 0, 1, s, "steel")
			for y in range(0, s, 4): dot(m + 1, y, "iron")

func machine(id: int) -> void:
	var m = s / 2
	if id < 3:
		deck(id, true)
		if part == 0: rect(0, 10, s, s - 10, "iron_dark")
		if part == 1:
			rect(0, s - 2, s, 1, "bronze")
			for x in range(3, s - 2, 6): rect(x, 11, 2, s - 14, "iron")
	elif id == 3: # Motor
		if part == 0:
			rect(1, 4, s - 2, s - 5, "ink")
			rect(3, 5, s - 6, s - 7, "iron")
		if part == 1:
			rect(3, 5, s - 6, 1, "steel")
			for x in range(5, s - 4, 4): rect(x, 7, 1, s - 11, "iron_dark")
		if part == 2:
			rect(2, 1, 5, 5, "ink")
			rect(3, 2, 3, 3, "bronze")
	elif id == 4: # Polea octogonal
		for y in range(1, s - 1):
			var cut = maxi(1, maxi(s / 4 - y + 1, y - (3 * s / 4) + 2))
			if part == 0: rect(cut, y, s - cut * 2, 1, "ink")
			if part == 1 and y > 2 and y < s - 3:
				rect(cut + 2, y, s - cut * 2 - 4, 1, "bronze" if y < m else "brown")
		if part == 1: rect(s / 4 + 1, s / 4 + 1, s / 2 - 2, s / 2 - 2, "iron_dark")
		if part == 2:
			rect(m - 1, 4, 2, s - 8, "iron")
			rect(4, m - 1, s - 8, 2, "iron")
			bolt(m - 1, m - 1)
	elif id == 5: # Contrapeso
		if part == 0: rect(3, 0, s - 6, s, "ink")
		if part == 1:
			rect(4, 0, s - 8, s, "iron")
			for y in range(3, s, 5): rect(4, y, s - 8, 2, "iron_dark")
		if part == 2: rect(5, 0, 1, s, "steel")
	elif id == 6: # Banda amarilla, sin símbolos de franquicias
		if part == 0: rect(0, 0, s, s, "ink")
		if part == 1:
			for y in range(1, s - 1):
				for x in range(1, s - 1):
					if (x + y) % 8 < 4: dot(x, y, "brown")
		if part == 2: rect(0, 0, s, 1, "bronze")
	else:
		if part == 0: rect(0, 0, s, s, "ink")
		if part == 1:
			rect(1, 1, s - 2, s - 2, "iron")
			rect(2, 2, s - 4, 1, "steel")
		if part == 2:
			bolt(3, 3)
			bolt(s - 5, s - 5)

func atlas(params: Dictionary) -> Image:
	s = int(params["size"])
	part = int(params["part"])
	img = Image.create(s * 8, s * 8, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	for id in range(64):
		ox = (id % 8) * s
		oy = (id / 8) * s
		if id < 16: rock(id)
		elif id < 24:
			if id == 23:
				deck(1)
				if part == 0:
					for x in range(1, s, 4): rect(x, 8, 1, s - 8, "iron_dark")
			elif id >= 20:
				# Soportes inferiores: geometría desplazada, no otra superficie pisable.
				beam(4 if id == 20 else 5 if id == 22 else 0)
			else: deck(id - 16)
		elif id < 33: wall(id - 24)
		elif id < 40: beam(id - 33)
		elif id < 48: rail(id - 40)
		elif id < 56: lift_piece(id - 48)
		else: machine(id - 56)
	return img

func blit_tile(sheet: Image, id: int, x: int, y: int) -> void:
	img.blend_rect(sheet, Rect2i((id % 8) * s, (id / 8) * s, s, s), Vector2i(x, y))

func sample(params: Dictionary) -> Image:
	s = int(params["size"])
	var sheet = Image.load_from_file(ROOT + "art/ferruna/terreno/exports/ferruna_" + str(s) + ".png")
	img = Image.create(320, 180, false, Image.FORMAT_RGBA8)
	img.fill(Color("202729"))
	var depot = bool(params.get("depot", false))
	# Fondo neutro de prueba: NO es el fondo artístico de mina pendiente.
	img.fill_rect(Rect2i(0, 0, 320, 12), Color("171e20"))
	var ground_y = 144
	for x in range(0, 320, s):
		blit_tile(sheet, 1, x, ground_y)
		blit_tile(sheet, 4, x, ground_y + s)
		if s == 16: blit_tile(sheet, 9, x, ground_y + 32)
	# Pared 3x3, limitada a la zona derecha; mismo tipo de piezas en ambas rejillas.
	for y in range(3):
		for x in range(3): blit_tile(sheet, 24 + y * 3 + x, 320 - 3 * s + x * s, ground_y - 3 * s + y * s)
	# Pasarela de 96px aprox.; altura y separación cuantizadas según la propuesta.
	var py = ground_y - 3 * s
	var count = 6 if s == 16 else 3
	for x in range(count):
		blit_tile(sheet, 16 if x == 0 else 18 if x == count - 1 else 17, 112 + x * s, py)
	for y in range(py + 8, ground_y, s):
		for x in [112, 112 + (count - 1) * s]:
			img.blend_rect(sheet, Rect2i(s, 4 * s, s, mini(s, ground_y - y)), Vector2i(x, y))
	# Ascensor con guías, cable y tres módulos de cubierta.
	var ey = ground_y - s
	for y in range(16, ground_y, s):
		blit_tile(sheet, 51, 16, y)
		blit_tile(sheet, 52, 16 + 2 * s, y)
		if y < ey: blit_tile(sheet, 55, 16 + s, y)
	for x in range(3): blit_tile(sheet, 48 + x, 16 + x * s, ey)
	blit_tile(sheet, 60, 16 + s, 16)
	if depot:
		for x in range(0, 320, s): blit_tile(sheet, 41, x, ground_y - 4)
		blit_tile(sheet, 44, 320 - s, ground_y - 4)
		blit_tile(sheet, 43, 0, ground_y - 4)
	# Sprites canónicos, SIN reescalar. Dibujo a modo de regla de escala, no gameplay.
	for entry in [["art/nico/v2/nico_static_v2.png", 88, ground_y - 48],
		["art/ferruna/guardia.png", 220, ground_y - 40],
		["art/ferruna/automata_carga.png", 264, ground_y - 32],
		["art/ferruna/objetos/frames/ferruna_panel_inactivo.png", 192, ground_y - 24]]:
		var sprite = Image.load_from_file(ROOT + entry[0])
		if sprite and not sprite.is_empty(): img.blend_rect(sprite, Rect2i(Vector2i.ZERO, sprite.get_size()), Vector2i(entry[1], entry[2]))
	return img

func run(_api, _image: Image, _project, params: Dictionary):
	if params.get("mode", "atlas") == "sample": return sample(params)
	return atlas(params)
