extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var level = load("res://modulos_orbitas/nocturna.tscn").instantiate()
	root.add_child(level)
	level.set_physics_process(false)
	level.player.set_physics_process(false)
	for data in [[125, "ciudad_v1_entrada.png"], [640, "ciudad_v1_union.png"]]:
		level.player.position = Vector2(data[0], 160)
		level.message_time = 0
		level._physics_process(0.0)
		level.queue_redraw()
		await create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../docs/niveles/evidencias/nocturna/" + data[1])
	level.queue_free()
	await process_frame
	quit()
