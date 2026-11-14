extends SceneTree

const TRIP = preload("res://scenes/viajes_contratos.tscn")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for contract in [5, 6, 7]:
		var trip = TRIP.instantiate()
		trip.contrato = contract
		root.add_child(trip)
		trip.set_physics_process(false)
		var event := InputEventKey.new()
		event.keycode = KEY_D
		event.pressed = true
		trip._unhandled_key_input(event)
		if trip.get("incidente_atendido") != true:
			failures += 1
			push_error("El incidente del contrato %d no responde a D" % contract)
		trip.reset_trip()
		if trip.get("incidente_atendido") != false:
			failures += 1
			push_error("El reinicio no restaura el incidente %d" % contract)
		trip.queue_free()
		await process_frame
	print("Incidentes de viaje: %d fallos" % failures)
	quit(1 if failures else 0)
