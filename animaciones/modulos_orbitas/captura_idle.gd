extends SceneTree
# Tiempo y posiciones preparados para comparar cuadros, no es un recorrido.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	for world in ["heliade", "nocturna"]:
		var level = load("res://modulos_orbitas/" + world + ".tscn").instantiate()
		root.add_child(level)
		await physics_frame
		level.set_physics_process(false)
		level.player.set_physics_process(false)
		level.guards[0].x = 175
		level.guards[0].home = 175
		for item in [[0, 0.0], [1, 0.3]]:
			level.elapsed = item[1]
			level.queue_redraw()
			for i in 5: await process_frame
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png("/tmp/opencode/%s_idle_%d.png" % [world, item[0]]) != OK:
				printerr("No se pudo capturar ", world)
				quit(1)
				return
		level.queue_free()
		await process_frame
	quit(0)
