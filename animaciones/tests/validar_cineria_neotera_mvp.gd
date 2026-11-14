extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func run() -> void:
	for world in ["cineria", "neotera"]:
		var level = load("res://scenes/%s_mvp.tscn" % world).instantiate()
		root.add_child(level)
		await process_frame
		assert(level.player != null and level.player.health == 3)
		for i in range(2):
			key(KEY_D, true)
			await process_frame
			key(KEY_D, false)
			await process_frame
		assert(level.lines.is_empty())
		var start_x: float = level.player.position.x
		key(KEY_RIGHT, true)
		for i in range(30): await physics_frame
		key(KEY_RIGHT, false)
		await process_frame
		assert(level.player.position.x > start_x + 10)
		key(KEY_UP, true)
		for i in range(8): await physics_frame
		key(KEY_UP, false)
		assert(level.player.jumps > 0)
		if world == "cineria":
			assert(level.platforms.size() == 5)
			level.clock = 0.0
			var patrol_start: float = level.merc_x()
			level.clock = 1.0
			assert(level.merc_x() != patrol_start)
			level.player.position.x = 130
			level.interact()
			assert(level.messenger_spoken)
			level.lines.clear()
			level._update_dialog()
			level.player.position.x = 180
			level.clock = 2.0
			level.fire_shot(1)
			level.fire_shot(1)
			assert(level.mercenary_hp == 0)
		if world == "neotera":
			level.player.position.x = 340
			level.interact()
			assert(level.gate_open)
			level.lines.clear()
			level._update_dialog()
		level.player.position.x = 510
		level.clock = 0.2
		level.fire_shot(1)
		assert(level.enemy_hp == 2)
		level.clock = 2.0
		level.fire_shot(1)
		level.fire_shot(1)
		assert(level.enemy_hp == 0)
		level.player.position.x = 780
		level.phase = 1
		if world == "neotera":
			level.boss_clock = 0.0
			var ground_y: float = level.vox_y()
			level.boss_clock = 1.0
			assert(level.vox_y() < ground_y - 30)
		level.boss_clock = 0.5
		level.fire_shot(1)
		assert(level.boss_hp == 3)
		level.boss_clock = 3.0
		level.fire_shot(1)
		level.fire_shot(1)
		assert(level.boss_hp == 2)
		for i in range(2):
			level.boss_hit_this_cycle = false
			level.fire_shot(1)
		assert(level.phase == 2)
		level.lines.clear()
		level._update_dialog()
		level.player.position.x = 850
		level.interact()
		if world == "neotera":
			assert(level.vox_captured and not level.finished)
			level.lines.clear()
			level._update_dialog()
			level.player.position.x = 1170
			level.interact()
		assert(level.finished and level.result.world == world)
		if world == "cineria": assert(level.result.caldor_escaped and level.result.payment_withheld and level.result.three_cuts_clue)
		else: assert(level.result.vox_captured and level.result.biometric_reader)
		level.queue_free()
		await process_frame
	print("Cineria y Neotera: estados, aperturas e interacciones comprobados")
	quit()
