extends SceneTree

const TRIP = preload("res://scenes/viajes_contratos.tscn")
var checks := 0
var failures := 0
var results: Array = []

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func key(code: Key, pressed := true) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func record(contract: int, result: Dictionary) -> void:
	results.append([contract, result])

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for contract in range(2, 11):
		var trip = TRIP.instantiate()
		trip.contrato = contract
		trip.viaje_terminado.connect(record)
		root.add_child(trip)
		trip.set_physics_process(false)
		check(trip.ship.sprite_frames != null and trip.health == 3, "Nave y casco contrato %d" % contract)
		check(trip.obstacles.is_empty() == (contract in [3, 5, 6, 7]), "Peligros contrato %d" % contract)
		if contract == 2:
			var original_y: float = trip.ship.position.y
			for i in range(60):
				trip._physics_process(1.0 / 60.0)
			check(trip.ship.position.y - original_y > 15, "Sirena produce deriva apreciable")
			trip.reset_trip()
			var up := InputEventKey.new()
			up.keycode = KEY_UP
			up.pressed = true
			trip._unhandled_key_input(up)
			trip._physics_process(0.2)
			check(trip.ship.position.y < 90, "Jugador puede contrarrestar sirena")
			trip.reset_trip()
		if contract == 3:
			trip._physics_process(2.0)
			check(trip.time == 0, "SOS espera decisión")
			key(KEY_D)
			await process_frame
			check(trip.decision == "seguir", "SOS permite seguir")
			trip.reset_trip()
			key(KEY_A)
			await process_frame
			check(trip.decision == "ayudar" and trip.pirates.size() == 3, "SOS permite auxiliar")
			trip.enemy_shots.append(trip.ship.position)
			trip._physics_process(0.01)
			check(trip.health == 2, "Proyectil pirata daña casco")
			trip.health = 1
			trip.invulnerable = 0
			trip.enemy_shots.append(trip.ship.position)
			trip._physics_process(0.01)
			check(trip.health == 3 and trip.decision == "" and trip.pirates.is_empty(), "Derrota reinicia elección y casco")
			key(KEY_A)
			await process_frame
			trip.time = 14
			trip._physics_process(0.01)
			check(not trip.done, "Auxilio no acaba con piratas presentes")
			# Disparos reales atraviesan los tres carriles.
			for y in [60, 90, 120]:
				trip.ship.position.y = y
				trip.cooldown = 0
				key(KEY_A)
				await process_frame
				for i in range(15):
					trip._physics_process(0.1)
			check(trip.pirates.is_empty() and trip.done, "Auxilio termina al derribar piratas")
		else:
			trip.time = 13.99
			trip._physics_process(0.02)
		check(results.size() == contract - 1 and results.back()[0] == contract, "Finalización única contrato %d" % contract)
		trip._physics_process(1.0)
		check(results.size() == contract - 1, "No emite dos veces contrato %d" % contract)
		trip.queue_free()
		await process_frame
	check(results[1][1].sos == "ayudar", "Resultado conserva elección")
	print("Viajes 2–10: %d comprobaciones, %d fallos" % [checks, failures])
	quit(0 if failures == 0 else 1)
