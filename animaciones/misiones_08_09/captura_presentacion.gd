extends SceneTree

# Capturas de inspección visual: posiciones y estados preparados, no gameplay completo.
func _initialize() -> void:
	call_deferred("capturar")

func capturar() -> void:
	for nombre in ["tierra_silente", "ultima_brasa"]:
		var escena = load("res://misiones_08_09/" + nombre + ".tscn").instantiate()
		root.add_child(escena)
		await process_frame
		while escena.dialogo != "": escena.siguiente_dialogo()
		escena.set_physics_process(false)
		escena.nico.set_physics_process(false)
		escena.nico.position = Vector2(410, 160)
		escena.enemigos[0].x = 455
		escena.enemigos[0].dir = -1
		for estado in [0, 1, 2, 4]:
			escena.enemigos[0].estado = estado
			escena._physics_process(0.0)
			for i in 5: await process_frame
			root.get_texture().get_image().save_png("/tmp/opencode/" + nombre + "_enemigo_v2_" + str(estado) + ".png")
		escena.queue_free()
		await process_frame
	quit()
