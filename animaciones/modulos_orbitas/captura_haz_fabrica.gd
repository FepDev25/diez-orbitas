extends SceneTree
# Posición y fase preparadas para inspección del haz y del esbirro.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	var level = load("res://modulos_orbitas/nocturna.tscn").instantiate()
	root.add_child(level)
	await physics_frame
	level.set_physics_process(false)
	level.player.set_physics_process(false)
	level.player.position = Vector2(610, 160)
	level.guards[1].x = 650
	level.guards[1].home = 650
	level.message_time = 0
	for item in [["iluminado", 2.0], ["sombra", 0.0]]:
		level.elapsed = item[1]
		level._physics_process(0.0)
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png("/tmp/opencode/nocturna_fabrica_%s.png" % item[0]) != OK:
			printerr("No se pudo capturar el haz")
			quit(1)
			return
	level.queue_free()
	await process_frame
	quit(0)
