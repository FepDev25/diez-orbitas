# Receta Pixelorama para propuestas visuales; no implementa gameplay.
extends RefCounted

var original: Image
var result: Image
var dark := Color("1a1210")

func pixel(x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < result.get_width() and y < result.get_height():
		result.set_pixel(x, y, color)

func box(x: int, y: int, width: int, height: int, color: Color) -> void:
	for yy in range(y, y + height):
		for xx in range(x, x + width):
			pixel(xx, yy, color)

func brakk(mode: String, index: int) -> void:
	result = original.duplicate() as Image
	if mode == "talk":
		# Boca sobre la barba; el pequeño gesto del núcleo acompaña al diálogo.
		if index == 1 or index == 3:
			box(15, 16, 3, 1, Color("6e3618"))
			box(16, 17, 2, 1, Color("c08358"))
		elif index == 2:
			box(15, 16, 4, 2, dark)
			box(16, 17, 2, 1, Color("d07a44"))
	elif mode == "capture" and index > 0:
		# Brakk suelta el núcleo y levanta una mano libre: no representa violencia.
		for y in range(9, 19):
			for x in range(24, 28):
				pixel(x, y, Color.TRANSPARENT)
		# Conservar la continuidad de la manga y dibujar una palma abierta.
		box(22, 14, 3, 4, dark)
		box(22, 14, 2, 3, Color("c08358"))
		if index >= 2:
			box(23, 10, 4, 5, dark)
			box(24, 10, 2, 4, Color("eeb98c"))
			box(21, 22, 4, 3, dark)
			box(21, 22, 3, 2, Color("c08358"))
		if index >= 3:
			# Marca de esposas sin heridas ni cambios de vestuario.
			box(21, 23, 3, 1, Color("8f8b86"))

func machine(mode: String, index: int) -> void:
	var states := {
		"running": [0, 0, 0, 0],
		"anticipation": [-0, -1, -2, -2],
		"charge": [-2, -1, 0, -1],
		"recovery": [-1, -2, -1, 0],
		"exposed": [0, 0, 0, 0],
		"deactivate": [0, 0, 0, 0, 0],
	}
	var dx: int = states[mode][index]
	result = Image.create(96, 64, false, Image.FORMAT_RGBA8)
	result.fill(Color.TRANSPARENT)
	for y in range(64):
		for x in range(96):
			var c := original.get_pixel(x, y)
			if c.a > 0:
				pixel(x + (dx if y < 47 else 0), y, c)
	var phases := {"running": [0, 1, 2, 3], "anticipation": [0, 1, 2, 3], "charge": [3, 1, 2, 3], "recovery": [3, 2, 1, 0]}
	var phase: int = phases[mode][index] if mode in phases else 0
	if phase > 0:
		# Alternar las bandas visibles de la oruga, conservando ruedas y contacto.
		for x in range(8, 79):
			var c := original.get_pixel(x, 48)
			var shifted := original.get_pixel(8 + posmod(x - 8 - phase, 71), 48)
			if c in [Color("6e6a66"), Color("8f8b86")] and shifted in [Color("6e6a66"), Color("8f8b86")]:
				pixel(x, 48, shifted)
		# Desplazar las estrías dentro de la silueta existente, sin alterar el borde.
		var drill_colors := [Color("b5762a"), Color("e3a94f"), Color("8f8b86"), Color("6e6a66")]
		for y in range(26, 42):
			for x in range(79, 94):
				var c := original.get_pixel(x, y)
				var next := original.get_pixel(x, y - phase)
				if c in drill_colors and next in drill_colors:
					pixel(x + dx, y, next)
	if (mode == "anticipation" and index > 0) or (mode == "charge" and index == 0):
		# Aviso ámbar en la cúpula: la preparación debe leerse antes de la carga.
		box(36 + dx, 7, 5, 1, Color("f2cd6e"))
		box(37 + dx, 6, 3, 1, Color("e3a94f"))
	if mode == "exposed":
		# Núcleo trasero ya visible en el diseño aprobado; pulso señaliza vulnerabilidad.
		var colors := [Color("35d1bf"), Color("8df2df"), Color("9ff4e8"), Color("8df2df")]
		for y in range(32, 42):
			for x in range(10, 19):
				if original.get_pixel(x, y) == Color("35d1bf"):
					pixel(x, y, colors[index])
	elif mode == "deactivate" and index > 0:
		# Apagado gradual del núcleo y la cabina usando grises del diseño original.
		var dim := Color("6e6a66") if index >= 3 else Color("17756d")
		for y in range(64):
			for x in range(96):
				var c := original.get_pixel(x, y)
				if c in [Color("35d1bf"), Color("8df2df"), Color("9ff4e8")] or (index >= 3 and c == Color("17756d")):
					pixel(x, y, dim)
		if index >= 4:
			box(31, 12, 4, 1, Color("413c38"))

func run(api, image: Image, project, params: Dictionary):
	original = Image.load_from_file(str(params["source"]))
	if original == null:
		return "Error: falta fuente aprobada"
	var mode := str(params["mode"])
	var index := int(params["index"])
	if mode in ["talk", "capture"]:
		brakk(mode, index)
	else:
		machine(mode, index)
	return result
