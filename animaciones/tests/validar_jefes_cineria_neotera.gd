extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for world in ["cineria", "neotera"]:
		for x in [705.0, 950.0]:
			var level = load("res://scenes/%s_mvp.tscn" % world).instantiate()
			root.add_child(level)
			await process_frame
			# Prueba aislada de los dos extremos accesibles; la prueba integral no prepara estados.
			level.lines.clear()
			level._update_dialog()
			level.enemy_hp = 0
			level.mercenary_hp = 0
			level.drone_hp = 0
			level.gate_open = true
			if world == "cineria":
				level.muralla_open = true
				level.muralla_gate.collision_layer = 0
			level.phase = 1
			level.player.position = Vector2(x, 160)
			for i in range(12): await physics_frame
			var expected := -1 if x < 850 else 1
			if level.boss_direction != expected or level.boss_clock >= 0.8:
				push_error("Aviso ausente u orientado al lado equivocado")
				quit(1)
				return
			for i in range(135): await physics_frame
			if level.player.health >= 3:
				push_error("%s no daña al jugador inmóvil en x=%s" % [world, x])
				quit(1)
				return
			print("EXTREMO OK: %s x=%s dirección=%s vida=%s" % [world, x, expected, level.player.health])
			level.queue_free()
			await process_frame
	for world in ["cineria", "neotera"]:
		var level = load("res://scenes/%s_mvp.tscn" % world).instantiate()
		root.add_child(level)
		await process_frame
		level.lines.clear()
		level._update_dialog()
		level.enemy_hp = 0
		level.mercenary_hp = 0
		level.drone_hp = 0
		level.gate_open = true
		if world == "cineria":
			level.muralla_open = true
			level.muralla_gate.collision_layer = 0
		level.phase = 1
		level.player.position = Vector2(745, 160)
		for i in range(900):
			if i % 30 == 0:
				var down := InputEventKey.new()
				down.keycode = KEY_A
				down.pressed = true
				Input.parse_input_event(down)
			if i % 30 == 2:
				var up := InputEventKey.new()
				up.keycode = KEY_A
				up.pressed = false
				Input.parse_input_event(up)
			await physics_frame
			if level.player.health <= 0 or level.boss_hp <= 0: break
		if level.player.health > 0 or level.boss_hp <= 0:
			push_error("%s se venció sin reaccionar" % world)
			quit(1)
			return
		print("SIN REACCIÓN: %s pierde antes de vencer al jefe" % world)
		level.queue_free()
		await process_frame
	quit()
