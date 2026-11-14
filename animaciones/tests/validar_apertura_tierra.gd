extends SceneTree

func _initialize() -> void:
	call_deferred("probar")

func pulsar(tecla: Key) -> void:
	var evento := InputEventKey.new()
	evento.keycode = tecla
	evento.pressed = true
	Input.parse_input_event(evento)

func probar() -> void:
	var escena = load("res://scenes/apertura_tierra.tscn").instantiate()
	root.add_child(escena)
	current_scene = escena
	await process_frame
	assert(escena.destino == "res://scenes/oficina.tscn")
	assert(ResourceLoader.exists(escena.destino, "PackedScene"))
	assert(escena.get_node("Nico").animation == &"idle")
	assert(escena.CALLE.get_size() == Vector2(320, 180))
	await captura("apertura_inicial.png")
	for i in range(6):
		pulsar(KEY_D if i % 2 == 0 else KEY_ENTER)
		await process_frame
		assert(escena.paso == i + 1)
		if i == 0:
			await create_timer(2.1).timeout
			assert(is_equal_approx(escena.persiana, 60.0))
			await captura("apertura_tienda_cerrada.png")
	escena.destino = "res://escena_inexistente.tscn"
	pulsar(KEY_D)
	await process_frame
	assert(escena.error_salida and not escena.saliendo)
	assert(current_scene == escena)
	escena.destino = "res://scenes/entrada.tscn"
	pulsar(KEY_ENTER)
	await process_frame
	await process_frame
	assert(current_scene.scene_file_path == "res://scenes/entrada.tscn")
	assert(change_scene_to_file("res://scenes/apertura_tierra.tscn") == OK)
	await process_frame
	await process_frame
	for i in range(7):
		pulsar(KEY_D)
		await process_frame
	await process_frame
	assert(current_scene.scene_file_path == "res://scenes/oficina.tscn")
	print("Apertura Tierra: teclado completo, cierre, error, destino configurable y Oficina OK")
	quit()

func captura(nombre: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var imagen := root.get_texture().get_image()
	assert(imagen.save_png("/tmp/opencode/" + nombre) == OK)
