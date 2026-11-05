extends SceneTree

var room: Node2D
var failures := 0
var checks := 0

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(description)

func frames(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func tap(code: int) -> void:
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventKey.new()
	event.keycode = code
	event.pressed = false
	Input.parse_input_event(event)
	await process_frame

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/ferruna_sala_01.tscn")
	await scene_changed
	room = current_scene
	await frames(4)
	check(room.player.health == 3 and room.guard.health == 3, "Salud inicial")
	await tap(KEY_J)
	check(room.guard.health == 3, "Disparo fuera de alcance no alcanza")
	room.player.position = Vector2(540, 144)
	room.guard.position = Vector2(620, 144)
	room.guard.set_physics_process(false)
	await frames(30)
	room.player.sprite.flip_h = true
	await tap(KEY_J)
	check(room.guard.health == 3, "Disparo hacia atrás no alcanza")
	await frames(30)
	room.player.sprite.flip_h = false
	await tap(KEY_J)
	check(room.guard.health == 2 and room.guard.state == "hurt", "Disparo con tecla causa daño y reacción")
	await tap(KEY_J)
	check(room.guard.health == 2, "Cadencia impide disparos instantáneos repetidos")
	await frames(30)
	await tap(KEY_J)
	await frames(30)
	await tap(KEY_J)
	check(room.guard.health == 0 and room.guard.state == "defeat", "Tres disparos desarman al guardia")
	await frames(75)
	check(room.guard.sprite.animation == &"defeat" and room.guard.sprite.frame == 7 and not room.guard.sprite.is_playing(), "Caída completa de ocho frames permanece en pose final")
	await tap(KEY_J)
	check(room.guard.health == 0, "Guardia desarmado no recibe más daño")
	room.restart()
	await frames(4)
	check(room.guard.health == 3 and room.guard.state == "patrol" and room.player.health == 3, "Reinicio restaura combate")
	room.guard.set_physics_process(true)
	room.player.position = Vector2(590, 144)
	room.guard.position = Vector2(620, 144)
	await frames(2)
	check(room.guard.state == "anticipation" and room.player.health == 3, "Guardia anuncia antes de atacar")
	await frames(45)
	check(room.player.health == 2, "Estocada causa exactamente un daño")
	check(not room.player.receive_hit() and room.player.health == 2, "Invulnerabilidad evita daño repetido")
	await frames(65)
	room.guard.set_physics_process(false)
	room.player.position = Vector2(540, 144)
	await frames(3)
	await tap(KEY_K)
	check(room.player.dodge_time > 0 and not room.player.receive_hit(), "Esquiva terrestre protege")
	await frames(25)
	check(room.player.receive_hit() and room.player.health == 1, "Daño vuelve tras esquiva")
	await frames(65)
	check(room.player.receive_hit() and room.player.health == 0 and not room.player.active, "Derrota detiene a Nico")
	await tap(KEY_R)
	await frames(3)
	check(room.player.active and room.player.health == 3 and room.guard.health == 3, "R permite reintentar")
	print("Combate S1: %d comprobaciones, %d fallos" % [checks, failures])
	quit(0 if failures == 0 else 1)
