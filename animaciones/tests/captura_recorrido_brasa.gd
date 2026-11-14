extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var level = load("res://misiones_08_09/ultima_brasa.tscn").instantiate()
	root.add_child(level)
	level.set_physics_process(false)
	level.nico.set_physics_process(false)
	level.dialogo = ""
	level.dialogo_restante.clear()
	level.texto.text = ""
	for data in [[125, "recorrido_v1_estacion.png"], [480, "recorrido_v1_desierto.png"], [800, "recorrido_v1_deposito.png"]]:
		level.nico.position = Vector2(data[0], 160)
		level._physics_process(0.0)
		level.queue_redraw()
		await create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../docs/niveles/evidencias/ultima_brasa/" + data[1])
	level.queue_free()
	await process_frame
	quit()
