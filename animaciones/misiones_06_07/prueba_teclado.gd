extends SceneTree

func key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)

func tap(code: Key) -> void:
	key(code, true)
	key(code, false)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for path in ["res://misiones_06_07/brevia.tscn", "res://misiones_06_07/dominio_aureo.tscn"]:
		var scene = load(path).instantiate()
		root.add_child(scene)
		await process_frame
		key(KEY_S, true)
		var n := 0
		var saved := false
		var boss_saved := false
		var jumped := false
		var landed := false
		var last_boss_health := 3
		var boss_hits := 0
		while scene.phase != 3 and n < 400:
			if not scene.talk.is_empty(): tap(KEY_D)
			else:
				var target: float = 790 if scene.phase == 1 else 850 if scene.phase == 2 else 850
				key(KEY_RIGHT, scene.x < target)
				if not jumped and scene.x > 145 and scene.x < 175:
					tap(KEY_UP)
					jumped = true
				if scene.phase == 2 and scene.x > 800: tap(KEY_D)
				if scene.phase != 2 and n % 4 == 0: tap(KEY_A)
				if scene.phase == 1 and n % 12 == 0: tap(KEY_UP)
			await create_timer(0.10).timeout
			if scene.boss_health < last_boss_health: boss_hits += last_boss_health - scene.boss_health
			last_boss_health = scene.boss_health
			if scene.body.is_on_floor() and scene.y < 125: landed = true
			if not saved and scene.x > 300:
				var image := root.get_texture().get_image()
				if image and not image.is_empty(): image.save_png("/tmp/opencode/mision_%d.png" % scene.mission)
				saved = true
			if not boss_saved and scene.phase == 1 and scene.x > 770 and scene.talk.is_empty():
				var image := root.get_texture().get_image()
				if image and not image.is_empty(): image.save_png("/tmp/opencode/jefe_%d.png" % scene.mission)
				boss_saved = true
			n += 1
		key(KEY_RIGHT, false)
		key(KEY_S, false)
		print("RECORRIDO ", path, " phase=", scene.phase, " x=", scene.x, " salud=", scene.health, " plataforma=", landed, " impactos_jefe=", boss_hits, " pasos=", n)
		if scene.phase != 3 or not landed or not boss_saved or boss_hits < 3:
			quit(1)
			return
		scene.queue_free()
		await process_frame
	quit(0)
