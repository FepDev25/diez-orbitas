extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var level = load("res://scenes/neotera_mvp.tscn").instantiate()
	root.add_child(level)
	level.set_physics_process(false)
	level.player.set_physics_process(false)
	level.lines.clear()
	level._update_dialog()
	level.player.position = Vector2(790, 160)
	level.phase = 1
	level.boss_clock = 2.5
	level.queue_redraw()
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../docs/niveles/evidencias/cineria-neotera/vox_exoesqueleto.png")
	quit()
