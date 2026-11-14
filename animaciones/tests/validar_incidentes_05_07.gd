extends SceneTree
const TRIP = preload("res://scenes/viajes_contratos.tscn")
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr("FALLO: ", message)
func event(scene: Node, code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	scene._unhandled_key_input(e)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	for number in [5, 6, 7]:
		var trip = TRIP.instantiate()
		trip.contrato = number
		root.add_child(trip)
		trip.set_physics_process(false)
		var results := []
		trip.viaje_terminado.connect(func(_n, result): results.append(result))
		trip._physics_process(14.1)
		check(results.size() == 1 and results[0].get("incidente_resultado") == "sin_respuesta", "continuar sin responder %s" % number)
		trip.reset_trip()
		event(trip, KEY_D)
		check(trip.incidente_atendido and trip.get("incidente_resultado") != "sin_respuesta", "respuesta produce resultado %s" % number)
		if number == 5:
			var start: float = trip.ship.position.x
			event(trip, KEY_RIGHT)
			trip._physics_process(0.5)
			check(trip.ship.position.x - start > 46, "maniobra manual mejora respuesta")
		trip._physics_process(14.1)
		check(results.size() == 2 and results[1].get("incidente_resultado") == trip.get("incidente_resultado"), "resultado propagado %s" % number)
		event(trip, KEY_R)
		check(not trip.incidente_atendido and trip.get("incidente_resultado") == "sin_respuesta" and not trip.done and trip.health == 3, "R reinicia %s" % number)
		trip.queue_free()
		await process_frame
	print("Incidentes 5–7: ", "OK" if failures == 0 else "%d fallos" % failures)
	quit(1 if failures else 0)
