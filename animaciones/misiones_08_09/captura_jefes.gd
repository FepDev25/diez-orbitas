extends SceneTree

func _initialize() -> void:
	call_deferred("capturar")

func capturar() -> void:
	for nombre in ["tierra_silente", "ultima_brasa"]:
		var escena = load("res://misiones_08_09/" + nombre + ".tscn").instantiate()
		root.add_child(escena)
		await process_frame
		while escena.dialogo != "": escena.siguiente_dialogo()
		for enemigo in escena.enemigos: enemigo.vida = 0
		escena.nico.position = Vector2(760, 160)
		escena.jefe_activo = true
		escena.set_physics_process(false)
		escena.nico.set_physics_process(false)
		for estado in [["aviso", 1, 0.9, 852], ["embestida", 0, 1.55, 805], ["apertura", 1, 2.4, 852]]:
			escena.patron = estado[1]
			escena.jefe_reloj = estado[2]
			escena.jefe_x = estado[3]
			escena._physics_process(0.0)
			for i in 5: await process_frame
			root.get_texture().get_image().save_png("/tmp/opencode/" + nombre + "_jefe_" + estado[0] + ".png")
		escena.queue_free()
		await process_frame
	quit()
