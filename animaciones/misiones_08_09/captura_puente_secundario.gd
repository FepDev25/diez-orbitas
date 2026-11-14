extends SceneTree
# Posiciones preparadas para inspección; el rearme usa D mediante teclado.
func _initialize() -> void:
	call_deferred("run")
func frames(n: int) -> void:
	for i in n: await physics_frame
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	var level = load("res://misiones_08_09/tierra_silente.tscn").instantiate()
	root.add_child(level)
	await frames(3)
	while level.dialogo != "": level.siguiente_dialogo()
	for e in level.enemigos: e.vida = 0
	level.nico.position = Vector2(576, 160)
	await frames(50)
	level.nico.position = Vector2(540, 160)
	level.nico.velocity = Vector2.ZERO
	await frames(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/opencode/tierra_puente_caido.png")
	var event := InputEventKey.new()
	event.keycode = KEY_D
	event.pressed = true
	Input.parse_input_event(event)
	await frames(4)
	await RenderingServer.frame_post_draw
	if not level.puente_rearmado or root.get_texture().get_image().save_png("/tmp/opencode/tierra_puente_rearmado.png") != OK:
		printerr("No se pudo capturar rearme")
		quit(1)
		return
	level.queue_free()
	await process_frame
	quit(0)
