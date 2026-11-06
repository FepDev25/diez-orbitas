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
	set_meta("viaje_estado", {"accepted": true, "contract_complete": true, "test_marker": 37})
	change_scene_to_file("res://scenes/viaje_ferruna.tscn")
	await scene_changed
	var trip = current_scene
	await frames(3)
	check(trip.returning and trip.ship.flip_h and trip.ship.scale == Vector2.ONE, "Regreso espejado sin cambiar escala")
	check(trip.ship.position.x == 248 and trip.ship.offset == Vector2(-24, -16), "Nave y anclaje del regreso")
	check(trip.obstacles[0].x < 0, "Restos entran desde la izquierda")
	var x: float = trip.obstacles[0].x
	await frames(12)
	check(trip.obstacles[0].x > x + 20, "Obstáculos avanzan de izquierda a derecha")
	trip.obstacles[0] = trip.ship.position
	await frames(2)
	check(trip.health == 2 and trip.invulnerable > 0, "Colisión del regreso funciona")
	trip.reset_trip()
	check(trip.ship.position == Vector2(248, 90) and trip.obstacles[0].x == -80, "Reinicio conserva sentido de regreso")
	# Sin adelantar reloj; se prepara una ruta segura para verificar la transición.
	trip.ship.position.y = 40
	await frames(870)
	check(current_scene.scene_file_path.ends_with("hangar_transicion.tscn") and current_scene.returning, "Regreso completo inicia aterrizaje en hangar")
	await frames(310)
	check(current_scene.scene_file_path.ends_with("oficina.tscn"), "Regreso completo llega a Oficina")
	check(current_scene.state.get("contract_complete", false) and current_scene.state.get("test_marker") == 37, "Estado del contrato llega intacto")
	print("Viaje de regreso: %d comprobaciones, %d fallos" % [checks, failures])
	quit(0 if failures == 0 else 1)
