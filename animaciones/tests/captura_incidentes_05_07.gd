extends SceneTree

# Inspección visual de las decisiones antes y después de pulsar D.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode")
	for number in [5, 6, 7]:
		var trip = load("res://scenes/viajes_contratos.tscn").instantiate()
		trip.contrato = number
		root.add_child(trip)
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/opencode/viaje_%d_opcion.png" % number)
		var e := InputEventKey.new()
		e.keycode = KEY_D
		e.pressed = true
		Input.parse_input_event(e)
		for i in 5: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/opencode/viaje_%d_resultado.png" % number)
		trip.queue_free()
		await process_frame
	quit(0)
