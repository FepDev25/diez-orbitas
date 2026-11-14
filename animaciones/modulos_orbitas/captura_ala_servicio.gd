extends SceneTree
# Posiciones, victoria y tiempo preparados para inspección visual; D es real.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	var level = load("res://modulos_orbitas/heliade.tscn").instantiate()
	root.add_child(level)
	await physics_frame
	level.set_physics_process(false)
	level.player.set_physics_process(false)
	level.boss_health = 0
	level.captured = true
	level.switches = [true, true]
	level.player.health = 2
	level.elapsed = 0.9
	level.player.position = Vector2(1300, 160)
	level._physics_process(0.0)
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/opencode/heliade_ala_rayo.png")
	level.player.position = Vector2(1430, 160)
	level.queue_redraw()
	for i in 5: await process_frame
	var e := InputEventKey.new()
	e.keycode = KEY_D
	e.pressed = true
	Input.parse_input_event(e)
	for i in 5: await process_frame
	level._physics_process(0.0)
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	if not level.ala_suministro or root.get_texture().get_image().save_png("/tmp/opencode/heliade_ala_suministro.png") != OK:
		printerr("Fallo captura del ala")
		quit(1)
		return
	level.queue_free()
	await process_frame
	quit(0)
