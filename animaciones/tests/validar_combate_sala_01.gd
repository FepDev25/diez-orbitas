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
	await key(code, true)
	await key(code, false)

func key(code: int, pressed: bool) -> void:
	code = preload("res://tests/controles_prueba.gd").actual(code)
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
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
	await tap(KEY_K)
	check(room.guard.health == 3, "Disparo fuera de alcance no alcanza")
	room.player.position = Vector2(540, 144)
	room.guard.position = Vector2(620, 144)
	room.guard.set_physics_process(false)
	await frames(30)
	room.player.sprite.flip_h = true
	await tap(KEY_K)
	check(room.guard.health == 3, "Disparo hacia atrás no alcanza")
	await frames(30)
	room.player.sprite.flip_h = false
	var wall := StaticBody2D.new()
	var collision := CollisionShape2D.new()
	var wall_shape := RectangleShape2D.new()
	wall_shape.size = Vector2(8, 32)
	collision.shape = wall_shape
	wall.add_child(collision)
	wall.position = Vector2(580, 119)
	room.add_child(wall)
	await frames(3)
	await tap(KEY_K)
	check(room.guard.health == 3 and room.player.shot_length < 30, "Terreno bloquea tanto disparo como trazo")
	wall.queue_free()
	await frames(30)
	await tap(KEY_K)
	check(room.guard.health == 3, "Guardia bloquea disparos durante patrulla")
	await frames(30)
	room.guard.set_state("recovery")
	await tap(KEY_K)
	check(room.guard.health == 2 and room.guard.state == "hurt", "Disparo con tecla causa daño y reacción")
	await tap(KEY_K)
	check(room.guard.health == 2, "Cadencia impide disparos instantáneos repetidos")
	await frames(30)
	room.guard.set_state("recovery")
	await tap(KEY_K)
	await frames(30)
	room.guard.set_state("recovery")
	await tap(KEY_K)
	check(room.guard.health == 0 and room.guard.state == "defeat", "Tres disparos desarman al guardia")
	await frames(75)
	check(room.guard.sprite.animation == &"defeat" and room.guard.sprite.frame == 7 and not room.guard.sprite.is_playing(), "Caída completa de ocho frames permanece en pose final")
	await tap(KEY_K)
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
	var start_x = room.player.position.x
	await key(KEY_L, true)
	await frames(3)
	check(room.player.crouching and room.player.sprite.animation == &"dodge" and room.player.sprite.frame == 2, "L mantiene postura agachada")
	check(absf(room.player.position.x - start_x) < 0.1, "Agacharse sin dirección no desplaza")
	check(room.player.dodge_time > 0 and not room.player.receive_hit(), "Protección inicial temporal conservada")
	await key(KEY_D, true)
	await frames(8)
	check(room.player.position.x > start_x + 3 and is_equal_approx(room.player.velocity.x, room.player.CROUCH_SPEED), "L con derecha desplaza agachado")
	await key(KEY_D, false)
	start_x = room.player.position.x
	await key(KEY_A, true)
	await frames(8)
	check(room.player.position.x < start_x - 3 and room.player.sprite.flip_h, "L con izquierda cambia dirección")
	await key(KEY_A, false)
	var previous_jumps = room.player.jumps
	await tap(KEY_J)
	await tap(KEY_K)
	check(room.player.jumps == previous_jumps and room.player.shot_cooldown <= 0, "Agachado no salta ni dispara")
	await key(KEY_L, false)
	await frames(2)
	check(not room.player.crouching, "Soltar L termina postura")
	await frames(25)
	check(room.player.receive_hit() and room.player.health == 1, "Daño vuelve tras protección inicial")
	await frames(65)
	check(room.player.receive_hit() and room.player.health == 0 and not room.player.active, "Derrota detiene a Nico")
	await tap(KEY_R)
	await frames(3)
	check(room.player.active and room.player.health == 3 and room.guard.health == 3, "R permite reintentar")
	print("Combate S1: %d comprobaciones, %d fallos" % [checks, failures])
	quit(0 if failures == 0 else 1)
