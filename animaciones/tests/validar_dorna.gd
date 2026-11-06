extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func tap(code: int) -> void:
	if code == KEY_E: code = KEY_D # Interacción histórica, ahora D.
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	Input.parse_input_event(e)
	await process_frame
	e = InputEventKey.new()
	e.keycode = code
	e.pressed = false
	Input.parse_input_event(e)
	await process_frame

func run() -> void:
	change_scene_to_file("res://scenes/ferruna_sala_01.tscn")
	await scene_changed
	var room = current_scene
	await physics_frame
	room.player.position = Vector2(105, 144)
	await tap(KEY_E)
	var dialog = room.get_node_or_null("@CanvasLayer@3")
	# Buscar por tipo de script, no por nombre generado.
	for child in room.get_children():
		if child.get_script() == load("res://scripts/dialogo_breve.gd"): dialog = child
	if dialog == null or dialog.lines.size() != 3 or room.player.is_physics_processing():
		push_error("Dorna no abre diálogo o no bloquea movimiento")
		quit(1)
		return
	await tap(KEY_E)
	await tap(KEY_E)
	await tap(KEY_E)
	await process_frame
	if not room.player.is_physics_processing():
		push_error("El movimiento no se restauró")
		quit(1)
		return
	print("Dorna: diálogo, avance y recuperación del control verificados")
	quit(0)
