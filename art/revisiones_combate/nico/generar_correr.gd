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
		[17, 38, 16, 43, 46], [12, 38, 10, 42, 45],
		[11, 39, 9, 43, 46], [10, 38, 8, 42, 45],
		[17, 38, 13, 42, 45], [23, 35, 24, 40, 43],
	]
	var near = [
		[11, 39, 9, 43, 46], [10, 38, 8, 42, 45],
		[17, 38, 13, 42, 45], [23, 35, 24, 40, 43],
		[22, 37, 24, 43, 46], [20, 38, 20, 43, 46],
		[17, 38, 16, 43, 46], [12, 38, 10, 42, 45],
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


func stroke(a: Vector2i, b: Vector2i, width: int, hex: String) -> void:
	var steps = maxi(absi(b.x - a.x), absi(b.y - a.y))
	for i in range(steps + 1):
		var t = float(i) / maxf(1.0, steps)
		var point = Vector2(a).lerp(Vector2(b), t).round()
		box(int(point.x) - width / 2, int(point.y) - width / 2, width, width, hex)


func weapon(recoil: int, lift: int) -> void:
	box(26 + recoil, 20 + lift, 4, 1, "b8c7b6")
	box(25 + recoil, 21 + lift, 5, 2, "3e4b4c")
	box(27 + recoil, 21 + lift, 3, 1, "728786")
	box(28 + recoil, 21 + lift, 2, 1, "36bfb0")
	box(28 + recoil, 21 + lift, 1, 1, "b5efdb")
	box(30 + recoil, 21 + lift, 1, 2, "3c3029")
	box(27 + recoil, 23 + lift, 2, 2, "3e4b4c")
	box(28 + recoil, 23 + lift, 1, 1, "728786")
	box(26 + recoil, 23 + lift, 1, 2, "d49765")
	box(26 + recoil, 23 + lift, 1, 1, "efb981")


func shooting(index: int) -> void:
	dst = base.duplicate()
	if index == 0 or index == 4:
		return
	box(21, 19, 11, 11, "00000000")
	var recoil: int = [0, 0, -2, -1, 0][index]
	var lift: int = [0, -1, -1, 0, 0][index]
	stroke(Vector2i(20, 21), Vector2i(22, 26), 3, "925635")
	stroke(Vector2i(20, 21), Vector2i(21, 24), 1, "bc7c46")
	stroke(Vector2i(22, 26), Vector2i(25 + recoil, 23 + lift), 3, "603d2d")
	stroke(Vector2i(22, 25), Vector2i(25 + recoil, 22 + lift), 1, "bc7c46")
	box(25 + recoil, 23 + lift, 2, 2, "3c3029")
	weapon(recoil, lift)


func muzzle(index: int) -> void:
	if index != 2:
		return
	# Destello compacto dentro de 32x48, editable en su propia capa.
	box(29, 20, 2, 1, "f1dfb1")
	box(31, 20, 1, 1, "36bfb0")
	box(30, 19, 1, 1, "b5efdb")
	box(30, 21, 1, 1, "36bfb0")


func crouch_leg(hip: Vector2i, knee: Vector2i, ankle: Vector2i, near: bool, compact: bool = false) -> void:
	# En un agachado profundo la rodilla puede estar más ALTA que la cadera.
	# No usar helper.leg: su raster descendente omite ese tramo del muslo.
	var target = dst
	dst = Image.create(32, 48, false, Image.FORMAT_RGBA8)
	dst.fill(Color.TRANSPARENT)
	var main = "606b40" if near else "3e4630"
	var light = "8d9758" if near else "606b40"
	# La vista de muslo plegado es más fina: no inflar la rótula con el radio
	# del trazo normal cuando el cuerpo llega al punto más bajo.
	stroke(knee, ankle, 3 if compact else 4, main)
	stroke(knee + Vector2i(-1, 0), ankle + Vector2i(-1, 0), 1, light)
	stroke(hip, knee, 3 if compact else 5, main)
	stroke(hip + Vector2i(-1, -1), knee + Vector2i(-1, -1), 1, light)
	box(knee.x + 1, knee.y, 1, 2, light)
	box(knee.x - 2, knee.y + 1, 2, 1, "3e4630" if near else "241e1c")
	box(knee.x - 3, knee.y + 2, 1, 1, "3e4630" if near else "241e1c")
	var leg_image = dst
	dst = target
	for y in range(48):
		for x in range(32):
			var color = leg_image.get_pixel(x, y)
			if color.a == 0:
				continue
			# La rodilla cercana pasa por delante del bajo de la chaqueta,
			# pero la raíz del muslo permanece debajo del cinturón.
			if y >= ankle.y - 1 and (x < ankle.x - 2 or x > ankle.x + 2):
				continue
			if near and y < mini(hip.y, knee.y - 2):
				continue
			if near and x < hip.x + 2 and y < hip.y + 1:
				continue
			put(x, y, color)


func dodging(index: int) -> void:
	if index == 5:
		dst = base.duplicate()
		return
	var down: int = [2, 7, 13, 13, 6][index]
	var lean: int = [1, 2, 4, 4, 2][index]
	var compress: float = [1.0, 0.75, 0.55, 0.55, 0.85][index]
	var hip_y = roundi(16 + down + 16 * compress)
	var far_knees = [Vector2i(23, 38), Vector2i(24, 37), Vector2i(25, 38), Vector2i(26, 38), Vector2i(24, 38)]
	var near_knees = [Vector2i(16, 38), Vector2i(18, 37), Vector2i(19, 38), Vector2i(20, 38), Vector2i(17, 38)]
	var compact = index == 2 or index == 3
	crouch_leg(Vector2i(18, hip_y), far_knees[index], Vector2i(22, 42), false, compact)
	hips(hip_y - 1)
	for y in range(33):
		for x in range(32):
			if y == 32 and not (x <= 9 or (x >= 19 and x <= 21)):
				continue
			if x >= 21 and y >= 19 and y <= 29:
				continue
			var color = base.get_pixel(x, y)
			if color.a == 0:
				continue
			var dx = lean if y <= 15 else roundi(float(31 - y) * lean / 16.0)
			var yy = y + down if y <= 15 else roundi(16 + down + (y - 16) * compress)
			put(x + dx, yy, color)
	crouch_leg(Vector2i(13, hip_y), near_knees[index], Vector2i(11, 42), true, compact)
	var recoil = -1 if index == 0 or index == 3 else -2
	var lift = roundi(16 + down + 4 * compress) - 20
	var shoulder = Vector2i(20 + roundi(10.0 * lean / 16.0), roundi(16 + down + 5 * compress))
	var elbow = Vector2i(22, hip_y - 2)
	stroke(shoulder, elbow, 3, "925635")
	stroke(shoulder - Vector2i.ONE, elbow - Vector2i.ONE, 1, "bc7c46")
	stroke(elbow, Vector2i(25 + recoil, 23 + lift), 3, "603d2d")
	weapon(recoil, lift)
	# Apoyos estables: el agachado se hace con las articulaciones, no estirando
	# una pierna recta atrás ni deslizando los pies por el suelo.
	for y in range(42, 48):
		for x in range(32):
			dst.set_pixel(x, y, base.get_pixel(x, y))


func restore_dodge_head(index: int) -> void:
	var down: int = [2, 7, 13, 13, 6][index]
	var lean: int = [1, 2, 4, 4, 2][index]
	for y in range(16):
		for x in range(25):
			put(x + lean, y + down, base.get_pixel(x, y))


func hurting(index: int) -> void:
	dst = base.duplicate()
	if index == 1:
		return
	box(0, 0, 32, 30, "00000000")
	for y in range(30):
		for x in range(32):
			var color = base.get_pixel(x, y)
			if color.a == 0:
				continue
			var dx = -2 if y <= 15 else roundi(float(29 - y) * -2 / 14.0)
			put(x + dx, y + 1, color)
	# Ojo cerrado en el impacto; sin sangre ni parpadeo opaco.
	box(16, 10, 2, 1, "514032")
	for y in range(30, 48):
		for x in range(32):
			dst.set_pixel(x, y, base.get_pixel(x, y))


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
	if params.get("part", "body") == "fx":
		muzzle(index)
		return dst
	match params.get("mode", "run"):
		"run":
			running(index)
		"jump":
			jumping(index)
		"attack":
			shooting(index)
		"dodge":
			dodging(index)
		"hurt":
			hurting(index)
		_:
			return {"error": "Modo no definido"}
	if params.get("mode", "run") == "dodge" and index == 5:
		return dst
	if params.get("mode", "run") == "hurt" and index == 1:
		return dst
	helper.outline(dst)
	if params.get("mode", "run") == "dodge":
		restore_dodge_head(index)
	if params.get("mode", "run") == "attack":
		# El redibujo del contorno del brazo no debe retocar la cara aprobada.
		for y in range(19):
			for x in range(25):
				dst.set_pixel(x, y, base.get_pixel(x, y))
	if outside_pixels > 0:
		return {"error": "Píxeles fuera del lienzo", "count": outside_pixels}
	return dst
