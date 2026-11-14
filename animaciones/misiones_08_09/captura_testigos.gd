extends SceneTree

# Vista inicial real junto a Nico, sin recolocar actores.
func _initialize() -> void:
	call_deferred("capturar")

func capturar() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	for nombre in ["tierra_silente", "ultima_brasa"]:
		var escena = load("res://misiones_08_09/" + nombre + ".tscn").instantiate()
		root.add_child(escena)
		for i in 5: await process_frame
		while escena.dialogo != "":
			var event := InputEventKey.new()
			event.keycode = KEY_D
			event.pressed = true
			Input.parse_input_event(event)
			await process_frame
			event.pressed = false
			Input.parse_input_event(event)
			await process_frame
		for frame in range(4):
			while int(escena.reloj * 4) % 4 != frame: await process_frame
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png("/tmp/opencode/" + nombre + "_testigo_idle_" + str(frame) + ".png") != OK:
				printerr("No se pudo guardar captura: ", nombre)
				quit(1)
				return
		escena.queue_free()
		await process_frame
	quit(0)
