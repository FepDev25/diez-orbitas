extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var level = load("res://misiones_06_07/dominio_aureo.tscn").instantiate()
	root.add_child(level)
	level.set_physics_process(false)
	level.talk.clear()
	level.x = 105
	level.y = 148
	level.update_view()
	level.queue_redraw()
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../docs/niveles/evidencias/dominio_aureo/altavoz_v1.png")
	level.queue_free()
	await process_frame
	quit()
