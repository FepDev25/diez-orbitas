# Receta de arte para Pixelorama-MCP; no es código de gameplay.
extends RefCounted

const SOURCE = "/home/felipep/Software/games/diez-orbitas/art/ferruna/guardia.png"
const SIZE = Vector2i(80, 48)
const PAD = Vector2i(24, 8)
const EDGE = Color("1a1210")
const P = {
	"edge": EDGE, "mouth": Color("241a10"), "uniform_dark": Color("30343c"),
	"sole": Color("413c38"), "pants": Color("46413c"), "uniform": Color("4a4f5a"),
	"pants_light": Color("5f5a52"), "uniform_light": Color("666c78"),
	"steel_dark": Color("6e6a66"), "wood_dark": Color("7a4e1c"),
	"steel": Color("8f8b86"), "steel_light": Color("a8a49e"),
	"wood": Color("b5762a"), "skin_shadow": Color("c08358"),
	"skin": Color("eeb98c"), "brass": Color("f2cd6e"),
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
			put(xx, yy, color)


func line(a: Vector2, b: Vector2, width: int, color: Color) -> void:
	var steps = ceili(maxf(absf(b.x - a.x), absf(b.y - a.y)))
	for i in range(steps + 1):
		var q = a.lerp(b, float(i) / maxf(1.0, steps)).round()
		box(int(q.x) - width / 2, int(q.y) - width / 2, width, width, color)


func polygon(points: Array, color: Color) -> void:
	var lo = Vector2(INF, INF)
	var hi = Vector2(-INF, -INF)
	for q in points:
		lo.x = minf(lo.x, q.x)
		lo.y = minf(lo.y, q.y)
		hi.x = maxf(hi.x, q.x)
		hi.y = maxf(hi.y, q.y)
	for y in range(floori(lo.y), ceili(hi.y) + 1):
		for x in range(floori(lo.x), ceili(hi.x) + 1):
			var point = Vector2(x + 0.5, y + 0.5)
			var inside = false
			var j = points.size() - 1
			for i in range(points.size()):
				var a: Vector2 = points[i]
				var b: Vector2 = points[j]
				if (a.y > point.y) != (b.y > point.y):
					if point.x < (b.x - a.x) * (point.y - a.y) / (b.y - a.y) + a.x:
						inside = not inside
				j = i
			if inside:
				put(x, y, color)


func outline() -> void:
	var edges: Array[Vector2i] = []
	for y in range(SIZE.y):
		for x in range(SIZE.x):
			if dst.get_pixel(x, y).a > 0:
				continue
			for delta in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q = Vector2i(x, y) + delta
				if q.x < 0 or q.x >= SIZE.x or q.y < 0 or q.y >= SIZE.y:
					continue
				var c = dst.get_pixelv(q)
				if c.a > 0 and c != EDGE:
					edges.append(Vector2i(x, y))
					break
	for q in edges:
		dst.set_pixelv(q, EDGE)


func skin(color: Color) -> bool:
	return color == P.skin or color == P.skin_shadow


func weapon_pixel(x: int, y: int) -> bool:
	if x < 25 and not (x >= 24 and y <= 6):
		return false
	if y >= 21 and y <= 25:
		var c = base.get_pixel(x, y)
		if skin(c):
			return false
		if c == EDGE:
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q = Vector2i(x, y) + d
				if q.x >= 0 and q.x < 32 and q.y >= 0 and q.y < 40 and skin(base.get_pixelv(q)):
					return false
	return true


func copy_source(part: String, dx: int = 0, dy: int = 0, from_y: int = 0, to_y: int = 39) -> void:
	for y in range(from_y, to_y + 1):
		for x in range(32):
			if weapon_pixel(x, y) != (part == "weapon"):
				continue
			var c = base.get_pixel(x, y)
			if c.a > 0:
				put(PAD.x + x + dx, PAD.y + y + dy, c)


func boot(ankle: Vector2i, sole: int, near: bool) -> void:
	var main: Color = P.steel_dark if near else P.pants_light
	var light: Color = P.steel if near else P.steel_dark
	box(ankle.x - 2, ankle.y, 4, sole - ankle.y, main)
	box(ankle.x - 2, ankle.y, 4, 1, light)
	box(ankle.x - 2, sole - 1, 7, 1, main)
	box(ankle.x + 2, sole - 1, 3, 1, light)
	box(ankle.x - 2, sole, 7, 1, P.sole)


func leg(hip: Vector2i, pose: Array, near: bool) -> void:
	var knee = Vector2i(PAD.x + pose[0], pose[1])
	var ankle = Vector2i(PAD.x + pose[2], pose[3])
	var main: Color = P.pants if near else P.sole
	var light: Color = P.pants_light if near else P.pants
	line(hip, knee, 4, main)
	line(knee, ankle, 3, main)
	line(hip + Vector2i(-1, 0), knee + Vector2i(-1, 0), 1, light)
	line(knee + Vector2i(-1, 0), ankle + Vector2i(-1, 0), 1, light)
	box(knee.x, knee.y, 2, 1, light)
	boot(ankle, pose[4], near)


func walk_legs(index: int, bob: int) -> void:
	var far = [
		[21, 40, 23, 44, 46], [19, 41, 19, 44, 46], [17, 41, 16, 44, 46], [14, 41, 13, 44, 46],
		[12, 41, 10, 44, 46], [10, 39, 8, 42, 44], [17, 39, 14, 42, 44], [21, 40, 23, 43, 45],
	]
	var near = [
		[12, 41, 10, 44, 46], [10, 39, 8, 42, 44], [17, 39, 14, 42, 44], [21, 40, 23, 43, 45],
		[21, 40, 23, 44, 46], [19, 41, 19, 44, 46], [17, 41, 16, 44, 46], [14, 41, 13, 44, 46],
	]
	leg(Vector2i(42, 37 + bob), far[index], false)
	leg(Vector2i(37, 37 + bob), near[index], true)
	box(34, 36 + bob, 12, 3, P.pants)
	box(42, 36 + bob, 4, 3, P.sole)


func pose(kind: String) -> Dictionary:
	match kind:
		"ready": return {"dx": -1, "down": 0, "grip": Vector2(49, 28), "angle": 0.0, "compress": 1.0}
		"raise": return {"dx": -1, "down": 1, "grip": Vector2(50, 29), "angle": -40.0, "compress": 1.0}
		"thrust": return {"dx": 2, "down": 1, "grip": Vector2(55, 28), "angle": 0.0, "compress": 1.0}
		"follow": return {"dx": 1, "down": 0, "grip": Vector2(54, 28), "angle": 0.0, "compress": 1.0}
		"extended": return {"dx": 0, "down": 0, "grip": Vector2(53, 28), "angle": 0.0, "compress": 1.0}
		"return": return {"dx": 0, "down": 0, "grip": Vector2(51, 30), "angle": -50.0, "compress": 1.0}
		"hurt": return {"dx": -2, "down": 1, "grip": Vector2(49, 32), "angle": -75.0, "compress": 1.0}
		"stagger": return {"dx": -1, "down": 4, "grip": Vector2(50, 34), "angle": -50.0, "compress": 0.9}
		"release": return {"dx": -1, "down": 7, "grip": Vector2(54, 39), "angle": -20.0, "compress": 0.75}
		"kneel": return {"dx": -1, "down": 8, "grip": Vector2(54, 45), "angle": 0.0, "compress": 0.7}
		"disarmed": return {"dx": -1, "down": 9, "grip": Vector2(54, 45), "angle": 0.0, "compress": 0.65}
	return {}


func phase(mode: String, index: int) -> String:
	match mode:
		"anticipation": return ["base", "raise", "ready"][index]
		"attack": return ["ready", "thrust", "follow", "extended"][index]
		"recovery": return ["extended", "return", "base"][index]
		"hurt": return ["hurt", "base"][index]
		"defeat": return ["hurt", "stagger", "release", "kneel", "disarmed"][index]
	return "base"


func torso(state: Dictionary, omit_arm: bool) -> void:
	for y in range(29):
		for x in range(32):
			if weapon_pixel(x, y):
				continue
			if omit_arm and x >= 22 and y >= 20 and y <= 26:
				continue
			var c = base.get_pixel(x, y)
			if c.a == 0:
				continue
			var yy = y + state.down if y <= 16 else roundi(17 + state.down + (y - 17) * state.compress)
			put(PAD.x + x + state.dx, PAD.y + yy, c)


func front_arm(state: Dictionary, empty_hand: bool = false) -> void:
	var shoulder = Vector2(45 + state.dx, 8 + 17 + state.down + 2 * state.compress)
	var elbow = Vector2(48 + state.dx, 8 + 17 + state.down + 6 * state.compress)
	var hand: Vector2 = state.grip
	if empty_hand:
		hand = Vector2(49 + state.dx, 8 + 17 + state.down + 7 * state.compress)
	line(shoulder, elbow, 3, P.uniform_dark)
	line(shoulder - Vector2.ONE, elbow - Vector2.ONE, 1, P.uniform_light)
	line(elbow, hand, 3, P.uniform)
	line(elbow - Vector2(0, 1), hand - Vector2(0, 1), 1, P.uniform_light)
	box(roundi(hand.x) - 1, roundi(hand.y) - 1, 3, 3, P.skin_shadow)
	box(roundi(hand.x) - 1, roundi(hand.y) - 1, 2, 2, P.skin)


func combat_body(kind: String) -> void:
	var state = pose(kind)
	var hip_y = roundi(8 + 29 + state.down + 11 * (state.compress - 1.0))
	if kind == "hurt":
		copy_source("body", 0, 0, 29, 39)
	elif kind in ["release", "kneel", "disarmed"]:
		leg(Vector2i(42 + state.dx, hip_y), [22, 43, 21, 44, 46], false)
		leg(Vector2i(37 + state.dx, hip_y), [19, 45, 12, 44, 46], true)
		box(42, 44, 3, 3, P.pants)
		box(44, 44, 1, 2, P.pants_light)
	else:
		var reach = 2 if kind == "thrust" else 0
		leg(Vector2i(42 + state.dx, hip_y), [12, 41, 10, 44, 46], false)
		leg(Vector2i(37 + state.dx, hip_y), [20 + reach, 40, 22 + reach, 44, 46], true)
	box(34 + state.dx, hip_y - 1, 12, 3, P.pants)
	box(42 + state.dx, hip_y - 1, 4, 3, P.sole)
	torso(state, true)
	front_arm(state, kind in ["release", "kneel", "disarmed"])


func spear(state: Dictionary) -> void:
	var direction = Vector2.RIGHT.rotated(deg_to_rad(state.angle))
	var normal = Vector2(-direction.y, direction.x)
	var grip: Vector2 = state.grip
	var butt = grip - direction * 8
	var tip = grip + direction * 22
	var neck = grip + direction * 17
	line(butt, neck, 2, P.wood_dark)
	line(butt - normal * 0.5, neck - normal * 0.5, 1, P.wood)
	line(butt - normal, butt + normal, 1, P.steel_dark)
	polygon([tip, neck + normal * 2, neck - direction, neck - normal * 2], P.steel)
	polygon([tip, neck, neck - normal * 2], P.steel_light)
	put(roundi(tip.x), roundi(tip.y), P.steel_light)


func idle(index: int, part: String) -> bool:
	if part == "weapon" or index == 0:
		copy_source(part)
		return false
	var breath: int = [0, 1, 2, 1][index]
	for y in range(40):
		for x in range(32):
			var sy = y
			if breath == 1 and y >= 18 and y <= 22 and x <= 22:
				sy += 1
			if breath == 2 and y >= 16 and y <= 25 and x <= 22:
				sy += 1
			if not weapon_pixel(x, sy):
				var c = base.get_pixel(x, sy)
				if c.a > 0:
					put(PAD.x + x, PAD.y + y, c)
	return true


func walking(index: int, part: String) -> bool:
	var bob: int = [0, 1, 0, -1, 0, 1, 0, -1][index]
	if part == "weapon":
		copy_source(part, 0, bob)
		return false
	walk_legs(index, bob)
	for y in range(29):
		for x in range(32):
			if weapon_pixel(x, y):
				continue
			var c = base.get_pixel(x, y)
			if c.a == 0:
				continue
			var swing = [0, -1, 0, 1, 0, 1, 0, -1][index] if x <= 9 and y >= 23 else 0
			put(PAD.x + x + swing, PAD.y + y + bob, c)
	return true


func run(api, image: Image, project, params: Dictionary):
	base = Image.load_from_file(params.get("source_path", SOURCE))
	dst = Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	dst.fill(Color.TRANSPARENT)
	var mode: String = params.get("mode", "idle")
	var part: String = params.get("part", "body")
	var index: int = params.get("index", 0)
	var needs_outline = false
	if mode == "idle":
		needs_outline = idle(index, part)
	elif mode == "walk":
		needs_outline = walking(index, part)
	else:
		var kind = phase(mode, index)
		if kind == "base":
			copy_source(part)
		elif part == "weapon":
			spear(pose(kind))
			needs_outline = true
		else:
			combat_body(kind)
			needs_outline = true
	if needs_outline:
		outline()
	if outside_pixels > 0:
		return {"error": "Píxeles fuera del lienzo", "count": outside_pixels, "mode": mode, "index": index, "part": part}
	return dst
