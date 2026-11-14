extends SceneTree
# Posiciones preparadas para inspección visual, no recorrido de gameplay.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	var level = load("res://scenes/neotera_mvp.tscn").instantiate()
	root.add_child(level)
	await process_frame
	level.lines.clear()
	level._update_dialog()
	level.player.set_physics_process(false)
	for item in [["omi", 280.0], ["dron", 630.0]]:
		level.player.position = Vector2(item[1], 160)
		for i in 10: await physics_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png("/tmp/opencode/neotera_%s_v1.png" % item[0]) != OK:
			printerr("Fallo de captura ", item[0])
			quit(1)
			return
	level.queue_free()
	await process_frame
	quit(0)
