extends SceneTree

# Capturas reproducibles de los niveles sin alterar posiciones ni reglas.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	for world in ["heliade", "nocturna"]:
		var level = load("res://modulos_orbitas/%s.tscn" % world).instantiate()
		root.add_child(level)
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		var result := root.get_texture().get_image().save_png("/tmp/opencode/%s_fondo_v2.png" % world)
		if result != OK:
			printerr("No se pudo guardar captura ", world)
			quit(1)
			return
		# Posición preparada solo para inspeccionar contraste visual de la arena.
		level.player.position.x = 965
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		result = root.get_texture().get_image().save_png("/tmp/opencode/%s_arena_fondo_v2.png" % world)
		if result != OK:
			printerr("No se pudo guardar arena ", world)
			quit(1)
			return
		level.queue_free()
		await process_frame
	quit(0)
