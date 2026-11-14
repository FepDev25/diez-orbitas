extends SceneTree
# Posición/reloj preparados; ↓ es una entrada real para inspección visual.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	var level = load("res://misiones_08_09/ultima_brasa.tscn").instantiate()
	root.add_child(level)
	for i in 3: await physics_frame
	while level.dialogo != "": level.siguiente_dialogo()
	level.nico.position = Vector2(550, 160)
	level.reloj = 0
	var e := InputEventKey.new()
	e.keycode = KEY_DOWN
	e.physical_keycode = KEY_DOWN
	e.pressed = true
	Input.parse_input_event(e)
	for i in 20: await physics_frame
	await RenderingServer.frame_post_draw
	if not level.nico.crouching or root.get_texture().get_image().save_png("/tmp/opencode/ultima_brasa_viento.png") != OK:
		printerr("Fallo al capturar apoyo")
		quit(1)
		return
	e.pressed = false
	Input.parse_input_event(e)
	level.queue_free()
	await process_frame
	quit(0)
