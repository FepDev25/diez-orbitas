extends SceneTree
# Posiciones preparadas; solo inspección visual de los dos planos.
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
		for x in [160, 620]:
			level.player.position = Vector2(x, 160)
			level._physics_process(0.0)
			for i in 6: await process_frame
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png("/tmp/opencode/%s_planos_%d.png" % [world, x]) != OK:
				printerr("Fallo captura ", world)
				quit(1)
				return
		level.queue_free()
		await process_frame
	quit(0)
