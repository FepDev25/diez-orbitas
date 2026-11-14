extends SceneTree

# Posición preparada para inspección visual; D activa el foco mediante entrada real.
func _initialize() -> void:
	call_deferred("capturar")

func capturar() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	var scene = load("res://modulos_orbitas/nocturna.tscn").instantiate()
	root.add_child(scene)
	await physics_frame
	scene.player.position = Vector2(950, 160)
	for i in 5: await physics_frame
	var e := InputEventKey.new()
	e.keycode = KEY_D
	e.physical_keycode = KEY_D
	e.pressed = true
	Input.parse_input_event(e)
	for i in 5: await physics_frame
	await RenderingServer.frame_post_draw
	if scene.focus_time <= 0 or root.get_texture().get_image().save_png("/tmp/opencode/nocturna_foco.png") != OK:
		printerr("No se pudo capturar el foco activo")
		quit(1)
		return
	scene.queue_free()
	await process_frame
	quit(0)
