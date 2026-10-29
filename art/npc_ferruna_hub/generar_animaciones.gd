# Receta de Pixelorama para NPC estacionarios; no implementa gameplay.
extends RefCounted

const PROPS = {
	"dorna": Rect2i(21, 16, 7, 11),
	"mara": Rect2i(22, 18, 10, 13),
	"bixo": Rect2i(26, 12, 6, 17),
	"ena": Rect2i(23, 23, 9, 9),
	"veyr_rusk": Rect2i(25, 21, 7, 10),
}
const SPLITS = {"dorna": 27, "mara": 34, "bixo": 32, "ena": 36, "veyr_rusk": 36}

func run(api, image: Image, project, params: Dictionary):
	var source := Image.load_from_file(str(params["source"]))
	if source == null:
		return "ERROR: falta el PNG aprobado"
	var actor := str(params["actor"])
	var action := str(params["action"])
	var part := str(params["part"])
	var index := int(params["index"])
	var bounds: Rect2i = PROPS[actor]
	var split: int = SPLITS[actor]
	var img := Image.create(source.get_width(), source.get_height(), false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	# El apoyo no se mueve. En reposo el cuerpo sube un píxel y la unión se rellena.
	var body_dy := -1 if action == "idle" and index in [1, 2] else 0
	var prop_dy := body_dy
	if action == "gesture":
		# La herramienta, tableta o mano se mueve con su extremo de brazo.
		prop_dy = ([0, 1, 2, 1, 0] if actor == "bixo" else [0, -1, -2, -1, 0])[index]
	for y in range(source.get_height()):
		for x in range(source.get_width()):
			var color := source.get_pixel(x, y)
			if color.a == 0:
				continue
			var is_prop := bounds.has_point(Vector2i(x, y))
			var selected := (part == "feet" and y >= split) or (part == "body" and y < split and not is_prop) or (part == "prop" and y < split and is_prop)
			if not selected:
				continue
			var dy := body_dy if part == "body" else (prop_dy if part == "prop" else 0)
			var target_y := y + dy
			if target_y >= 0 and target_y < img.get_height():
				img.set_pixel(x, target_y, color)
			if part == "body" and body_dy < 0 and y == split - 1:
				img.set_pixel(x, y, color)
	return img
