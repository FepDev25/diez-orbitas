extends SceneTree

var failures := 0

func check(ok: bool, text: String) -> void:
	if not ok:
		failures += 1
		push_error(text)

func tap() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_D
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventKey.new()
	event.keycode = KEY_D
	Input.parse_input_event(event)
	await process_frame

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/oficina.tscn")
	await scene_changed
	var office = current_scene
	await physics_frame
	office.player.position = Vector2(130, 144)
	await tap()
	check(office.npcs["Mara"].flip_h and not office.player.sprite.flip_h, "Mara mira a la izquierda")
	await tap()
	await tap()
	await tap()
	office.player.position = Vector2(180, 144)
	await tap()
	check(not office.npcs["Mara"].flip_h and office.player.sprite.flip_h, "Mara mira a la derecha")
	for i in range(3): await tap()
	for data in [["Ena", 302, 1], ["Rusk", 395, 1], ["Bixo", 553, 2]]:
		for side in [-1, 1]:
			office.player.position = Vector2(data[1] + side * 20, 144)
			await tap()
			check(office.npcs[data[0]].flip_h == (side < 0), "%s mira a Nico" % data[0])
			for i in range(data[2]): await tap()
	change_scene_to_file("res://scenes/ferruna_sala_01.tscn")
	await scene_changed
	var room = current_scene
	await physics_frame
	room.player.position = Vector2(105, 144)
	await tap()
	check(room.dorna.flip_h, "Dorna mira a la izquierda")
	for i in range(3): await tap()
	room.player.position = Vector2(150, 144)
	await tap()
	check(not room.dorna.flip_h, "Dorna mira a la derecha")
	print("Miradas: 10 comprobaciones, %d fallos" % failures)
	quit(0 if failures == 0 else 1)
