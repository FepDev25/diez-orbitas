# Receta histórica de la primera prueba; la versión actual usa generar_bloque.gd (mode idle).
extends RefCounted

func run(api, image: Image, project, params: Dictionary):
	var phase: int = int(params.get("phase", 0))
	var source := Image.load_from_file(str(params["source"]))
	if source == null or source.get_size() != Vector2i(96, 64):
		return "Error: fuente de perforadora inválida"
	var result := source.duplicate() as Image
	if phase > 0:
		# Solo los reflejos de la banda superior se desplazan; ruedas y apoyo quedan fijos.
		var base := Color("6e6a66")
		var shine := Color("8f8b86")
		for x in range(8, 79):
			var c := source.get_pixel(x, 48)
			var previous := source.get_pixel(8 + posmod(x - 8 - phase, 71), 48)
			if c == base or c == shine:
				if previous == base or previous == shine:
					result.set_pixel(x, 48, previous)
		# El núcleo pulsa sin introducir colores nuevos.
		if phase == 2:
			for y in range(32, 42):
				for x in range(10, 19):
					if source.get_pixel(x, y) == Color("35d1bf"):
						result.set_pixel(x, y, Color("8df2df"))
	return result
