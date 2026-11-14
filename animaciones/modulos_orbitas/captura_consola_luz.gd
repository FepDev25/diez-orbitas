extends SceneTree
# Posición y reloj preparados para inspección; D es entrada real.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	var level = load("res://modulos_orbitas/nocturna.tscn").instantiate()
	root.add_child(level)
	await physics_frame
	level.player.set_physics_process(false)
	level.player.position = Vector2(360, 160)
	level.elapsed = 1.0
	for i in 5: await physics_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/opencode/nocturna_consola_antes.png")
	var e := InputEventKey.new()
	e.keycode = KEY_D
	e.pressed = true
	Input.parse_input_event(e)
	for i in 5: await physics_frame
	await RenderingServer.frame_post_draw
	if level.luz_calle_tiempo <= 0 or root.get_texture().get_image().save_png("/tmp/opencode/nocturna_consola_despues.png") != OK:
		printerr("No se pudo capturar consola")
		quit(1)
		return
	level.queue_free()
	await process_frame
	quit(0)
