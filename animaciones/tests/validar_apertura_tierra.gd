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
	for i in range(6):
		pulsar(KEY_D if i % 2 == 0 else KEY_ENTER)
		await process_frame
		assert(escena.paso == i + 1)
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
	print("Apertura Tierra: diálogos, controles, error y destino configurable OK")
	quit()
