extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/entrada.tscn")
	await scene_changed
	await process_frame
	var menu = current_scene
	if get_root().gui_get_focus_owner() != menu.start_button:
		push_error("Comenzar no tiene foco inicial")
		quit(1)
		return
	var down := InputEventKey.new()
	down.keycode = KEY_DOWN
	down.pressed = true
	Input.parse_input_event(down)
	await process_frame
	down = InputEventKey.new()
	down.keycode = KEY_DOWN
	Input.parse_input_event(down)
	await process_frame
	var gallery: Control = get_root().gui_get_focus_owner()
	if gallery == menu.start_button or menu.start_button.get_rect().intersects(gallery.get_rect()):
		push_error("Foco o disposición del menú incorrectos")
		quit(1)
		return
	menu.start_button.grab_focus()
	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	key.pressed = true
	Input.parse_input_event(key)
	await process_frame
	key = InputEventKey.new()
	key.keycode = KEY_ENTER
	Input.parse_input_event(key)
	for i in range(10):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path.ends_with("apertura_tierra.tscn"): break
	if not is_instance_valid(current_scene) or not current_scene.scene_file_path.ends_with("apertura_tierra.tscn"):
		push_error("Enter no inicia la apertura")
		quit(1)
		return
	print("Entrada: foco inicial y comienzo con teclado verificados")
	quit(0)
