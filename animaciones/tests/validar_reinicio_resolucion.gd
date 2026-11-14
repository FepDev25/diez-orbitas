extends SceneTree


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	if change_scene_to_file("res://scenes/ferruna_sala_01.tscn") != OK:
		push_error("No se pudo cargar S1")
		quit(1)
		return
	await scene_changed
	var room = current_scene
	await process_frame
	room.carried_state = {"accepted": true, "contract_complete": true, "brakk_captured": true, "cargo_recovered": true}
	var before: Dictionary = room.carried_state.duplicate(true)
	var event := InputEventKey.new()
	event.keycode = KEY_R
	event.physical_keycode = KEY_R
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	if room.carried_state != before or not room.notice.contains("Dorna"):
		push_error("R ha borrado la resolución o no indica cómo regresar")
		quit(1)
		return
	print("Reinicio tras resolución: estado conservado y aviso visible")
	quit(0)
