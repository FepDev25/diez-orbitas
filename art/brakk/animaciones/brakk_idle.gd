# Receta de revisión de Brakk, ejecutada en Pixelorama-MCP; no es código del juego.
extends RefCounted

func run(api, image: Image, project, params: Dictionary):
	var phase: int = int(params.get("phase", 0))
	var source := Image.load_from_file(str(params["source"]))
	if source == null or source.get_size() != Vector2i(28, 32):
		return "Error: fuente de Brakk inválida"
	var result := source.duplicate() as Image
	if phase > 0:
		# Desplazar suavemente un reflejo de la barba sin mover silueta ni pies.
		var beard := Color("a8542c")
		var light := Color("d07a44")
		for y in range(20, 25):
			for x in range(8, 20):
				if source.get_pixel(x, y) == light:
					result.set_pixel(x, y, beard)
					var nx := x + (1 if phase == 1 else -1)
					if source.get_pixel(nx, y) == beard:
						result.set_pixel(nx, y, light)
		# Un destello discreto en la lámpara y el núcleo que sostiene.
		if phase == 2:
			for y in range(0, 12):
				for x in range(28):
					if source.get_pixel(x, y) == Color("35d1bf"):
						result.set_pixel(x, y, Color("3fc9b8"))
	return result
