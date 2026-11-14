extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var level = load("res://misiones_08_09/tierra_silente.tscn").instantiate()
	root.add_child(level)
	level.set_physics_process(false)
	level.nico.set_physics_process(false)
	level.dialogo = ""
	level.dialogo_restante.clear()
	level.texto.text = ""
	level.nico.position = Vector2(125, 160)
	level._physics_process(0.0)
	level.queue_redraw()
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../docs/niveles/evidencias/tierra_silente/filtro_refugio_v1.png")
	level.queue_free()
	await process_frame
	quit()
