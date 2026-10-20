# Receta reproducible para Pixelorama-MCP eval_gdscript.
# Ejecutar run con params {mode: "idle" | "walk", index: frame} sobre un cel vacío.
# No necesita Godot ni escribe archivos: devuelve una Image RGBA al bridge.
extends RefCounted

const SOURCE = "/home/felipep/Software/games/diez-orbitas/art/nico/v2/nico_static_v2.png"
const OUTLINE = Color("241e1c")

func box(dst: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			if xx >= 0 and xx < 32 and yy >= 0 and yy < 48:
				dst.set_pixel(xx, yy, color)

func limb(dst: Image, a: Vector2i, b: Vector2i, width: int, color: Color, light: Color) -> void:
	for y in range(a.y, b.y + 1):
		var t = float(y - a.y) / maxf(1.0, float(b.y - a.y))
		var x = roundi(lerpf(a.x, b.x, t)) - width / 2
		box(dst, x, y, width, 1, color)
		box(dst, x, y, 1, 1, light)

func leg(dst: Image, hip: Vector2i, pose: Array, near: bool) -> void:
	var knee = Vector2i(pose[0], pose[1])
	var ankle = Vector2i(pose[2], pose[3])
	var sole: int = pose[4]
	var main = Color("606b40") if near else Color("3e4630")
	var light = Color("8d9758") if near else Color("606b40")
	limb(dst, hip, knee, 6, main, light)
	limb(dst, knee, ankle, 5, main, light)
	box(dst, knee.x - 2, knee.y - 1, 3, 2, light)
	var boot = Color("634b36") if near else Color("3c3029")
	var boot_light = Color("96704a") if near else Color("634b36")
	# Talón detrás del tobillo; punta siempre a la derecha, incluso al levantar el pie.
	box(dst, ankle.x - 2, ankle.y, 5, sole - ankle.y, boot)
	box(dst, ankle.x - 2, ankle.y, 5, 1, boot_light)
	box(dst, ankle.x - 2, sole - 1, 8, 1, boot)
	box(dst, ankle.x + 2, sole - 1, 4, 1, boot_light)
	box(dst, ankle.x - 2, sole, 8, 1, Color("3c3029"))

func outline(dst: Image) -> void:
	var edges: Array[Vector2i] = []
	for y in range(48):
		for x in range(32):
			if dst.get_pixel(x, y).a > 0:
				continue
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q = Vector2i(x, y) + d
				if q.x >= 0 and q.x < 32 and q.y >= 0 and q.y < 48 and dst.get_pixelv(q).a > 0 and dst.get_pixelv(q) != OUTLINE:
					edges.append(Vector2i(x, y))
					break
	for q in edges:
		dst.set_pixelv(q, OUTLINE)

func run(api, image: Image, project, params: Dictionary):
	var base = Image.load_from_file(SOURCE)
	var dst = Image.create(32, 48, false, Image.FORMAT_RGBA8)
	dst.fill(Color.TRANSPARENT)
	var index: int = params.get("index", 0)
	if params.get("mode", "idle") == "idle":
		var phase: int = [0, 1, 2, 1][index]
		for y in range(48):
			for x in range(32):
				var sy = y
				if phase == 1 and y >= 16 and y <= 23 and x <= 23:
					sy += 1
				if phase == 2 and y >= 15 and y <= 29:
					sy += 1
				dst.set_pixel(x, y, base.get_pixel(x, sy))
		return dst
	var bob: int = [0, 1, 0, -1, 0, 1, 0, -1][index]
	var far_poses = [
		[21, 37, 23, 43, 46], [19, 38, 19, 43, 46],
		[17, 38, 16, 43, 46], [14, 38, 12, 43, 46],
		[12, 38, 9, 43, 46], [10, 37, 7, 41, 44],
		[17, 36, 13, 40, 43], [20, 37, 23, 42, 45],
	]
	var near_poses = [
		[12, 38, 9, 43, 46], [10, 37, 7, 41, 44],
		[17, 36, 13, 40, 43], [20, 37, 23, 42, 45],
		[21, 37, 23, 43, 46], [19, 38, 19, 43, 46],
		[17, 38, 16, 43, 46], [14, 38, 12, 43, 46],
	]
	leg(dst, Vector2i(18, 32 + bob), far_poses[index], false)
	leg(dst, Vector2i(13, 32 + bob), near_poses[index], true)
	box(dst, 10, 31 + bob, 12, 3, Color("606b40"))
	box(dst, 18, 31 + bob, 4, 3, Color("3e4630"))
	for y in range(33):
		for x in range(32):
			if y == 32 and not (x <= 9 or (x >= 19 and x <= 21)):
				continue
			var c = base.get_pixel(x, y)
			if c.a == 0:
				continue
			var dx = 0
			if x <= 9 and y >= 27:
				dx = [0, -1, 0, 1, 0, 1, 0, -1][index]
			dst.set_pixel(x + dx, y + bob, c)
	outline(dst)
	return dst
