extends SceneTree

var failures: Array[String] = []
var checks := 0
var room: Node2D

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures.append(text)
		push_error(text)

func frames(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func key(code: int, pressed: bool) -> void:
	var event = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	await process_frame

func tap(code: int) -> void:
	await key(code, true)
	await key(code, false)

func scene_path(path: String, limit: int = 160) -> bool:
	for i in range(limit):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path: return true
		await frames(1)
	check(false, "No carga escena " + path)
	return false

func boss_state(value: String, limit: int = 500) -> bool:
	for i in range(limit):
		if room.boss.state == value: return true
		await frames(1)
	check(false, "No alcanza estado " + value)
	return false

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/ferruna_sala_03.tscn")
	await scene_changed
	room = current_scene
	await frames(5)
	# Posición de preparación: comprobar que el cargamento no se recoge antes de capturar.
	room.player.position = Vector2(544, 144)
	await frames(3)
	await tap(KEY_E)
	check(not room.carried_state.get("cargo_recovered", false) and room.get_node("Cargamento").visible, "No recuperar cargamento antes de capturar")
	room.carried_state["brakk_captured"] = true
	room.carried_state["boss_health"] = 5
	await tap(KEY_E)
	check(not room.carried_state.get("contract_complete", false), "Captura inconsistente sin desactivar no permite recuperar")
	room.carried_state.erase("brakk_captured")
	room.carried_state.erase("boss_health")
	await key(KEY_D, true)
	await scene_path("res://scenes/ferruna_sala_04.tscn")
	await key(KEY_D, false)
	room = current_scene
	await frames(4)
	check(not room.interact() and not room.carried_state.get("brakk_captured", false), "No capturar antes de desactivar")
	# Enfrentamiento completo mediante teclado, sin inyectar posiciones en S4.
	await boss_state("recovery")
	await key(KEY_SHIFT, true)
	await key(KEY_D, true)
	await tap(KEY_J)
	for i in range(100):
		if room.player.position.x >= room.boss.position.x + 55: break
		await frames(1)
	await key(KEY_D, false)
	await key(KEY_SHIFT, false)
	await key(KEY_A, true)
	await frames(3)
	await key(KEY_A, false)
	await boss_state("exposed")
	for i in range(5):
		await tap(KEY_K)
		await frames(27)
	check(room.boss.health == 0 and room.boss.state == "deactivate", "Combate completo por teclado desactiva máquina")
	check(not room.carried_state.get("brakk_captured", false) and not room.carried_state.get("contract_complete", false), "Derrotar máquina no captura ni termina contrato automáticamente")
	await frames(70)
	check(is_instance_valid(room.brakk) and room.brakk.animation == &"idle", "Brakk aparece al terminar desactivación")
	check(absf(room.player.position.x - room.brakk.position.x) <= 32, "Nico junto a Brakk para captura")
	await tap(KEY_E)
	await frames(3)
	check(room.carried_state.get("brakk_captured", false) and room.brakk.animation == &"idle", "E inicia rendición antes de la animación")
	check(not room.carried_state.get("contract_complete", false), "Captura sola no completa contrato")
	check(not room.player.is_physics_processing(), "El diálogo de rendición bloquea el movimiento")
	await tap(KEY_E)
	await tap(KEY_E)
	check(room.player.is_physics_processing(), "Finalizar diálogo devuelve el control")
	check(room.brakk.animation == &"capture", "Rendición visible después del diálogo")
	await frames(50)
	check(room.brakk.frame == 3 and not room.brakk.is_playing(), "Rendición termina y conserva pose")
	await key(KEY_A, true)
	await tap(KEY_J)
	await scene_path("res://scenes/ferruna_sala_03.tscn", 250)
	await key(KEY_A, false)
	room = current_scene
	await frames(4)
	check(room.carried_state.get("brakk_captured", false) and not room.carried_state.get("contract_complete", false), "Captura sobrevive regreso a depósito")
	await key(KEY_A, true)
	for i in range(100):
		if room.player.position.x <= 550: break
		await frames(1)
	await key(KEY_A, false)
	await tap(KEY_E)
	check(room.carried_state.get("cargo_recovered", false) and room.carried_state.get("contract_complete", false), "E recupera núcleos y resuelve contrato")
	check(not room.get_node("Cargamento").visible, "Cargamento recogido deja de verse")
	await tap(KEY_E)
	check(room.carried_state.get("contract_complete", false), "Interacción repetida conserva resolución")
	await key(KEY_D, true)
	await scene_path("res://scenes/ferruna_sala_04.tscn", 150)
	await key(KEY_D, false)
	room = current_scene
	await frames(4)
	check(room.carried_state.get("contract_complete", false) and room.carried_state.get("brakk_captured", false), "Resolución se conserva al volver a S4")
	check(room.boss.health == 0 and is_instance_valid(room.brakk) and room.brakk.frame == 3, "Regreso conserva máquina y Brakk resueltos")
	# Preparación de posición para comprobar propagación de estado por S2 y S1.
	room.player.position.x = 16
	await key(KEY_A, true)
	await scene_path("res://scenes/ferruna_sala_03.tscn")
	await key(KEY_A, false)
	room = current_scene
	await frames(3)
	check(room.carried_state.get("contract_complete", false) and not room.get_node("Cargamento").visible, "Cargamento permanece recogido al volver al depósito")
	room.player.position.x = 20
	await key(KEY_A, true)
	await scene_path("res://scenes/ferruna_sala_02.tscn")
	await key(KEY_A, false)
	room = current_scene
	room.player.position = Vector2(20, 320)
	await key(KEY_A, true)
	await scene_path("res://scenes/ferruna_sala_01.tscn")
	await key(KEY_A, false)
	room = current_scene
	await frames(3)
	check(room.carried_state.get("contract_complete", false), "Estado resuelto llega a S1 pasando por S2")
	await key(KEY_D, true)
	await scene_path("res://scenes/ferruna_sala_02.tscn")
	await key(KEY_D, false)
	room = current_scene
	room.player.position = Vector2(298, 144)
	await key(KEY_D, true)
	await scene_path("res://scenes/ferruna_sala_03.tscn")
	await key(KEY_D, false)
	room = current_scene
	await frames(3)
	check(room.carried_state.get("contract_complete", false) and not room.get_node("Cargamento").visible, "Resolución sobrevive ida y vuelta S1–S2–S3")
	room.player.position.x = 610
	await key(KEY_D, true)
	await scene_path("res://scenes/ferruna_sala_04.tscn")
	await key(KEY_D, false)
	room = current_scene
	await tap(KEY_R)
	await frames(4)
	check(room.boss.health == 5 and not room.carried_state.get("brakk_captured", false) and not room.carried_state.get("contract_complete", false), "Reiniciar jefe invalida resolución anterior")
	print("Resolución Ferruna: %d comprobaciones, %d fallos" % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
