extends SceneTree
# Posición y progreso preparados para inspección visual del bloqueo existente.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	var level = load("res://modulos_orbitas/heliade.tscn").instantiate()
	root.add_child(level)
	await physics_frame
	level.set_physics_process(false)
	level.player.set_physics_process(false)
	level.switches = [true, true]
	level.boss_health = 0
	level.message_time = 0
	level.player.position = Vector2(1210, 160)
	for captured in [false, true]:
		level.captured = captured
		level._physics_process(0.0)
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		var estado := "abierta" if captured else "cerrada"
		if root.get_texture().get_image().save_png("/tmp/opencode/heliade_ala_%s.png" % estado) != OK:
			printerr("Error capturando puerta ", estado)
			quit(1)
			return
	level.queue_free()
	await process_frame
	quit(0)
