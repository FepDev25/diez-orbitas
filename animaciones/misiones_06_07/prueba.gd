extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for path in ["res://misiones_06_07/brevia.tscn", "res://misiones_06_07/dominio_aureo.tscn"]:
		var scene = load(path).instantiate()
		root.add_child(scene)
		await process_frame
		assert(scene.phase == 0)
		while not scene.talk.is_empty():
			var event := InputEventKey.new()
			event.keycode = KEY_D
			event.pressed = true
			Input.parse_input_event(event)
			await process_frame
		var start_x: float = scene.x
		var right := InputEventKey.new()
		right.keycode = KEY_RIGHT
		right.pressed = true
		Input.parse_input_event(right)
		await create_timer(0.15).timeout
		right.pressed = false
		Input.parse_input_event(right)
		assert(scene.x > start_x)
		if scene.mission == 0: scene.acceso_archivo = true # Arena preparada.
		scene.x = 740
		scene._physics_process(0.01)
		assert(scene.phase == 1)
		while not scene.talk.is_empty(): scene.interact()
		scene.x = 800
		scene.facing = 1
		for i in 3:
			scene.boss_clock = 2.2
			scene.shot_delay = 0
			scene.shoot()
		assert(scene.phase == 2)
		assert(scene.result.is_empty())
		while not scene.talk.is_empty(): scene.interact()
		scene.x = 850
		scene.interact()
		assert(scene.phase == 3 and scene.result.completed)
		if scene.mission == 0: assert(scene.result.miro_captured and scene.result.records_returned)
		else: assert(scene.result.lia_escaped and scene.result.delivery_refused and scene.result.evidence_copied)
		scene.queue_free()
		await process_frame
		print("OK ", path)
	quit()
