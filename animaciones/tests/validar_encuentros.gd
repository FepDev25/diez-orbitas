extends SceneTree

var failures := 0
var checks := 0
var room: Node2D

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(text)

func frames(n: int) -> void:
	for i in range(n):
		await physics_frame
		await process_frame

func tap(code: int) -> void:
	code = preload("res://tests/controles_prueba.gd").actual(code)
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventKey.new()
	event.keycode = code
	Input.parse_input_event(event)
	await process_frame

func key(code: int, pressed: bool) -> void:
	code = preload("res://tests/controles_prueba.gd").actual(code)
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	await process_frame

func fight(enemy: Node2D) -> void:
	# Solo se prepara el punto de entrada: ataques y esquivas usan teclado.
	room.player.position = enemy.position + Vector2(-42, 0)
	await frames(3)
	await key(KEY_D, true)
	await frames(3)
	await key(KEY_D, false)
	await tap(KEY_K)
	check(enemy.health == 3, "Blindaje evita matar de lejos")
	for cycle in range(3):
		for i in range(240):
			if enemy.state == "anticipation" and enemy.timer < 0.30: break
			await frames(1)
		check(enemy.state == "anticipation", "Enemigo anuncia ataque %d" % cycle)
		await tap(KEY_J)
		for i in range(120):
			if enemy.state == "recovery" and room.player.is_on_floor(): break
			await frames(1)
		check(enemy.state == "recovery" and room.player.active, "Ventana alcanzable tras esquiva %d" % cycle)
		await tap(KEY_K)
		await frames(3)
		check(enemy.health == 2 - cycle, "Un impacto tras apertura %d" % cycle)
		if cycle < 2:
			await key(KEY_A, true)
			await frames(16)
			await key(KEY_A, false)
			await key(KEY_D, true)
			await frames(3)
			await key(KEY_D, false)
	check(room.player.health > 0, "Nico sobrevive al encuentro")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/ferruna_sala_01.tscn")
	await scene_changed
	room = current_scene
	await frames(5)
	await fight(room.guard)
	change_scene_to_file("res://scenes/ferruna_sala_03.tscn")
	await scene_changed
	room = current_scene
	await frames(5)
	await fight(room.automata)
	print("Encuentros: %d comprobaciones, %d fallos (posición inicial preparada; teclado después)" % [checks, failures])
	quit(0 if failures == 0 else 1)
