extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var level = load("res://mimesis/mimesis.tscn").instantiate()
	root.add_child(level)
	level.set_physics_process(false)
	level.dialogos.clear()
	level.fase = "ir_il"
	level.enemigo.visible = false
	level.iril.visible = true
	level.x = 90
	level.cuerpo.position = Vector2(90, 144)
	level.queue_redraw()
	level.interfaz.queue_redraw()
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../docs/niveles/evidencias/mimesis/memoria_v1.png")
	level.queue_free()
	await process_frame
	quit()
