extends SceneTree

var failures := 0
var checks := 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(text)

func key(code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	await process_frame

func frames(n: int) -> void:
	for i in range(n):
		await physics_frame
		await process_frame

func cross(pos: Vector2, direction: int, target: String, left: bool) -> void:
	var previous = current_scene
	previous.player.position = pos # Solo se prepara cada salida.
	await key(direction, true)
	for i in range(90):
		await frames(1)
		if is_instance_valid(current_scene) and current_scene != previous: break
	await key(direction, false)
	check(is_instance_valid(current_scene) and current_scene.scene_file_path.ends_with(target), "Transición a " + target)
	if is_instance_valid(current_scene) and current_scene != previous:
		check(current_scene.player.sprite.flip_h == left, "Orientación conservada al entrar en " + target)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/ferruna_sala_04.tscn")
	await scene_changed
	await frames(4)
	await cross(Vector2(16, 144), KEY_LEFT, "ferruna_sala_03.tscn", true)
	await cross(Vector2(20, 144), KEY_LEFT, "ferruna_sala_02.tscn", true)
	await cross(Vector2(20, 320), KEY_LEFT, "ferruna_sala_01.tscn", true)
	await cross(Vector2(772, 144), KEY_RIGHT, "ferruna_sala_02.tscn", false)
	await cross(Vector2(296, 144), KEY_RIGHT, "ferruna_sala_03.tscn", false)
	await cross(Vector2(612, 144), KEY_RIGHT, "ferruna_sala_04.tscn", false)
	print("Orientación entre salas: %d comprobaciones, %d fallos (salidas preparadas)" % [checks, failures])
	quit(0 if failures == 0 else 1)
