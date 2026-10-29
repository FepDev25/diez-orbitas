# Receta ejecutada por Pixelorama-MCP; no es código del juego.
extends RefCounted

const SIZE := Vector2i(64, 32)
const PAD := Vector2i(16, 0)
const CORE := Color("b9edcf")
const FLAME := Color("43bfb0")
const EDGE := Color("267d7b")

func put(img: Image, x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < SIZE.x and y < SIZE.y:
		img.set_pixel(x, y, color)

func plume(img: Image, origin: Vector2i, length: int) -> void:
	# Tres filas en la base y una punta estrecha, siempre detrás de la tobera.
	for distance in range(length):
		var x := origin.x - distance
		var color := CORE if distance < maxi(2, length / 3) else FLAME
		put(img, x, origin.y, color)
		if distance < length - 2:
			put(img, x, origin.y - 1, EDGE)
			put(img, x, origin.y + 1, FLAME if distance < length / 2 else EDGE)

func run(api, image: Image, project, params: Dictionary):
	var part := str(params["part"])
	var action := str(params["action"])
	var index := int(params["index"])
	var img := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	if part == "ship":
		var source := Image.load_from_file(str(params["source"]))
		if source == null or source.get_size() != Vector2i(48, 32):
			return "ERROR: fuente de nave inválida"
		img.blit_rect(source, Rect2i(0, 0, 48, 32), PAD)
	else:
		# Los extremos del impulso intenso enlazan con el primer frame de vuelo.
		var upper := [6, 8, 7, 9] if action == "cruise" else [6, 8, 12, 14, 10, 6]
		var lower := [8, 10, 9, 11] if action == "cruise" else [8, 10, 13, 15, 12, 8]
		if part == "upper":
			plume(img, Vector2i(17, 12), upper[index])
		elif part == "lower":
			plume(img, Vector2i(16, 23), lower[index])
	return img
