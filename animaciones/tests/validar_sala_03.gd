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

func reach(x: float, limit: int = 300) -> bool:
	for i in range(limit):
		if room.player.position.x >= x: return true
		await frames(1)
	check(false, "No llega a x=%s; posición=%s" % [x, room.player.position])
	return false

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/ferruna_sala_03.tscn")
	await scene_changed
	room = current_scene
	await frames(5)
	check(room.get_node("Terreno") is TileMapLayer and room.get_node("Terreno").tile_set.tile_size == Vector2i(16, 16), "Terreno 16px editable")
	check(not room.get_node("Rieles").collision_enabled and room.background.depot, "Raíles sin colisión y fondo B")
	check(room.player.is_on_floor() and absf(room.player.position.y - 144) < 0.2, "Entrada segura")
	check(room.automata.sprite.offset == Vector2(-24, -39) and room.automata.health == 3, "Escala y anclaje del autómata")
	check(room.automata.sprite.scale == Vector2(1.25, 1.25) and room.automata.scale == Vector2.ONE, "Autómata ampliado visualmente sin escalar lógica")
	check(not room.interact(), "Cargamento no interactuable a distancia")
	await tap(KEY_K)
	check(room.automata.health == 3, "Disparo fuera de alcance no causa daño")
	# Ejercicio aislado del ataque, con posiciones preparadas solo para esta prueba.
	room.player.position = Vector2(410, 144)
	room.automata.position = Vector2(440, 144)
	await frames(3)
	check(room.automata.state == "anticipation" and room.player.health == 3, "Pinza anuncia antes del daño")
	await frames(48)
	check(room.player.health == 2, "Pinza causa un daño")
	check(not room.player.receive_hit(), "Invulnerabilidad impide daño repetido")
	await tap(KEY_R)
	await frames(4)
	check(room.player.health == 3 and room.automata.health == 3, "Reinicio restaura encuentro")
	# Recorrido completo mediante teclado, sin teletransportar entre obstáculos.
	await key(KEY_SHIFT, true)
	await key(KEY_D, true)
	await reach(164)
	await tap(KEY_J)
	await reach(205)
	await frames(30)
	await reach(270)
	await tap(KEY_J)
	await reach(315)
	await key(KEY_D, false)
	await key(KEY_SHIFT, false)
	await frames(45)
	check(room.player.position.x >= 300 and room.player.is_on_floor(), "Recorrido de escalón y pasarela con teclado")
	# Se avanza a un lugar con línea de fuego hacia el robot.
	await key(KEY_D, true)
	await reach(350)
	await key(KEY_D, false)
	await frames(4)
	await tap(KEY_K)
	check(room.automata.health == 3, "Autómata blindado resiste disparos frontales")
	await frames(30)
	room.automata.set_physics_process(false)
	for i in range(3):
		room.automata.set_state("recovery")
		await tap(KEY_K)
		await frames(30)
	check(room.automata.health == 0 and room.automata.state == "deactivate", "Tres aperturas preparadas desactivan el autómata")
	room.automata.set_physics_process(true)
	await frames(50)
	check(room.automata.sprite.frame == 4 and not room.automata.sprite.is_playing(), "Desactivación termina y queda apagado")
	await key(KEY_D, true)
	await reach(540)
	await key(KEY_D, false)
	await tap(KEY_E)
	check(room.notice_time > 0 and not room.completed, "Examinar cargamento no completa contrato")
	await key(KEY_D, true)
	await reach(600)
	await key(KEY_D, false)
	await frames(2)
	check(not room.completed and current_scene == room, "Antesala no completa contrato antes de salida")
	check(room.camera.position == Vector2(480, 90), "Cámara respeta límite derecho")
	# Preparar entrada de retorno, no se presenta como recorrido completo.
	room.player.position = Vector2(20, 144)
	room.player.health = 2
	room.carried_state = {"guard_health": 0, "guard_position": Vector2(610, 144)}
	await key(KEY_A, true)
	for i in range(100):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_02.tscn": break
		await frames(1)
	await key(KEY_A, false)
	check(is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_02.tscn", "Izquierda vuelve al rellano S2")
	var s2 = current_scene
	await frames(4)
	check(s2.player.health == 2 and absf(s2.player.position.y - 144) < 1 and s2.lift.position.y == 144, "Retorno llega arriba con salud y ascensor")
	await key(KEY_D, true)
	for i in range(100):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_03.tscn": break
		await frames(1)
	await key(KEY_D, false)
	check(is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_03.tscn", "Salida superior S2 conecta con S3")
	await frames(3)
	room = current_scene
	check(room.player.health == 2 and room.automata.health == 0 and room.automata.sprite.frame == 4, "Retorno conserva salud y autómata desactivado")
	# Transiciones forzadas desde posiciones de inspección para comprobar el estado entre tres salas.
	room.player.position = Vector2(20, 144)
	await key(KEY_A, true)
	for i in range(100):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_02.tscn": break
		await frames(1)
	await key(KEY_A, false)
	s2 = current_scene
	s2.player.position = Vector2(20, 320)
	await key(KEY_A, true)
	for i in range(100):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_01.tscn": break
		await frames(1)
	await key(KEY_A, false)
	var s1 = current_scene
	check(s1.guard.health == 0 and s1.player.health == 2, "Estado del guardia y salud sobrevive regreso a S1")
	await key(KEY_D, true)
	for i in range(100):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_02.tscn": break
		await frames(1)
	await key(KEY_D, false)
	s2 = current_scene
	s2.player.position = Vector2(298, 144)
	await key(KEY_D, true)
	for i in range(100):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_03.tscn": break
		await frames(1)
	await key(KEY_D, false)
	room = current_scene
	check(room.automata.health == 0 and room.player.health == 2, "Autómata desactivado persiste tras S3-S2-S1-S2-S3")
	await tap(KEY_R)
	await frames(3)
	check(room.player.health == 3 and room.automata.health == 3, "R reinicia S3")
	print("Sala 03: %d comprobaciones, %d fallos" % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
