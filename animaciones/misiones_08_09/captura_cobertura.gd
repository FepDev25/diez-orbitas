extends SceneTree

# Posiciones preparadas para observar el indicador; no es un recorrido jugable.
func _initialize() -> void:
	call_deferred("capturar")

func capturar() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	for nombre in ["tierra_silente", "ultima_brasa"]:
		var escena = load("res://misiones_08_09/" + nombre + ".tscn").instantiate()
		root.add_child(escena)
		await process_frame
		while escena.dialogo != "": escena.siguiente_dialogo()
		escena.nico.position = Vector2(477, 160)
		escena.enemigos[1].vida = 0
		var enemigo: Dictionary = escena.enemigos[0]
		enemigo.x = 509
		enemigo.base = 509
		enemigo.estado = 2
		enemigo.dir = -1
		enemigo.reloj = 0
		for i in 5: await physics_frame
		await RenderingServer.frame_post_draw
		if escena.cobertura_tiempo <= 0 or root.get_texture().get_image().save_png("/tmp/opencode/" + nombre + "_cobertura.png") != OK:
			printerr("Sin captura de cobertura: ", nombre)
			quit(1)
			return
		escena.queue_free()
		await process_frame
	quit(0)
