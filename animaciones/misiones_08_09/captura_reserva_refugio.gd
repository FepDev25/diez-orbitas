extends SceneTree
# Posición y salud preparadas para inspección; D es una entrada real.
func _initialize() -> void:
	call_deferred("run")
func frames(n: int) -> void:
	for i in n: await physics_frame
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	var level = load("res://misiones_08_09/ultima_brasa.tscn").instantiate()
	root.add_child(level)
	await frames(3)
	while level.dialogo != "": level.siguiente_dialogo()
	for e in level.enemigos: e.vida = 0
	level.nico.position = Vector2(380, 95)
	level.nico.health = 2
	level.reloj = 2.1
	await frames(60)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/opencode/brasa_reserva_antes.png")
	var e := InputEventKey.new()
	e.keycode = KEY_D
	e.pressed = true
	Input.parse_input_event(e)
	await frames(5)
	await RenderingServer.frame_post_draw
	if not level.reserva_recuperada or root.get_texture().get_image().save_png("/tmp/opencode/brasa_reserva_despues.png") != OK:
		printerr("Fallo captura reserva")
		quit(1)
		return
	level.queue_free()
	await process_frame
	quit(0)
