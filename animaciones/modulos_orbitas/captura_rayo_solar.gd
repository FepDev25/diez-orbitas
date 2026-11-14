extends SceneTree
# Posición y fases preparadas exclusivamente para inspección visual.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	var level = load("res://modulos_orbitas/heliade.tscn").instantiate()
	root.add_child(level)
	await physics_frame
	level.set_physics_process(false)
	level.player.set_physics_process(false)
	level.player.position = Vector2(590, 160)
	level.message_time = 0
	for item in [["aviso", 0.5], ["descarga", 0.9]]:
		level.elapsed = item[1]
		level._physics_process(0.0)
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png("/tmp/opencode/heliade_rayo_%s.png" % item[0]) != OK:
			printerr("No se pudo capturar rayo")
			quit(1)
			return
	level.queue_free()
	await process_frame
	quit(0)
