extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for world in ["cineria", "neotera"]:
		var level = load("res://scenes/%s_mvp.tscn" % world).instantiate()
		root.add_child(level)
		await create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var error := image.save_png("/tmp/opencode/%s_mvp.png" % world)
		if error != OK:
			push_error("No se pudo guardar la captura: %s" % error)
			quit(1)
			return
		level.queue_free()
		await process_frame
	quit()
