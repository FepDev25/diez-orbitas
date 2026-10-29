# Receta de Pixelorama-MCP para propuestas visuales de Ferruna; no es lógica de juego.
extends RefCounted

const P = {
	"outline": Color("211c1a"), "dark": Color("343938"), "iron": Color("555b58"),
	"steel": Color("7c8780"), "light": Color("aeb3a1"), "brown": Color("80542e"),
	"bronze": Color("ad7538"), "gold": Color("d5a353"), "cream": Color("f0c878"),
	"teal_dark": Color("289d94"), "teal": Color("47d4be"), "glow": Color("b8f5dc"),
	"off": Color("6b716b"), "red": Color("bf6548"), "rust": Color("794936"),
}
var img: Image

func box(x: int, y: int, w: int, h: int, color: String) -> void:
	img.fill_rect(Rect2i(x, y, w, h), P[color])

func core(x: int, y: int) -> void:
	# Cartucho industrial, no el cristal ornamental de Fase 0.
	box(x + 3, y, 10, 2, "outline")
	box(x + 1, y + 2, 14, 18, "outline")
	box(x + 3, y + 20, 10, 3, "outline")
	box(x + 3, y + 2, 10, 3, "bronze")
	box(x + 2, y + 5, 12, 14, "iron")
	box(x + 4, y + 6, 8, 12, "teal_dark")
	box(x + 5, y + 7, 6, 9, "teal")
	box(x + 5, y + 7, 3, 2, "glow")
	box(x + 10, y + 11, 1, 5, "glow")
	box(x + 3, y + 19, 10, 2, "bronze")
	box(x + 5, y + 21, 6, 1, "gold")

func shell(w: int, h: int) -> void:
	box(0, 0, w, h, "outline")
	box(1, 1, w - 2, h - 2, "iron")
	box(2, 2, w - 4, 1, "light")
	box(2, h - 3, w - 4, 1, "dark")

func rivet(x: int, y: int) -> void:
	box(x, y, 1, 1, "cream")

func run(api, image: Image, project, params: Dictionary):
	var kind := str(params["kind"])
	var layer := str(params["layer"])
	var state := int(params.get("state", 0))
	var size := Vector2i(int(params["width"]), int(params["height"]))
	img = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	match kind:
		"nucleo":
			if layer == "estructura":
				core(0, 0)
			elif layer == "detalle":
				box(2, 9, 1, 6, "gold")
				box(13, 9, 1, 6, "brown")
		"cargamento":
			if layer == "estructura":
				box(2, 20, 44, 7, "outline")
				box(4, 21, 40, 4, "brown")
				box(6, 25, 36, 1, "gold")
			elif layer == "cuerpo":
				core(5, 1)
				core(27, 1)
			elif layer == "detalle":
				box(22, 4, 4, 17, "outline")
				box(23, 6, 2, 13, "steel")
				rivet(7, 23)
				rivet(40, 23)
		"compuerta":
			if layer == "estructura":
				box(1, 0, 46, 64, "outline")
				box(4, 3, 40, 58, "dark")
				if state == 1:
					# Hueco transparente entre los marcos; el nivel dibuja el fondo.
					img.fill_rect(Rect2i(8, 8, 32, 51), Color.TRANSPARENT)
				box(3, 1, 42, 6, "iron")
				box(3, 7, 5, 53, "bronze")
				box(40, 7, 5, 53, "bronze")
				box(2, 60, 44, 3, "iron")
			elif layer == "cuerpo" and state == 0:
				box(9, 9, 30, 50, "iron")
				box(10, 10, 28, 1, "steel")
				box(23, 10, 2, 48, "outline")
				box(13, 13, 7, 2, "steel")
				box(28, 13, 7, 2, "steel")
				box(19, 30, 2, 8, "gold")
				box(27, 30, 2, 8, "gold")
			elif layer == "detalle":
				box(8, 3, 32, 2, "bronze")
				box(20, 2, 8, 3, "outline")
				box(22, 3, 4, 1, "teal" if state == 1 else "red")
				for y in [12, 28, 44, 57]:
					rivet(5, y)
					rivet(42, y)
		"panel", "acceso":
			if layer == "estructura":
				box(1, 1, 14, 22, "outline")
				box(2, 2, 12, 20, "bronze")
				box(3, 3, 10, 18, "iron")
			elif layer == "cuerpo":
				box(4, 4, 8, 7, "outline")
				box(5, 5, 6, 5, "teal_dark" if state == 1 else "dark")
				if state == 1:
					box(6, 6, 4, 2, "teal")
					box(7, 8, 2, 1, "glow")
				else:
					box(6, 7, 4, 1, "red")
				box(5, 14, 6, 4, "outline")
				box(6, 15, 4, 2, "gold" if state == 1 else "off")
			elif layer == "detalle":
				rivet(3, 4)
				rivet(12, 4)
				box(4, 19, 8, 1, "steel")
				if kind == "acceso":
					# Flechas de plataforma, sin prescribir el control.
					box(7, 12, 2, 1, "cream")
					box(6, 13, 4, 1, "cream")
		"ascensor":
			if layer == "estructura":
				box(0, 2, 64, 14, "outline")
				box(2, 4, 60, 10, "iron")
				box(4, 14, 8, 3, "outline")
				box(52, 14, 8, 3, "outline")
			elif layer == "cuerpo":
				box(2, 3, 60, 3, "bronze")
				box(4, 4, 56, 1, "gold")
				box(5, 8, 54, 3, "dark")
				for x in [8, 20, 32, 44, 56]:
					box(x, 9, 3, 1, "gold")
			elif layer == "detalle":
				for x in [4, 16, 28, 40, 52, 59]:
					rivet(x, 6)
		"caja":
			if layer == "estructura":
				shell(24, 24)
			elif layer == "cuerpo":
				box(4, 4, 16, 16, "brown")
				box(5, 5, 14, 14, "bronze")
				box(10, 5, 3, 14, "brown")
				box(5, 10, 14, 3, "brown")
				box(11, 11, 1, 1, "gold")
			elif layer == "detalle":
				for p in [Vector2i(2,2), Vector2i(21,2), Vector2i(2,21), Vector2i(21,21)]:
					rivet(p.x, p.y)
		"tuberia":
			if layer == "estructura":
				box(0, 3, 48, 10, "outline")
				box(0, 5, 48, 6, "iron")
				box(0, 5, 48, 1, "light")
				box(0, 10, 48, 1, "dark")
			elif layer == "cuerpo":
				for x in [5, 22, 39]:
					box(x, 2, 4, 12, "outline")
					box(x + 1, 3, 2, 10, "bronze")
			elif layer == "detalle":
				for x in [6, 23, 40]:
					rivet(x, 5)
		"tuberia_codo", "tuberia_t":
			if layer == "estructura":
				# Extremos con el mismo perfil de 10 px que el tramo horizontal.
				box(0, 3, 16 if kind == "tuberia_t" else 13, 10, "outline")
				box(3, 3, 10, 13, "outline")
				box(0, 5, 13 if kind == "tuberia_codo" else 16, 6, "iron")
				box(5, 5, 6, 11, "iron")
				box(0, 5, 5, 1, "light")
				box(0, 10, 5, 1, "dark")
				box(5, 5, 1, 11, "light")
				if kind == "tuberia_t":
					box(11, 5, 5, 1, "light")
					box(11, 10, 5, 1, "dark")
			elif layer == "cuerpo":
				box(2, 2, 4, 12, "outline")
				box(3, 3, 2, 10, "bronze")
				box(2, 11, 12, 4, "outline")
				box(3, 12, 10, 2, "bronze")
			elif layer == "detalle":
				rivet(3, 5)
				rivet(6, 12)
		"lampara":
			if layer == "estructura":
				box(6, 0, 4, 3, "outline")
				box(2, 3, 12, 16, "outline")
				box(4, 19, 8, 4, "outline")
				box(4, 5, 8, 12, "bronze")
			elif layer == "cuerpo":
				box(5, 6, 6, 10, "teal_dark")
				box(6, 7, 4, 8, "teal")
				box(6, 7, 2, 2, "glow")
				box(4, 17, 8, 2, "brown")
			elif layer == "detalle":
				box(3, 8, 1, 7, "gold")
				box(12, 8, 1, 7, "brown")
				box(5, 20, 6, 1, "gold")
		"senal":
			if layer == "estructura":
				box(1, 1, 14, 18, "outline")
				box(2, 2, 12, 16, "bronze")
				box(3, 3, 10, 14, "dark")
			elif layer == "cuerpo":
				box(7, 5, 2, 1, "cream")
				box(6, 6, 4, 1, "cream")
				box(5, 7, 6, 1, "cream")
				box(4, 8, 8, 5, "cream")
				box(7, 8, 2, 3, "outline")
				box(7, 12, 2, 1, "outline")
			elif layer == "detalle":
				rivet(3, 4)
				rivet(12, 4)
				box(5, 15, 6, 1, "steel")
		"indicador":
			if layer == "estructura":
				box(4, 0, 4, 1, "outline")
				box(2, 1, 8, 1, "outline")
				box(1, 2, 10, 7, "outline")
				box(2, 9, 8, 1, "outline")
				box(4, 10, 4, 1, "outline")
			elif layer == "cuerpo":
				box(3, 2, 6, 7, "cream")
				box(2, 3, 8, 5, "cream")
				# Tres puntos, no una cruz de salud ni una tecla aún no elegida.
				box(3, 5, 1, 1, "dark")
				box(5, 5, 1, 1, "dark")
				box(7, 5, 1, 1, "dark")
	return img
