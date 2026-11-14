extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene = load("res://mimesis/mimesis.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.dialogos.clear()
	scene.fase = "jefe"
	scene.jefe_vida = 3
	scene.x = 205
	scene._enemigo(scene.ROSTROS[0], Vector2(-16, -48))
	scene._interactuar()
	scene.dialogos.clear()
	scene.queue_redraw()
	scene.interfaz.queue_redraw()
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../docs/niveles/evidencias/mimesis/veyr_revelado.png")
	scene.fase = "ir_il"
	scene.enemigo.visible = false
	scene.iril.visible = true
	scene.queue_redraw()
	scene.interfaz.queue_redraw()
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../docs/niveles/evidencias/mimesis/iril_santuario.png")
	quit()
