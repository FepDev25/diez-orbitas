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

func fight_boss(world: String) -> bool:
	var start := Time.get_ticks_msec()
	var initial_health: int = level.player.health
	var jumped_cycle := -1
	var fired_cycle := -1
	var jumps := 0
	while level.boss_hp > 0:
		if Time.get_ticks_msec() - start > 25000 or level.player.health <= 0:
			return fail("Combate final bloqueado: %s vida=%s" % [world, level.player.health])
		var cycle: int = int(level.boss_clock / 4.0)
		var t: float = fmod(level.boss_clock, 4.0)
		var jump_at := 0.65 if world == "cineria" else 1.1
		if jumped_cycle != cycle and t >= jump_at and t < jump_at + 0.15:
			if not level.player.is_on_floor(): return fail("Nico no pudo reaccionar al aviso")
			await tap(KEY_UP)
			jumped_cycle = cycle
			jumps += 1
		elif fired_cycle != cycle and t >= 2.15 and t < 2.9:
			await tap(KEY_A)
			fired_cycle = cycle
		else:
			await wait_frames(2)
	if jumps < 3 or level.player.health != initial_health:
		return fail("La reacción no evitó el daño: %s saltos, %s vida" % [jumps, level.player.health])
	print("REACCIONES OK: %s saltos=%s" % [world, jumps])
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
	if world == "cineria":
		if not await jump_to(510) or not await jump_to(585): return fail("No se alcanzó palanca elevada")
		await tap(KEY_D)
		await close_dialog()
		if not level.muralla_open: return fail("No se abrió el patio")
	if world == "neotera":
		if not await go_to(600): return false
		if not await shoot_until("drone_hp"): return false
		if not await go_to(700): return false
		await tap(KEY_D)
		await close_dialog()
		if not level.security_released: return fail("No se liberó la consola de seguridad")
	if not await go_to(745): return false
	await close_dialog()
	if level.phase != 1: return fail("No comenzó el combate final en %s" % world)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var error := image.save_png("/tmp/opencode/%s_jefe_recorrido.png" % world)
		if error != OK: return fail("No se pudo capturar el jefe de %s" % world)
	if not await fight_boss(world): return false
	await close_dialog()
	if not await go_to(820): return false
	await tap(KEY_D)
	await close_dialog()
	if world == "neotera":
		if not level.vox_captured: return fail("Vox no fue detenida")
		if not await go_to(995, true): return false
		for i in 300:
			var t: float = fmod(level.clock, 4.0)
			if t >= 1.85 and t < 2.1: break
			await wait_frames(1)
		if not await go_to(1150, true): return false
		await tap(KEY_D)
		await close_dialog()
	if not level.finished: return fail("No se resolvió %s" % world)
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
