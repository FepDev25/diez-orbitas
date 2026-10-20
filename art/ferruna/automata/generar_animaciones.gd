# Receta de arte para Pixelorama-MCP; no es código del juego.
extends RefCounted

const SOURCE = "/home/felipep/Software/games/diez-orbitas/art/ferruna/automata_carga.png"
const SIZE = Vector2i(48, 40)
const PAD = Vector2i(12, 8)
const EDGE = Color("211c1a")
const P = {
	"dark": Color("393b3a"), "shadow": Color("544336"),
	"steel": Color("767771"), "steel_light": Color("aaa99b"),
	"bronze_dark": Color("80542e"), "bronze": Color("ad7538"),
	"gold": Color("d5a353"), "gold_light": Color("f0c878"),
	"energy_dark": Color("289d94"), "energy": Color("47d4be"), "shine": Color("b8f5dc"),
}
var base: Image
var dst: Image
var outside_pixels: int = 0


func put(x: int, y: int, color: Color) -> void:
	if x < 0 or x >= SIZE.x or y < 0 or y >= SIZE.y:
		if color.a > 0:
			outside_pixels += 1
		return
	dst.set_pixel(x, y, color)


func box(x: int, y: int, w: int, h: int, color: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			put(PAD.x + xx, PAD.y + yy, color)


func line(a: Vector2, b: Vector2, width: int, color: Color) -> void:
	var steps = ceili(maxf(absf(b.x - a.x), absf(b.y - a.y)))
	for i in range(steps + 1):
		var q = a.lerp(b, float(i) / maxf(1.0, steps)).round()
		box(int(q.x) - width / 2, int(q.y) - width / 2, width, width, color)


func outline() -> void:
	var edges: Array[Vector2i] = []
	for y in range(SIZE.y):
		for x in range(SIZE.x):
			if dst.get_pixel(x, y).a > 0:
				continue
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q = Vector2i(x, y) + d
				if q.x < 0 or q.x >= SIZE.x or q.y < 0 or q.y >= SIZE.y:
					continue
				var c = dst.get_pixelv(q)
				if c.a > 0 and c != EDGE:
					edges.append(Vector2i(x, y))
					break
	for q in edges:
		dst.set_pixelv(q, EDGE)


func source_part(x: int, y: int) -> String:
	if y >= 25 or (y == 24 and x <= 18):
		return "tracks"
	if (x >= 17 and y >= 12 and y <= 24) or (x >= 15 and x <= 16 and y >= 13 and y <= 17):
		return "arm"
	return "body"


func is_head(x: int, y: int) -> bool:
	return x >= 7 and y <= 9


func copy_source(part: String, dx: int = 0, dy: int = 0) -> void:
	for y in range(32):
		for x in range(24):
			if source_part(x, y) != part:
				continue
			var c = base.get_pixel(x, y)
			if c.a > 0:
				put(PAD.x + x + dx, PAD.y + y + dy, c)


func state(kind: String) -> Dictionary:
	var data = {
		"dx": 0, "dy": 0, "head_dx": 0, "head_dy": 0,
		"power": 0, "blink": false, "source_arm": false,
		"elbow": Vector2(18, 18), "grip": Vector2(20, 19), "gap": 4,
	}
	var changes: Dictionary = {}
	match kind:
		"base": changes = {"source_arm": true}
		"idle_dim": changes = {"source_arm": true, "power": 1}
		"idle_scan": changes = {"source_arm": true, "head_dx": 1, "power": 2, "blink": true}
		"drive0": changes = {"source_arm": true}
		"drive1": changes = {"source_arm": true, "dy": -1, "power": 1}
		"drive2": changes = {"source_arm": true}
		"drive3": changes = {"source_arm": true, "power": 2}
		"windup": changes = {"elbow": Vector2(17, 17), "grip": Vector2(19, 18), "gap": 5, "power": 1}
		"ready": changes = {"elbow": Vector2(17, 17), "grip": Vector2(18, 18), "gap": 5, "power": 2}
		"reach": changes = {"elbow": Vector2(21, 17), "grip": Vector2(27, 18), "gap": 5, "head_dx": 1, "power": 2}
		"clamp": changes = {"elbow": Vector2(22, 18), "grip": Vector2(27, 19), "gap": 1, "power": 2}
		"hold": changes = {"elbow": Vector2(21, 18), "grip": Vector2(26, 19), "gap": 1, "power": 1}
		"after": changes = {"elbow": Vector2(21, 18), "grip": Vector2(25, 19), "gap": 2}
		"return": changes = {"elbow": Vector2(19, 18), "grip": Vector2(22, 19), "gap": 3}
		"hit": changes = {"dx": -1, "dy": 1, "elbow": Vector2(17, 19), "grip": Vector2(19, 20), "power": 1}
		"glitch": changes = {"dx": 1, "head_dx": -1, "head_dy": 1, "elbow": Vector2(19, 18), "grip": Vector2(22, 20), "gap": 3, "power": 2}
		"fade": changes = {"dy": 1, "head_dy": 1, "elbow": Vector2(18, 19), "grip": Vector2(21, 21), "gap": 3, "power": 1}
		"off": changes = {"dy": 1, "head_dy": 2, "elbow": Vector2(18, 20), "grip": Vector2(21, 22), "gap": 3, "power": 3}
		"disabled": changes = {"dy": 1, "head_dy": 2, "elbow": Vector2(18, 20), "grip": Vector2(21, 22), "gap": 2, "power": 3}
	data.merge(changes, true)
	return data


func phase(mode: String, index: int) -> String:
	match mode:
		"idle": return ["base", "idle_dim", "idle_scan", "idle_dim"][index]
		"move": return ["drive0", "drive1", "drive2", "drive3"][index]
		"anticipation": return ["base", "windup", "ready"][index]
		"attack": return ["ready", "reach", "clamp", "hold", "after"][index]
		"recovery": return ["after", "return", "base"][index]
		"hurt": return ["hit", "base"][index]
		"deactivate": return ["hit", "glitch", "fade", "off", "disabled"][index]
	return "base"


func electronics(c: Color, x: int, y: int, data: Dictionary) -> Color:
	if c not in [P.shine, P.energy, P.energy_dark]:
		return c
	if data.power == 3:
		return P.steel if c == P.shine else P.dark
	if data.blink and x >= 15 and x <= 16 and y >= 5 and y <= 6:
		return P.dark
	if data.power == 1:
		return P.energy if c == P.shine else P.energy_dark
	if data.power == 2:
		return P.energy if c == P.energy_dark else P.shine
	return c


func body(data: Dictionary) -> void:
	if data.dx != 0 or data.dy != 0:
		box(7, 22, 7, 2, EDGE)
		box(8, 22, 5, 2, P.steel)
	if data.head_dx != 0 or data.head_dy != 0:
		box(9 + data.dx, 9 + data.dy, 4, 2, P.dark)
	for head in [false, true]:
		for y in range(32):
			for x in range(24):
				if source_part(x, y) != "body" or is_head(x, y) != head:
					continue
				var c = base.get_pixel(x, y)
				if c.a == 0:
					continue
				var dx: int = data.dx + (data.head_dx if head else 0)
				var dy: int = data.dy + (data.head_dy if head else 0)
				put(PAD.x + x + dx, PAD.y + y + dy, electronics(c, x, y, data))


func moving_tracks(index: int) -> void:
	copy_source("tracks")
	# Arriba la banda avanza; abajo regresa. Sin trasladar el sprite en el mundo.
	for x in range(4, 18):
		box(x, 25, 1, 1, P.dark if posmod(x - 4 - index, 4) == 0 else P.steel)
		box(x, 28, 1, 1, P.dark if posmod(x - 4 + index, 4) == 0 else P.steel)
	var highlights = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]
	var h: Vector2i = highlights[index]
	for x in [5, 10, 15]:
		box(x, 26, 2, 2, P.steel)
		box(x + 1 - h.x, 27 - h.y, 1, 1, P.dark)
		box(x + h.x, 26 + h.y, 1, 1, P.steel_light)


func arm(data: Dictionary) -> void:
	var offset = Vector2(data.dx, data.dy)
	var shoulder = Vector2(16, 14) + offset
	var elbow: Vector2 = data.elbow + offset
	var grip: Vector2 = data.grip + offset
	line(shoulder, elbow, 3, P.bronze_dark)
	line(shoulder - Vector2(1, 0), elbow - Vector2(1, 0), 1, P.gold)
	line(elbow, grip, 2, P.steel)
	line(elbow - Vector2(0, 1), grip - Vector2(0, 1), 1, P.steel_light)
	line(elbow, elbow.lerp(grip, 0.5), 3, P.bronze_dark)
	line(elbow - Vector2(0, 1), elbow.lerp(grip, 0.45) - Vector2(0, 1), 1, P.gold)
	box(roundi(shoulder.x) - 1, roundi(shoulder.y) - 1, 3, 3, P.steel)
	box(roundi(shoulder.x) - 1, roundi(shoulder.y) - 1, 2, 1, P.steel_light)
	box(roundi(shoulder.x), roundi(shoulder.y), 1, 1, P.dark)
	# Espina fija y dos mordazas articuladas: no escalar una silueta entera.
	box(roundi(grip.x), roundi(grip.y) - 4, 2, 9, P.dark)
	box(roundi(grip.x), roundi(grip.y) - 4, 1, 9, P.steel)
	var upper = grip + Vector2(1, -3)
	var lower = grip + Vector2(1, 3)
	var upper_tip = grip + Vector2(4, -data.gap)
	var lower_tip = grip + Vector2(4, data.gap)
	line(upper, upper_tip, 2, P.steel)
	line(upper, upper_tip, 1, P.steel_light)
	line(lower, lower_tip, 2, P.dark)
	line(lower, lower_tip, 1, P.steel)
	outline()


func run(api, image: Image, project, params: Dictionary):
	base = Image.load_from_file(params.get("source_path", SOURCE))
	dst = Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	dst.fill(Color.TRANSPARENT)
	var mode: String = params.get("mode", "idle")
	var part: String = params.get("part", "body")
	var index: int = params.get("index", 0)
	var kind = phase(mode, index)
	var data = state(kind)
	if part == "tracks":
		if mode == "move":
			moving_tracks(index)
		else:
			copy_source(part)
	elif part == "arm":
		if data.source_arm:
			copy_source(part, data.dx, data.dy)
		else:
			arm(data)
	else:
		if kind == "base":
			copy_source("body")
		else:
			body(data)
	if outside_pixels > 0:
		return {"error": "Píxeles fuera del lienzo", "count": outside_pixels, "mode": mode, "index": index, "part": part}
	return dst
