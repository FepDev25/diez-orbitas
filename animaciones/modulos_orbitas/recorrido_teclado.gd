extends SceneTree

var scene: Node2D
var failed := false
var output := ""

func key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)

func frames(n: int) -> void:
	for i in range(n): await physics_frame

func tap(code: Key) -> void:
	key(code, true)
	await frames(2)
	key(code, false)
	await frames(2)

func walk_to(x: float, max_frames := 1800) -> void:
	key(KEY_RIGHT, true)
	var last_x := -1.0
	for i in range(max_frames):
		await physics_frame
		if i % 35 == 0 and scene.player.is_on_floor():
			# Saltos para plataformas, lanzas y proyectiles, sin cambiar posición.
			key(KEY_UP, true)
		if i % 35 == 4: key(KEY_UP, false)
		if i % 33 == 0:
			key(KEY_A, true)
		if i % 33 == 3: key(KEY_A, false)
		if scene.player.position.x >= x or scene.player.health <= 0: break
		if i % 300 == 0:
			if absf(last_x - scene.player.position.x) < 1.0: break
			last_x = scene.player.position.x
	key(KEY_RIGHT, false)
	key(KEY_UP, false)
	key(KEY_A, false)
	await frames(10)
	if scene.player.position.x < x - 4 or scene.player.health <= 0:
		printerr("RECORRIDO BLOQUEADO en ", scene.player.position, " salud ", scene.player.health, " destino ", x)
		failed = true

func walk_left(target: float, max_frames := 600) -> bool:
	key(KEY_LEFT, true)
	key(KEY_S, true)
	for i in max_frames:
		if scene.player.position.x <= target or scene.player.health <= 0: break
		if i % 35 == 0 and scene.player.is_on_floor(): key(KEY_UP, true)
		if i % 35 == 4: key(KEY_UP, false)
		await physics_frame
	key(KEY_LEFT, false)
	key(KEY_S, false)
	key(KEY_UP, false)
	return scene.player.position.x <= target and scene.player.health > 0

func cross_service_beam(right: bool) -> bool:
	# Esperar recuperación del rayo antes de cruzar; sin recolocar actores.
	for i in 300:
		var t: float = fmod(scene.elapsed, 4.0)
		if t >= 1.2 and t < 2.6: break
		await physics_frame
	key(KEY_S, true)
	key(KEY_RIGHT if right else KEY_LEFT, true)
	for i in 100:
		if (scene.player.position.x >= 1367 if right else scene.player.position.x <= 1313): break
		if scene.player.health <= 0: break
		await physics_frame
	key(KEY_RIGHT if right else KEY_LEFT, false)
	key(KEY_S, false)
	return scene.player.health > 0 and (scene.player.position.x >= 1367 if right else scene.player.position.x <= 1313)

func snapshot(name: String) -> void:
	if DisplayServer.get_name() != "headless":
		await process_frame
		await process_frame
		root.get_texture().get_image().save_png("/tmp/opencode/" + name + ".png")

func on_resolved(world: String, data: Dictionary) -> void:
	output = world if data.get("captured") else ""

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for world in ["heliade", "nocturna"]:
		output = ""
		scene = load("res://modulos_orbitas/%s.tscn" % world).instantiate()
		root.add_child(scene)
		scene.contract_resolved.connect(on_resolved)
		await frames(15)
		await snapshot(world + "_inicio")
		await walk_to(75)
		for i in range(6): await tap(KEY_D)
		if world == "heliade":
			await walk_to(255)
			await tap(KEY_D)
			await walk_to(350)
			for i in range(10):
				await tap(KEY_A)
				await frames(32)
		else:
			await walk_to(350)
			for i in range(10):
				await tap(KEY_A)
				await frames(32)
			await frames(50)
			await tap(KEY_D)
			if scene.luz_calle_tiempo <= 0:
				printerr("No se activó la consola de luz")
				failed = true
			await walk_to(600)
			for i in range(10):
				await tap(KEY_A)
				await frames(32)
		if world == "heliade":
			await walk_to(495)
			await frames(50) # llegar al panel y aterrizar
			await tap(KEY_D)
			if not scene.lanzas_desactivadas:
				printerr("No se accionó la palanca opcional")
				failed = true
			await walk_to(550)
			await tap(KEY_D)
			await walk_to(600)
			for i in range(10):
				await tap(KEY_A)
				await frames(32)
			if not (scene.switches[0] and scene.switches[1]):
				printerr("Interruptores no activados: ", scene.switches)
				failed = true
		await walk_to(965)
		print(world, " entrada arena: salud=", scene.player.health, " fase=", scene.boss_phase, " y=", scene.player.position.y)
		await snapshot(world + "_combate")
		if world == "heliade":
			for i in range(1000):
				if scene.boss_health <= 0 or scene.player.health <= 0: break
				if scene.boss_phase > 1.06 and scene.boss_phase < 1.14 and scene.player.is_on_floor(): key(KEY_UP, true)
				else: key(KEY_UP, false)
				if scene.boss_phase > 2.0 and i % 30 == 0: key(KEY_A, true)
				else: key(KEY_A, false)
				await physics_frame
			key(KEY_UP, false)
			key(KEY_A, false)
		else:
			for i in range(1200):
				if scene.boss_health <= 0 or scene.player.health <= 0: break
				key(KEY_D, i % 180 == 0)
				key(KEY_A, i % 30 == 0)
				var danger := false
				for projectile in scene.projectiles:
					var distance: float = projectile.position.x - scene.player.position.x
					if absf(distance) < 38 and distance * projectile.direction < 0: danger = true
				key(KEY_UP, danger and scene.player.is_on_floor())
				await physics_frame
			key(KEY_D, false)
			key(KEY_A, false)
			key(KEY_UP, false)
		if scene.boss_health > 0:
			printerr("JEFE NO VENCIDO ", world, " vida jefe ", scene.boss_health, " vida Nico ", scene.player.health, " x ", scene.player.position.x)
			failed = true
		if not failed:
			await walk_to(scene.boss_x - 30)
			await frames(50)
			await tap(KEY_D)
			if world == "heliade":
				await walk_to(1305)
				await frames(50)
				if not await cross_service_beam(true): failed = true
				await walk_to(1450)
				await frames(50)
				await tap(KEY_D)
				if not scene.ala_suministro:
					printerr("Sin suministro de servicio: vida=", scene.player.health)
					failed = true
				if not await walk_left(1370): failed = true
				await frames(30)
				if not await cross_service_beam(false): failed = true
				if not await walk_left(1210): failed = true
			else:
				await walk_to(1200)
			await frames(50)
			await tap(KEY_D)
			if output != world:
				printerr("SIN RESOLUCIÓN ", world, " capturado=", scene.captured, " terminado=", scene.finished, " y=", scene.player.position.y)
				failed = true
		print(world, ": x=", scene.player.position.x, " salud=", scene.player.health, " jefe=", scene.boss_health, " señal=", output)
		scene.queue_free()
		await process_frame
		if failed: break
	quit(1 if failed else 0)
