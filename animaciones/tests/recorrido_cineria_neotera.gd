extends SceneTree

var level: Node
var errors := 0

func _initialize() -> void:
	call_deferred("run")

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func wait_frames(count: int) -> void:
	for i in count:
		await physics_frame

func tap(code: Key) -> void:
	key(code, true)
	await wait_frames(2)
	key(code, false)
	await wait_frames(2)

func fail(message: String) -> bool:
	push_error(message)
	errors += 1
	return false

func close_dialog() -> void:
	while not level.lines.is_empty():
		await tap(KEY_D)

func go_to(target: float, running := false) -> bool:
	var start := Time.get_ticks_msec()
	key(KEY_S, running)
	while absf(level.player.position.x - target) > 3:
		if not level.lines.is_empty():
			key(KEY_LEFT, false)
			key(KEY_RIGHT, false)
			await close_dialog()
			key(KEY_S, running)
		if Time.get_ticks_msec() - start > 18000 or level.player.health <= 0:
			key(KEY_LEFT, false)
			key(KEY_RIGHT, false)
			key(KEY_S, false)
			return fail("No se alcanzó x=%s desde %s; vida %s" % [target, level.player.position, level.player.health])
		var right: bool = level.player.position.x < target
		key(KEY_LEFT, not right)
		key(KEY_RIGHT, right)
		await wait_frames(3)
	key(KEY_LEFT, false)
	key(KEY_RIGHT, false)
	key(KEY_S, false)
	await wait_frames(3)
	return true

func shoot_until(property: String, timeout_ms := 20000) -> bool:
	var start := Time.get_ticks_msec()
	while int(level.get(property)) > 0:
		if Time.get_ticks_msec() - start > timeout_ms or level.player.health <= 0:
			return fail("Combate %s bloqueado, x=%s vida=%s" % [property, level.player.position, level.player.health])
		await tap(KEY_A)
		await wait_frames(27)
	return true

func jump_to(target: float) -> bool:
	await tap(KEY_UP)
	if not await go_to(target, true): return false
	await wait_frames(38)
	return true

func run_world(world: String) -> bool:
	var started := Time.get_ticks_msec()
	level = load("res://scenes/%s_mvp.tscn" % world).instantiate()
	root.add_child(level)
	await wait_frames(5)
	await close_dialog()
	if world == "cineria":
		if not await go_to(130): return false
		await tap(KEY_D)
		await close_dialog()
		if not level.messenger_spoken: return fail("No se habló con la mensajera")
		if not await go_to(160): return false
		if not await shoot_until("mercenary_hp"): return false
		if not await go_to(205): return false
		await tap(KEY_UP)
		await wait_frames(52)
		if level.player.position.y > 130: return fail("No se subió a la primera viga: %s" % level.player.position)
		if not await go_to(235): return false
		if not await jump_to(310): return false
		if level.player.position.y > 115: return fail("No se llegó a la segunda viga: %s" % level.player.position)
		if not await jump_to(400): return false
		if not await go_to(465): return false
	else:
		if not await go_to(340): return false
		await tap(KEY_D)
		await close_dialog()
		if not level.gate_open: return fail("Omi-4 no abrió la compuerta")
	if not await go_to(500): return false
	if not await shoot_until("enemy_hp"): return false
	if world == "neotera":
		if not await go_to(600): return false
		if not await shoot_until("drone_hp"): return false
	if not await go_to(745): return false
	await close_dialog()
	if level.phase != 1: return fail("No comenzó el combate final en %s" % world)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var error := image.save_png("/tmp/opencode/%s_jefe_recorrido.png" % world)
		if error != OK: return fail("No se pudo capturar el jefe de %s" % world)
	if not await shoot_until("boss_hp"): return false
	await close_dialog()
	if not await go_to(820): return false
	await tap(KEY_D)
	if not level.finished: return fail("No se resolvió %s" % world)
	await close_dialog()
	var elapsed := (Time.get_ticks_msec() - started) / 1000.0
	if elapsed < 10.0: return fail("El recorrido no transcurrió en tiempo real")
	print("RECORRIDO OK: %s resultado=%s vida=%s tiempo=%.1fs" % [world, level.result, level.player.health, elapsed])
	level.queue_free()
	await wait_frames(3)
	return true

func run() -> void:
	for world in ["cineria", "neotera"]:
		if not await run_world(world):
			quit(1)
			return
	quit(0)
