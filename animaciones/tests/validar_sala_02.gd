extends SceneTree

var failures: Array[String] = []
var checks := 0
var room: Node2D

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		push_error(message)

func key(code: int, pressed: bool) -> void:
	code = preload("res://tests/controles_prueba.gd").actual(code)
	var event = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	await process_frame

func tap(code: int) -> void:
	await key(code, true)
	await key(code, false)

func frames(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func move_to(x: float, code: int, limit: int = 250) -> bool:
	await key(code, true)
	for i in range(limit):
		if (code == KEY_D and room.player.position.x >= x) or (code == KEY_A and room.player.position.x <= x):
			await key(code, false)
			return true
		await frames(1)
	await key(code, false)
	check(false, "No alcanza x=%s: %s" % [x, room.player.position])
	return false

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/ferruna_sala_02.tscn")
	await scene_changed
	room = current_scene
	await frames(5)
	check(room.get_node("Terreno") is TileMapLayer and room.get_node("Terreno").tile_set.tile_size == Vector2i(16, 16), "Terreno editable 16px")
	check(room.player.is_on_floor() and absf(room.player.position.y - 320) < 0.2, "Entrada inferior segura")
	check(room.lift is AnimatableBody2D and room.lift.position.y == 320, "Ascensor físico en estación inferior")
	check(not room.interact(), "No activar desde lejos")
	await move_to(160, KEY_D)
	await frames(4)
	check(room.player.is_on_floor() and absf(room.player.position.y - room.lift.position.y) < 0.2, "Nico aborda plataforma con teclado")
	await tap(KEY_E)
	await frames(6)
	check(room.lift.is_moving() and room.lift.target_y == 144, "E inicia subida")
	check(not room.interact(), "Ignora órdenes durante movimiento")
	await frames(230)
	check(not room.lift.is_moving() and absf(room.lift.position.y - 144) < 0.1, "Llega al rellano superior")
	check(room.player.is_on_floor() and absf(room.player.position.y - 144) < 1, "Plataforma transporta a Nico hasta arriba")
	check(room.camera.position.y == 90, "Cámara sigue ascenso con límite entero")
	await move_to(230, KEY_D)
	await frames(4)
	check(room.player.is_on_floor() and absf(room.player.position.y - 144) < 0.2, "Sale a rellano superior")
	# Preparar una plataforma ausente para probar la llamada desde el rellano.
	room.lift.target_y = 320
	await frames(230)
	await move_to(208, KEY_A)
	await tap(KEY_E)
	await frames(230)
	check(not room.lift.is_moving() and absf(room.lift.position.y - 144) < 0.1, "Panel superior llama ascensor desde abajo")
	check(room.player.is_on_floor() and absf(room.player.position.y - 144) < 0.2, "Llamada no desplaza a Nico en el rellano")
	await move_to(280, KEY_D)
	await frames(2)
	check(not room.completed and current_scene == room, "Rellano no completa contrato antes de salida")
	await move_to(160, KEY_A)
	await frames(3)
	check(room.player.is_on_floor() and absf(room.player.position.y - 144) < 0.2, "Aborda desde arriba")
	await tap(KEY_E)
	await frames(230)
	check(not room.lift.is_moving() and absf(room.lift.position.y - 320) < 0.1, "Ascensor baja")
	check(room.player.is_on_floor() and absf(room.player.position.y - 320) < 1, "Plataforma transporta a Nico al bajar")
	await move_to(100, KEY_A)
	await frames(4)
	check(room.player.is_on_floor() and absf(room.player.position.y - 320) < 0.2, "Sale al piso inferior")
	room.lift.target_y = 144
	await frames(230)
	await tap(KEY_E)
	await frames(230)
	check(not room.lift.is_moving() and absf(room.lift.position.y - 320) < 0.1, "Panel inferior llama ascensor desde arriba")
	await move_to(160, KEY_D)
	await frames(3)
	await tap(KEY_E)
	await frames(35)
	var previous_jumps = room.player.jumps
	await tap(KEY_J)
	await frames(2)
	check(room.player.jumps == previous_jumps + 1, "Salto desde plataforma en movimiento")
	await frames(90)
	check(room.player.is_on_floor() and absf(room.player.position.y - room.lift.position.y) < 1, "Aterriza de nuevo sobre ascensor móvil")
	await tap(KEY_R)
	await frames(5)
	check(absf(room.player.position.x - 48) < 1 and absf(room.player.position.y - 320) < 1 and absf(room.lift.position.y - 320) < 0.1, "R desde plataforma móvil reinicia sin arrastrar a Nico")
	room.player.position = Vector2(160, 350)
	room.player.health = 2
	await frames(3)
	check(room.falls == 1 and room.player.health == 2 and room.player.position.x < 70, "Caída recupera apoyo sin restaurar salud")
	await tap(KEY_R)
	await frames(4)
	check(room.player.health == 3 and absf(room.lift.position.y - 320) < 0.1 and not room.completed, "R reinicia prueba de S2: salud=%s, y=%s, completada=%s" % [room.player.health, room.lift.position.y, room.completed])
	# Estado temporal entre escenas: no es persistencia de campaña.
	room.player.health = 2
	room.state_from_s1 = {"guard_health": 0, "guard_position": Vector2(610, 144)}
	await key(KEY_A, true)
	for i in range(80):
		await frames(1)
		if current_scene != room: break
	await key(KEY_A, false)
	check(current_scene.scene_file_path == "res://scenes/ferruna_sala_01.tscn", "Caminar por izquierda vuelve a S1")
	var s1 = current_scene
	await frames(3)
	check(s1.player.health == 2 and s1.guard.health == 0 and s1.gate_open and s1.guard.sprite.frame == 7, "Regreso conserva salud, guardia caído y compuerta")
	await key(KEY_D, true)
	for i in range(80):
		await frames(1)
		if current_scene != s1: break
	await key(KEY_D, false)
	check(current_scene.scene_file_path == "res://scenes/ferruna_sala_02.tscn", "Salida de S1 conecta con S2")
	await frames(3)
	check(current_scene.player.health == 2, "Salud se conserva al cruzar a S2")
	print("Sala 02: %d comprobaciones, %d fallos" % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
