extends SceneTree

const PATHS := ["res://misiones_06_07/brevia.tscn", "res://misiones_06_07/dominio_aureo.tscn"]

func _initialize() -> void:
	call_deferred("run")

func boss_scene(path: String, at_x: float):
	var scene = load(path).instantiate()
	root.add_child(scene)
	await process_frame
	scene.talk.clear()
	scene.phase = 1
	scene.x = at_x
	scene.y = 148.0
	scene.vy = 0.0
	scene.facing = 1
	scene.boss_clock = 0.0
	return scene

func run() -> void:
	for path in PATHS:
		for edge in [740.0, 830.0]:
			var barrier = await boss_scene(path, edge)
			var event := InputEventKey.new()
			event.keycode = KEY_LEFT if edge == 740.0 else KEY_RIGHT
			event.pressed = true
			Input.parse_input_event(event)
			await create_timer(0.3).timeout
			event.pressed = false
			Input.parse_input_event(event)
			assert(barrier.x >= 739.9 and barrier.x <= 830.1)
			barrier.queue_free()
			await process_frame
		# Amenaza real en ambos extremos de la zona de tiro, sin mover ni saltar.
		for position_x in [740.0, 830.0]:
			var scene = await boss_scene(path, position_x)
			await create_timer(2.1).timeout
			if scene.health >= 3:
				push_error("El jefe no amenaza a Nico en x=%s: %s" % [position_x, path])
				quit(1)
				return
			print("AMENAZA ", path, " x=", position_x, " salud=", scene.health)
			scene.queue_free()
			await process_frame
		# Pruebas de invariantes, con posiciones/reloj preparados deliberadamente.
		var scene = await boss_scene(path, 800.0)
		scene.boss_clock = 0.4
		scene.shoot()
		assert(scene.boss_health == 3 and scene.blocked_flash > 0)
		scene.boss_clock = 2.2
		scene.shot_delay = 0
		scene.y = 110.0
		scene.shoot()
		assert(scene.boss_health == 3) # Tiro desde el aire no atraviesa al jefe.
		scene.y = 148.0
		scene.x = 739.0
		scene.shot_delay = 0
		scene.shoot()
		assert(scene.boss_health == 3) # Fuera de alcance.
		scene.x = 900.0
		scene.facing = -1
		scene.shot_delay = 0
		scene.shoot()
		assert(scene.boss_health == 3) # Imposible disparar desde detrás.
		scene.x = 740.0
		scene.facing = 1
		scene.shot_delay = 0
		scene.shoot()
		assert(scene.boss_health == 2 and scene.boss_clock == 0.0)
		# Al acertar, la ventana se cierra hasta el siguiente ataque.
		scene.shot_delay = 0
		scene.shoot()
		assert(scene.boss_health == 2)
		scene.queue_free()
		await process_frame
		print("INVARIANTES ", path, " OK")
	quit()
