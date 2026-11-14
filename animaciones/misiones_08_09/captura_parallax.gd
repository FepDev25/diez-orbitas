extends SceneTree
# Posiciones preparadas únicamente para inspección visual de las capas.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	for world in ["tierra_silente", "ultima_brasa"]:
		var level = load("res://misiones_08_09/" + world + ".tscn").instantiate()
		root.add_child(level)
		await process_frame
		while level.dialogo != "": level.siguiente_dialogo()
		level.set_physics_process(false)
		level.nico.set_physics_process(false)
		for x in [160, 480]:
			level.nico.position = Vector2(x, 160)
			level._physics_process(0.0) # refresca HUD sin avanzar el reloj
			level.queue_redraw()
			for i in 6: await process_frame
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png("/tmp/opencode/%s_parallax_%d.png" % [world, x]) != OK:
				printerr("Fallo captura ", world)
				quit(1)
				return
		level.queue_free()
		await process_frame
	quit(0)
