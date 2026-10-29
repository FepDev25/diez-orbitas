# Arte original ejecutado dentro de Pixelorama por MCP; no lógica de gameplay.
extends RefCounted

const ROOT = "/home/felipep/Software/games/diez-orbitas/"
const W = 640
const H = 180
const LAYERS = ["Atmosfera", "Caverna lejana", "Industria intermedia", "Cristales y luz", "Marco opcional"]
const FILES = ["atmosfera", "caverna", "industria", "cristales", "marco"]
var img: Image
var p: Dictionary
var variant: String

func rect(x: int, y: int, w: int, h: int, color: String) -> void:
	# Dibujo periódico horizontal; las formas que cruzan el borde continúan al otro lado.
	if h <= 0 or w <= 0: return
	for shift in [-W, 0, W]:
		var r = Rect2i(x + shift, y, w, h).intersection(Rect2i(0, 0, W, H))
		if r.has_area(): img.fill_rect(r, p[color])

func poly(points: Array, color: String) -> void:
	# Rasterización scanline sin suavizado; deja grupos y contornos de un píxel.
	var ymin = H
	var ymax = 0
	for point in points:
		ymin = mini(ymin, point[1])
		ymax = maxi(ymax, point[1])
	for y in range(maxi(0, ymin), mini(H, ymax)):
		var hits: Array[float] = []
		for k in range(points.size()):
			var a = Vector2(points[k][0], points[k][1])
			var b = Vector2(points[(k + 1) % points.size()][0], points[(k + 1) % points.size()][1])
			if (a.y <= y and b.y > y) or (b.y <= y and a.y > y):
				hits.append(a.x + (float(y) - a.y) / (b.y - a.y) * (b.x - a.x))
		hits.sort()
		for k in range(0, hits.size() - 1, 2):
			var x = ceili(hits[k])
			rect(x, y, ceili(hits[k + 1]) - x, 1, color)

func line(x0: int, y0: int, x1: int, y1: int, color: String) -> void:
	var n = maxi(absi(x1 - x0), absi(y1 - y0))
	for k in range(n + 1):
		var t = float(k) / maxf(1, n)
		rect(roundi(lerpf(x0, x1, t)), roundi(lerpf(y0, y1, t)), 1, 1, color)

func palettes() -> void:
	if variant == "mineral":
		p = {"void": Color("131f25"), "air": Color("19292e"), "haze": Color("203338"),
			"far": Color("263c3e"), "far_face": Color("2d4646"), "far_edge": Color("34504d"),
			"iron_dark": Color("1c2b2e"), "iron": Color("2d3b3b"), "iron_edge": Color("3b4b48"),
			"bronze": Color("554c39"), "bolt": Color("696045"),
			"halo0": Color("203b3d"), "halo1": Color("294c4a"), "halo2": Color("36625a"),
			"crystal_dark": Color("31574f"), "crystal": Color("4c8274"), "crystal_edge": Color("78a18a"),
			"near": Color("11191d"), "near_edge": Color("1b2729")}
	else:
		p = {"void": Color("211f20"), "air": Color("29282a"), "haze": Color("313333"),
			"far": Color("3b3c39"), "far_face": Color("46473e"), "far_edge": Color("515041"),
			"iron_dark": Color("252a2b"), "iron": Color("353d3d"), "iron_edge": Color("48504a"),
			"bronze": Color("665438"), "bolt": Color("80704b"),
			"halo0": Color("303c38"), "halo1": Color("3a5046"), "halo2": Color("4c6853"),
			"crystal_dark": Color("3e6150"), "crystal": Color("658b67"), "crystal_edge": Color("a2ac7c"),
			"near": Color("191b1d"), "near_edge": Color("292c2b")}
	# Bandas translúcidas discretas: no borran la arquitectura bajo el halo.
	p["halo0"] = Color("4a9c8514")
	p["halo1"] = Color("5ba78b28")
	p["halo2"] = Color("74b49b46")

func atmosphere() -> void:
	img.fill(p["void"])
	rect(0, 24, W, 38, "air")
	rect(0, 62, W, 68, "haze")
	rect(0, 130, W, 34, "air")
	# Transiciones irregulares por grupos, sin gradientes suaves ni ruido aleatorio.
	for x in range(0, W, 32):
		rect(x, 59 + (x / 32 % 3), 16, 3, "haze")
		rect(x + 8, 128, 12, 2, "air")

func cavern() -> void:
	# Bóveda continua: roca maciza arriba, abismo y agujas detrás del plano jugable.
	poly([[0, 0], [640, 0], [640, 22], [601, 27], [582, 40], [550, 35], [521, 61], [500, 40], [466, 34], [438, 19], [404, 26], [380, 48], [354, 30], [320, 22], [283, 36], [254, 66], [237, 43], [203, 37], [170, 19], [140, 26], [118, 47], [90, 29], [56, 35], [27, 24], [0, 22]], "far")
	poly([[0, 162], [30, 150], [64, 160], [83, 132], [100, 148], [134, 137], [162, 155], [188, 148], [215, 162], [246, 139], [274, 148], [306, 160], [342, 146], [369, 159], [400, 136], [424, 151], [460, 142], [490, 161], [520, 150], [553, 155], [583, 134], [602, 150], [640, 162], [640, 180], [0, 180]], "far")
	for spec in [[12, 26, 116, 36], [278, 28, 126, 26], [472, 34, 112, 38]]:
		var x: int = spec[0]
		var y: int = spec[1]
		var end: int = spec[2]
		var w: int = spec[3]
		poly([[x, y], [x + w, y - 8], [x + w - 8, y + 38], [x + w + 4, end], [x + w - 5, 180], [x - 2, 180], [x + 5, end - 12]], "far")
		poly([[x + 4, y + 8], [x + w / 2, y + 3], [x + w / 2 - 4, end - 15], [x + 5, end + 18]], "far_face")
		line(x + 4, y + 8, x + 9, end - 16, "far_edge")
		line(x + 9, end - 16, x + 3, end + 15, "far_edge")
	# Facetas de techo con fracturas grandes y tranquilas, no texturizado de primer plano.
	for x in [48, 176, 330, 412, 566]:
		poly([[x, 8], [x + 35, 15], [x + 22, 25], [x + 10, 21]], "far_face")
		line(x + 1, 8, x + 28, 14, "far_edge")
	if variant == "industrial":
		# Silueta de galerías excavadas; no ciudad a cielo abierto.
		for x in [72, 360, 548]:
			poly([[x, 88], [x + 7, 68], [x + 31, 57], [x + 58, 70], [x + 64, 88], [x + 64, 154], [x, 154]], "far_face")
			poly([[x + 6, 90], [x + 13, 74], [x + 31, 65], [x + 51, 77], [x + 57, 92], [x + 57, 154], [x + 6, 154]], "air")

func girder(x: int, top: int, bottom: int, width: int = 7) -> void:
	rect(x, top, width, bottom - top, "iron_dark")
	rect(x + 1, top, 1, bottom - top, "iron_edge")
	rect(x + width - 2, top, 1, bottom - top, "bronze")
	for y in range(top + 8, bottom - 1, 22):
		rect(x, y, width, 3, "iron")
		rect(x + 2, y, 1, 1, "bolt")

func bridge(x: int, y: int, width: int) -> void:
	rect(x, y, width, 3, "iron_dark")
	rect(x, y, width, 1, "iron_edge")
	rect(x, y + 5, width, 2, "iron_dark")
	for xx in range(x + 2, x + width - 1, 12):
		line(xx, y + 2, xx + 8, y + 5, "iron")
		rect(xx, y - 7, 1, 7, "iron")
	rect(x, y - 7, width, 1, "iron")

func industry() -> void:
	if variant == "mineral":
		bridge(30, 83, 192)
		bridge(348, 101, 188)
		for x in [53, 205, 373, 525]: girder(x, 83 if x < 300 else 101, 180, 5)
		# Conducción lejana y tornos, pocos detalles para no competir con Nico.
		rect(222, 43, 4, 103, "iron_dark")
		rect(223, 43, 1, 103, "iron_edge")
		rect(222, 42, 53, 4, "iron_dark")
		rect(223, 42, 52, 1, "bronze")
		rect(442, 24, 3, 75, "iron_dark")
		rect(443, 24, 1, 75, "iron_edge")
	else:
		# Dos grandes pórticos de fundición, con refuerzos y tuberías en segundo plano.
		for x in [18, 326]:
			girder(x, 33, 180, 13)
			girder(x + 234, 33, 180, 13)
			rect(x, 30, 247, 10, "iron_dark")
			rect(x, 30, 247, 1, "bronze")
			rect(x, 34, 247, 1, "iron_edge")
			for xx in range(x + 18, x + 232, 24):
				line(xx, 35, xx + 12, 39, "iron")
			line(x + 11, 67, x + 49, 40, "iron_dark")
			line(x + 12, 68, x + 50, 41, "bronze")
			line(x + 235, 68, x + 196, 40, "iron_dark")
			line(x + 234, 69, x + 195, 41, "bronze")
			bridge(x + 11, 87, 223)
		for x in [145, 453]:
			rect(x, 42, 13, 116, "iron_dark")
			rect(x + 2, 42, 2, 116, "iron_edge")
			rect(x + 10, 42, 1, 116, "iron")
			for y in [55, 107, 151]:
				rect(x - 2, y, 17, 4, "iron")
				rect(x - 1, y, 15, 1, "bronze")
		# Tolvas y ventiladores: masas apagadas, no plataformas jugables.
		for x in [188, 496]:
			poly([[x, 110], [x + 36, 110], [x + 29, 140], [x + 8, 140]], "iron_dark")
			rect(x + 3, 110, 30, 1, "iron_edge")
			for xx in range(x + 9, x + 29, 5): rect(xx, 115, 1, 15, "iron")

func halo(x: int, y: int, r: int, color: String) -> void:
	# Halo octogonal por bandas de alfa; sin blur ni antialias. No es una luz del motor.
	poly([[x - r / 2, y - r], [x + r / 2, y - r], [x + r, y - r / 2], [x + r, y + r / 2], [x + r / 2, y + r], [x - r / 2, y + r], [x - r, y + r / 2], [x - r, y - r / 2]], color)

func crystal(x: int, y: int, height: int, lean: int) -> void:
	poly([[x, y], [x + lean - 3, y - height + 3], [x + lean, y - height], [x + lean + 4, y - height + 4], [x + 5, y]], "crystal_dark")
	poly([[x + 1, y - 1], [x + lean - 1, y - height + 2], [x + lean + 1, y - height + 1], [x + 2, y - 1]], "crystal")
	line(x + lean - 1, y - height + 3, x + lean, y - height + 1, "crystal_edge")

func crystals() -> void:
	# A nace en caras de roca; B cuelga de cables. Luces fuera de la franja de cabezas.
	var specs = [[33, 76, 14], [291, 84, 12], [488, 86, 12], [164, 18, 10]] if variant == "mineral" else [[69, 62, 10], [292, 71, 11], [379, 62, 10], [602, 84, 11]]
	for spec in specs:
		var x: int = spec[0]
		var y: int = spec[1]
		var h: int = spec[2]
		if variant == "industrial":
			rect(x + 1, 30, 1, y - h - 34, "iron_edge")
		halo(x + 2, y - h / 2, 22, "halo0")
		halo(x + 2, y - h / 2, 14, "halo1")
		halo(x + 2, y - h / 2, 8, "halo2")
		if variant == "mineral":
			crystal(x - 4, y + 2, h - 5, -3)
			crystal(x, y, h, 1)
			crystal(x + 5, y + 1, h - 3, 4)
			poly([[x - 8, y + 2], [x + 14, y + 2], [x + 9, y + 7], [x - 6, y + 6]], "far")
		else:
			rect(x - 5, y - h - 3, 13, h + 8, "iron_dark")
			rect(x - 4, y - h - 2, 11, 2, "bronze")
			crystal(x - 1, y, h, 0)
			rect(x - 4, y + 1, 11, 2, "bronze")
			rect(x - 6, y - h - 4, 2, h + 10, "iron")
			rect(x + 8, y - h - 4, 2, h + 10, "iron")

func frame() -> void:
	# Solo techo y borde inferior: región de juego y144 permanece completamente libre.
	poly([[0, 0], [640, 0], [640, 7], [608, 6], [591, 12], [568, 8], [545, 15], [527, 8], [496, 5], [468, 10], [435, 6], [404, 11], [386, 6], [354, 9], [320, 5], [289, 12], [265, 8], [242, 15], [225, 9], [192, 5], [164, 11], [132, 7], [108, 13], [79, 6], [52, 9], [23, 5], [0, 7]], "near")
	line(67, 4, 86, 8, "near_edge")
	line(383, 3, 402, 7, "near_edge")
	# El borde bajo no tapa ni el suelo superficial ni los pies; es desactivable.
	poly([[0, 177], [18, 176], [37, 179], [61, 174], [85, 179], [120, 176], [150, 178], [180, 175], [211, 179], [248, 177], [280, 174], [320, 178], [356, 176], [390, 179], [421, 174], [460, 178], [491, 176], [528, 179], [561, 175], [600, 178], [640, 177], [640, 180], [0, 180]], "near")

func layer_image(index: int) -> Image:
	img = Image.create(W, H, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	match index:
		0: atmosphere()
		1: cavern()
		2: industry()
		3: crystals()
		4: frame()
	# Una columna plana en el empalme elimina oscilaciones de 1px por rasterización.
	for y in range(H): img.set_pixel(W - 1, y, img.get_pixel(0, y))
	return img

func crop_periodic(source: Image, offset: int) -> Image:
	var out = Image.create(320, 180, false, Image.FORMAT_RGBA8)
	for x in range(320):
		out.blit_rect(source, Rect2i(posmod(x + offset, W), 0, 1, H), Vector2i(x, 0))
	return out

func preview(params: Dictionary) -> Image:
	var base = str(params.get("root", ROOT))
	var offset = int(params.get("offset", 0))
	var foreground = bool(params.get("foreground", true))
	img = Image.create(320, 180, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	if bool(params.get("background", true)):
		for index in range(4):
			var source = Image.load_from_file(base + "art/ferruna/fondos/exports/" + variant + "_" + FILES[index] + ".png")
			img.blend_rect(crop_periodic(source, offset), Rect2i(0, 0, 320, 180), Vector2i.ZERO)
	if bool(params.get("terrain", true)):
		var sheet = Image.load_from_file(base + "art/ferruna/terreno/exports/ferruna_16.png")
		for x in range(20):
			tile(sheet, 1, x * 16, 144)
			tile(sheet, 4 if x % 2 == 0 else 9, x * 16, 160)
			tile(sheet, 10, x * 16, 176)
		for x in range(8, 13): tile(sheet, 16 if x == 8 else 18 if x == 12 else 17, x * 16, 96)
		for x in [8, 12]:
			for y in range(104, 144, 16):
				img.blend_rect(sheet, Rect2i(16, 64, 16, mini(16, 144 - y)), Vector2i(x * 16, y))
		for y in range(3):
			for x in range(3): tile(sheet, 24 + y * 3 + x, 256 + x * 16, 96 + y * 16)
		for y in range(32, 144, 16):
			tile(sheet, 51, 16, y)
			tile(sheet, 52, 48, y)
			if y < 112: tile(sheet, 55, 32, y)
		for x in range(3): tile(sheet, 48 + x, 16 + x * 16, 112)
		tile(sheet, 60, 32, 32)
		for spec in [["art/nico/v2/nico_static_v2.png", 80, 96], ["art/ferruna/guardia.png", 216, 104], ["art/ferruna/automata_carga.png", 268, 113], ["art/ferruna/objetos/frames/ferruna_panel_inactivo.png", 192, 120]]:
			var source = Image.load_from_file(base + spec[0])
			img.blend_rect(source, Rect2i(Vector2i.ZERO, source.get_size()), Vector2i(spec[1], spec[2]))
	if foreground:
		var source = Image.load_from_file(base + "art/ferruna/fondos/exports/" + variant + "_marco.png")
		img.blend_rect(crop_periodic(source, offset), Rect2i(0, 0, 320, 180), Vector2i.ZERO)
	return img

func tile(sheet: Image, id: int, x: int, y: int) -> void:
	img.blend_rect(sheet, Rect2i((id % 8) * 16, (id / 8) * 16, 16, 16), Vector2i(x, y))

func run(api, _image: Image, _project, params: Dictionary):
	variant = str(params.get("variant", "mineral"))
	palettes()
	match str(params.get("mode", "layer")):
		"layer": return layer_image(int(params["part"]))
		"preview": return preview(params)
		"export_layers":
			var paths = []
			for index in range(5):
				var source = api.get_layer_image(LAYERS[index])
				var path = str(params["path"]) + variant + "_" + FILES[index] + ".png"
				var error = source.save_png(path)
				if error != OK: return {"error": error, "path": path}
				paths.append(path)
			return {"exported": paths}
	return {"error": "Modo desconocido"}
