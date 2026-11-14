extends SceneTree

var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func frames(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func tap(code: int) -> void:
	if code == KEY_E: code = KEY_D # Interacción histórica, ahora D.
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	Input.parse_input_event(e)
	await process_frame
	e = InputEventKey.new()
	e.keycode = code
	e.pressed = false
	Input.parse_input_event(e)
	await process_frame

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/oficina.tscn")
	await scene_changed
	await frames(3)
	var room = current_scene
	# La nave no debe salir antes de aceptar el contrato.
	room.player.position.x = 680
	await tap(KEY_E)
	check(current_scene == room and not room.state.get("accepted", false), "Nave bloqueada antes del contrato")
	await tap(KEY_E)
	room.player.position.x = 155
	await tap(KEY_E)
	check(room.state.get("accepted", false), "Mara ofrece contrato")
	await tap(KEY_E)
	await tap(KEY_E)
	await tap(KEY_E)
	room.player.position.x = 680
	await tap(KEY_E)
	await frames(3)
	check(current_scene.scene_file_path.ends_with("hangar_transicion.tscn") and not current_scene.returning, "Nave inicia despegue")
	current_scene.elapsed = 4.95
	await frames(8)
	check(current_scene.scene_file_path.ends_with("viaje_ferruna.tscn"), "Despegue conecta con viaje de ida")
	room = current_scene
	check(room.state.get("accepted", false) and not room.returning, "Contrato pasa al viaje")
	var y: float = room.ship.position.y
	var up := InputEventKey.new()
	up.keycode = KEY_UP
	up.pressed = true
	Input.parse_input_event(up)
	await frames(5)
	up = InputEventKey.new()
	up.keycode = KEY_UP
	up.pressed = false
	Input.parse_input_event(up)
	check(room.ship.position.y < y, "Nave responde al teclado")
	room.time = 13.95 # Preparación de transición; las colisiones se comprueban aparte.
	await frames(8)
	room = current_scene
	check(room.scene_file_path.ends_with("aterrizaje_ferruna.tscn") and room.state.get("accepted", false), "Viaje conecta con aterrizaje y conserva contrato")
	room.elapsed = 4.95 # La secuencia completa tiene prueba independiente.
	await frames(8)
	room = current_scene
	check(room.scene_file_path.ends_with("ferruna_sala_01.tscn") and room.carried_state.get("accepted", false), "Viaje llega a mina con contrato")
	# Preparar resolución ya verificada en validar_resolucion_ferruna.gd.
	room.carried_state.merge({"boss_health": 0, "brakk_captured": true, "cargo_recovered": true, "contract_complete": true}, true)
	room.player.position = Vector2(105, 144)
	await tap(KEY_E)
	await tap(KEY_E)
	await tap(KEY_E)
	await frames(4)
	room = current_scene
	check(room.scene_file_path.ends_with("viaje_ferruna.tscn") and room.returning, "Dorna inicia viaje de regreso")
	room.time = 13.95
	await frames(8)
	room = current_scene
	check(room.scene_file_path.ends_with("hangar_transicion.tscn") and room.returning, "El regreso inicia aterrizaje en el hangar")
	room.elapsed = 4.95
	await frames(8)
	room = current_scene
	check(room.scene_file_path.ends_with("oficina.tscn") and room.state.get("contract_complete", false), "Regreso conserva resolución")
	room.player.position.x = 155
	await tap(KEY_E)
	check(room.state.get("paid", false), "Mara registra pago")
	await tap(KEY_E)
	await tap(KEY_E)
	await tap(KEY_E)
	await tap(KEY_E)
	await tap(KEY_E)
	check(room.state.get("campaign_completed", 0) == 1 and room.state.get("campaign_contract", 0) == 2 and room.state.get("accepted", false), "Pago no se repite y Mara ofrece Helíade")
	print("Vertical Ferruna: %d comprobaciones, %d fallos (transiciones preparadas)" % [checks, failures])
	quit(0 if failures == 0 else 1)
