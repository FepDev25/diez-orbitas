extends SceneTree

var checks := 0
var failures := 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(text)

func frames(n: int) -> void:
	for i in range(n):
		await physics_frame
		await process_frame

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	set_meta("viaje_estado", {"accepted": true})
	change_scene_to_file("res://scenes/viaje_ferruna.tscn")
	await scene_changed
	var trip = current_scene
	await frames(3)
	check(trip.health == 3 and trip.obstacles.size() == 7, "Viaje inicial con casco y obstáculos")
	var old_x: float = trip.obstacles[0].x
	await frames(12)
	check(old_x - trip.obstacles[0].x > 20, "Restos avanzan con velocidad elevada")
	trip.obstacles[0] = trip.ship.position
	await frames(2)
	check(trip.health == 2 and trip.invulnerable > 0, "Contacto daña y activa protección")
	await frames(4)
	check(trip.health == 2, "Protección impide daño repetido")
	trip.health = 1
	trip.invulnerable = 0
	trip.obstacles[0] = trip.ship.position
	await frames(2)
	check(trip.health == 3 and trip.time < 0.2, "Perder el casco reinicia el viaje")
	# Vuelo completo sin manipular el reloj: la ruta superior evita los restos.
	trip.ship.position.y = 40
	await frames(870)
	check(current_scene.scene_file_path.ends_with("ferruna_sala_01.tscn"), "Viaje completo llega a Ferruna")
	print("Viaje Ferruna: %d comprobaciones, %d fallos" % [checks, failures])
	quit(0 if failures == 0 else 1)
