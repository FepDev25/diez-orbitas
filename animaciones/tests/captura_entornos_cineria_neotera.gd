extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for world in ["cineria", "neotera"]:
		var level = load("res://scenes/%s_mvp.tscn" % world).instantiate()
		root.add_child(level)
		level.set_physics_process(false)
		level.player.set_physics_process(false)
		level.lines.clear()
		level._update_dialog()
		level.player.position = Vector2(130, 160)
		level._physics_process(0.0)
		level.queue_redraw()
		await create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../docs/niveles/evidencias/cineria-neotera/%s_entorno_v1.png" % world)
		level.queue_free()
		await process_frame
	quit()
