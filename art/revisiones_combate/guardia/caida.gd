# Propuesta de caída desde la última postura del desarme; uso en Pixelorama.
extends RefCounted

func run(api, image: Image, project, params: Dictionary):
	var src = Image.load_from_file(params.source)
	if params.index >= 6:
		# El ojo se cierra antes de tocar el suelo; no implica muerte.
		src.set_pixel(38, 26, Color("c08358"))
		src.set_pixel(39, 26, Color("c08358"))
		src.set_pixel(39, 27, Color("241a10"))
		src.set_pixel(40, 27, Color("241a10"))
	var angle = deg_to_rad(float(params.angle))
	var pivot = Vector2(38, 43)
	var bottom = -100.0
	for y in range(48):
		for x in range(80):
			if src.get_pixel(x, y).a > 0:
				bottom = maxf(bottom, (Vector2(x, y) - pivot).rotated(angle).y + pivot.y)
	var shift = 47.0 - bottom
	var squash = float(params.squash)
	var dst = Image.create(80, 48, false, Image.FORMAT_RGBA8)
	for y in range(48):
		for x in range(80):
			var unscaled_y = 47.0 + (y - 47.0) / squash
			var p = (Vector2(x, unscaled_y) - Vector2(0, shift) - pivot).rotated(-angle) + pivot
			var q = Vector2i(roundi(p.x), roundi(p.y))
			if q.x >= 0 and q.x < 80 and q.y >= 0 and q.y < 48:
				dst.set_pixel(x, y, src.get_pixelv(q))
	return dst
