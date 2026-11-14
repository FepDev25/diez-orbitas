extends SceneTree

var level: Node
func tap() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_D
	event.pressed = true
	Input.parse_input_event(event)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	level = load("res://scenes/neotera_mvp.tscn").instantiate()
	root.add_child(level)
	await process_frame
	level.lines.clear()
	level._update_dialog()
	assert(not level.security_released and level.security_gate.collision_layer == 1)
	level.player.position = Vector2(700, 160)
	tap()
	await process_frame
	assert(not level.security_released, "El dron protege la consola")
	level.lines.clear()
	level._update_dialog()
	level.drone_hp = 0
	level.player.position = Vector2(650, 160)
	tap()
	await process_frame
	assert(not level.security_released, "La consola exige proximidad")
	level.player.position = Vector2(700, 90)
	tap()
	await process_frame
	assert(not level.security_released, "La consola exige proximidad vertical")
	level.player.position = Vector2(700, 160)
	tap()
	await process_frame
	assert(level.security_released and level.security_gate.collision_layer == 0, "D desbloquea el acceso")
	print("Consola Neotera: protección, proximidad y liberación verificadas")
	quit()
