extends SceneTree

func _initialize() -> void:
	call_deferred("capturar")

func capturar() -> void:
	var archivo := OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "tierra_silente"
	var escena = load("res://misiones_08_09/" + archivo + ".tscn").instantiate()
	root.add_child(escena)
	await process_frame
	while escena.dialogo != "": escena.siguiente_dialogo()
	for x in [100, 450, 820]:
		escena.nico.position = Vector2(x, 160)
		for i in 5: await process_frame
		root.get_texture().get_image().save_png("/tmp/opencode/" + archivo + "_" + str(x) + ".png")
	quit()
