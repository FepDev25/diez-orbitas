extends SceneTree

# Posiciones y reloj preparados solo para inspeccionar estados de luz/sombra.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	var scene = load("res://modulos_orbitas/nocturna.tscn").instantiate()
	root.add_child(scene)
	await physics_frame
	scene.set_physics_process(false)
	scene.player.set_physics_process(false)
	scene.player.position = Vector2(260, 160)
	scene.guards[0].x = 205
	scene.guards[0].home = 205
	for state in [["luz", 3.0], ["sombra", 1.0]]:
		scene.elapsed = state[1]
		scene._physics_process(0.01)
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png("/tmp/opencode/nocturna_esbirro_%s.png" % state[0]) != OK:
			printerr("No se pudo guardar ", state[0])
			quit(1)
			return
	scene.queue_free()
	await process_frame
	quit(0)
