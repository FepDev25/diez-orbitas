extends SceneTree

var failures: Array[String] = []
var checks := 0
var room: Node2D


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		push_error(message)


func key(code: int, pressed: bool) -> void:
	code = preload("res://tests/controles_prueba.gd").actual(code, is_instance_valid(current_scene) and current_scene.scene_file_path.ends_with("galeria.tscn"))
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


func reach(x: float, limit: int = 240) -> bool:
	for i in range(limit):
		if room.player.position.x >= x: return true
		await frames(1)
	check(false, "No alcanza x=%s; está en %s" % [x, room.player.position])
	return false


func land(y: float, limit: int = 100) -> void:
	for i in range(limit):
		if room.player.is_on_floor():
			check(absf(room.player.position.y - y) < 0.2, "Apoyo esperado %s, real %s" % [y, room.player.position])
			return
		await frames(1)
	check(false, "No aterriza en y=%s; está en %s" % [y, room.player.position])


func run() -> void:
	check(change_scene_to_file("res://scenes/ferruna_sala_01.tscn") == OK, "Carga sala guardada")
	await scene_changed
	room = current_scene
	await frames(4)
	check(room.get_node("Terreno") is TileMapLayer, "Terreno editable nativo")
	check(room.get_node("Terreno").tile_set.tile_size == Vector2i(16, 16), "Rejilla conservada")
	check(room.player.get_node("Cuerpo").shape.size == Vector2(14, 40), "Cuerpo provisional separado del arma")
	check(room.player.sprite.offset == Vector2(-16, -48) and room.player.sprite.scale == Vector2.ONE, "Anclaje y escala canónicos")
	check(room.player.is_on_floor() and absf(room.player.position.y - 144) < 0.2, "Entrada apoyada")
	check(room.camera.position == Vector2(160, 90), "Cámara en borde inicial")
	check(not room.camera.position_smoothing_enabled and room.process_physics_priority > room.player.process_physics_priority, "Cámara sin suavizado y actualizada después del cuerpo")
	check(not room.interact() and not room.gate_open, "No activar panel a distancia")
	await key(KEY_LEFT, true)
	await frames(8)
	check(room.player.sprite.flip_h and room.player.sprite.animation == &"walk", "Camina a izquierda y refleja")
	await key(KEY_LEFT, false)
	await tap(KEY_R)
	await frames(3)
	await tap(KEY_J)
	await frames(3)
	check(room.player.jumps == 1 and room.player.velocity.y < 0, "Salto real de suelo")
	await tap(KEY_J)
	await frames(2)
	check(room.player.jumps == 1, "Sin doble salto aéreo")
	await frames(60)
	await tap(KEY_R)
	await frames(3)
	await key(KEY_SHIFT, true)
	await key(KEY_RIGHT, true)
	await reach(164)
	check(room.player.sprite.animation == &"run" and room.player.velocity.x == 112, "Carrera conectada")
	await tap(KEY_J)
	await reach(220)
	await key(KEY_RIGHT, false)
	await frames(35)
	await land(128)
	await key(KEY_RIGHT, true)
	await reach(280)
	await key(KEY_RIGHT, false)
	await frames(12)
	await land(144)
	await key(KEY_RIGHT, true)
	await tap(KEY_J)
	await reach(348)
	await key(KEY_RIGHT, false)
	await frames(30)
	await land(112)
	check(room.camera.position.x > 160 and room.background.view_offset > 0, "Cámara y parallax siguen avance real")
	check(room.camera.position.x == roundf(room.camera.position.x), "Cámara redondeada")
	await key(KEY_RIGHT, true)
	await reach(420)
	await key(KEY_RIGHT, false)
	await frames(8)
	await land(144)
	await key(KEY_RIGHT, true)
	await reach(456)
	await frames(35)
	await land(160)
	check(room.player.position.x < 458, "Escalón bloquea: no atraviesa pared")
	await tap(KEY_J)
	await reach(558)
	await key(KEY_RIGHT, false)
	await frames(30)
	await land(144)
	check(room.checkpoint_x == 512, "Apoyo seguro tras desnivel")
	room.player.position.y = 220
	await frames(3)
	check(room.falls == 1 and absf(room.player.position.x - 512) < 1, "Recuperación de caída al apoyo")
	await key(KEY_SHIFT, true)
	await key(KEY_RIGHT, true)
	await reach(704)
	await frames(12)
	check(not room.gate_open and not room.completed and room.player.position.x < 706, "Compuerta cerrada bloquea sin completar sala")
	await tap(KEY_E)
	await frames(3)
	check(room.gate_open and room.get_node("Compuerta/Colision").disabled, "E abre y retira colisión")
	check(room.get_node("Panel").texture == room.ACTIVE_PANEL, "Panel muestra estado activo")
	await reach(755)
	check(room.camera.position == Vector2(640, 90), "Cámara respeta final de 800px")
	for i in range(60):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_02.tscn": break
		await frames(1)
	await key(KEY_RIGHT, false)
	await key(KEY_SHIFT, false)
	check(current_scene.scene_file_path == "res://scenes/ferruna_sala_02.tscn", "Recorrido completo conecta con S2")
	await key(KEY_A, true)
	for i in range(60):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_01.tscn": break
		await frames(1)
	await key(KEY_A, false)
	check(current_scene.scene_file_path == "res://scenes/ferruna_sala_01.tscn", "Regresa desde S2 a S1")
	room = current_scene
	await frames(3)
	await tap(KEY_R)
	await frames(3)
	check(not room.completed and not room.gate_open and not room.get_node("Compuerta/Colision").disabled, "R restaura compuerta y estado")
	check(absf(room.player.position.x - 80) < 1 and room.checkpoint_x == 80, "R vuelve a entrada")
	await tap(KEY_ESCAPE)
	check(current_scene.scene_file_path == "res://scenes/galeria.tscn", "Regresa a galería")
	await tap(KEY_L)
	check(current_scene.scene_file_path == "res://scenes/ferruna_sala_01.tscn", "L abre sala desde galería")
	print("Sala 01: %d comprobaciones, %d fallos; recorrido completo con entradas reales." % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
