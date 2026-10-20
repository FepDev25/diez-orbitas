# Receta de poses originales para Pixelorama-MCP; no es código del juego.
extends RefCounted

const ROOT = "/home/felipep/Software/games/diez-orbitas/art/nico/v2/"
const EDGE = Color("241e1c")
var base: Image
var dst: Image
var helper
var outside_pixels: int = 0


func put(x: int, y: int, color: Color) -> void:
	if x < 0 or x >= 32 or y < 0 or y >= 48:
		if color.a > 0:
			outside_pixels += 1
		return
	dst.set_pixel(x, y, color)


func box(x: int, y: int, w: int, h: int, hex: String) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			put(xx, yy, Color(hex))


func upper(dy: int, lean: int, swing: int = 0, omit_arm: bool = false) -> void:
	for y in range(33):
		for x in range(32):
			if y == 32 and not (x <= 9 or (x >= 19 and x <= 21)):
				continue
			if omit_arm and x >= 21 and y >= 19 and y <= 29:
				continue
			var color = base.get_pixel(x, y)
			if color.a == 0:
				continue
			var dx = roundi(float(31 - y) * lean / 31.0)
			if x <= 9 and y >= 24:
				dx += swing
			put(x + dx, y + dy, color)


func hips(y: int) -> void:
	box(10, y, 12, 3, "606b40")
	box(18, y, 4, 3, "3e4630")


func legs(bob: int, far_pose: Array, near_pose: Array) -> void:
	helper.leg(dst, Vector2i(18, 32 + bob), far_pose, false)
	helper.leg(dst, Vector2i(13, 32 + bob), near_pose, true)
	hips(31 + bob)


func running(index: int) -> void:
	var bob: int = [0, 1, 0, -1, 0, 1, 0, -1][index]
	var far = [
		[22, 37, 24, 43, 46], [20, 38, 20, 43, 46],
		[17, 38, 16, 43, 46], [12, 36, 9, 39, 42],
		[10, 37, 7, 41, 44], [8, 36, 5, 39, 42],
		[18, 35, 12, 39, 42], [23, 35, 24, 40, 43],
	]
	var near = [
		[10, 37, 7, 41, 44], [8, 36, 5, 39, 42],
		[18, 35, 12, 39, 42], [23, 35, 24, 40, 43],
		[22, 37, 24, 43, 46], [20, 38, 20, 43, 46],
		[17, 38, 16, 43, 46], [12, 36, 9, 39, 42],
	]
	legs(bob, far[index], near[index])
	upper(bob, 1, [-1, -2, -1, 0, 1, 2, 1, 0][index])


func jumping(index: int) -> void:
	# Son poses de estado, no una trayectoria de salto pintada en el spritesheet.
	var bob: int = [2, -1, 0, 3][index]
	var far = [
		[20, 39, 21, 43, 46], [20, 34, 16, 38, 41],
		[15, 38, 12, 42, 45], [22, 40, 23, 43, 46],
	]
	var near = [
		[12, 39, 10, 43, 46], [19, 35, 20, 39, 42],
		[20, 38, 22, 41, 44], [10, 40, 9, 43, 46],
	]
	legs(bob, far[index], near[index])
	upper(bob, 0, [0, -1, 1, 0][index])


func run(api, image: Image, project, params: Dictionary):
	base = Image.load_from_file(params.get("source_path", ROOT + "nico_static_v2.png"))
	var script = GDScript.new()
	script.source_code = FileAccess.get_file_as_string(ROOT + "generar_animaciones.gd")
	var error = script.reload()
	if error != OK:
		return {"error": error}
	helper = script.new()
	dst = Image.create(32, 48, false, Image.FORMAT_RGBA8)
	dst.fill(Color.TRANSPARENT)
	var index: int = params.get("index", 0)
	match params.get("mode", "run"):
		"run":
			running(index)
		"jump":
			jumping(index)
		_:
			return {"error": "Modo no definido"}
	helper.outline(dst)
	if outside_pixels > 0:
		return {"error": "Píxeles fuera del lienzo", "count": outside_pixels}
	return dst
