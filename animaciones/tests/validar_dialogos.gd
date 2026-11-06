extends SceneTree

const DIALOGUE = preload("res://scripts/dialogo_breve.gd")
var checks := 0
var failures := 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(text)

func review(room: Node) -> void:
	var dialog: CanvasLayer
	for child in room.get_children():
		if child.get_script() == DIALOGUE: dialog = child
	check(is_instance_valid(dialog), "Diálogo presente")
	if not is_instance_valid(dialog): return
	var font = ThemeDB.fallback_font
	for entry in dialog.lines:
		var lines = str(entry[1]).split("\n")
		check(lines.size() <= 2, "Máximo dos líneas en el cuadro")
		for line in lines:
			check(font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x <= 298, "Texto cabe: " + line)
	# Cerrar mediante el mismo evento que utiliza el jugador.
	for i in range(dialog.lines.size()):
		var event := InputEventKey.new()
		event.keycode = KEY_E
		event.pressed = true
		Input.parse_input_event(event)
		await process_frame
	await process_frame

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/oficina.tscn")
	await scene_changed
	var room = current_scene
	await physics_frame
	for data in [[155, false], [302, false], [395, false], [553, false], [155, true]]:
		room.player.position = Vector2(data[0], 144)
		if data[1]: room.state["contract_complete"] = true
		room.interact()
		await review(room)
	change_scene_to_file("res://scenes/ferruna_sala_01.tscn")
	await scene_changed
	room = current_scene
	await physics_frame
	room.player.position = Vector2(105, 144)
	room.interact()
	await review(room)
	room.carried_state["contract_complete"] = true
	room.interact()
	await review(room)
	change_scene_to_file("res://scenes/ferruna_sala_04.tscn")
	await scene_changed
	room = current_scene
	await physics_frame
	room.boss.restore_defeated()
	room.show_brakk()
	room.player.position = room.brakk.position + Vector2(20, 0)
	room.interact()
	await review(room)
	print("Diálogos: %d comprobaciones, %d fallos" % [checks, failures])
	quit(0 if failures == 0 else 1)
