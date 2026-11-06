extends SceneTree

var failures := 0
var checks := 0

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
	set_meta("aterrizaje_estado", {"accepted": true, "test_marker": 37})
	change_scene_to_file("res://scenes/aterrizaje_ferruna.tscn")
	await scene_changed
	var landing = current_scene
	await frames(8)
	var initial: Vector2 = landing.ship.position
	check(landing.ship.is_playing() and initial.x < 10, "Nave animada entra desde fuera de pantalla")
	check(landing.ship.scale == Vector2.ONE, "Aterrizaje conserva escala de viaje")
	await frames(120)
	check(landing.ship.position.x > initial.x + 100 and landing.ship.position.y > initial.y, "Nave avanza y desciende")
	await frames(100)
	check(landing.ship.position == Vector2(145, 124) and not landing.ship.is_playing() and landing.landed_ship.visible and not landing.ship.visible, "Nave aterriza sin estelas de motor")
	await frames(100)
	check(current_scene.scene_file_path.ends_with("ferruna_sala_01.tscn"), "Aterrizaje completo conecta con mina")
	check(current_scene.carried_state.get("accepted", false) and current_scene.carried_state.get("test_marker") == 37, "Estado del contrato llega intacto")
	print("Aterrizaje: %d comprobaciones, %d fallos (secuencia completa sin adelantar reloj)" % [checks, failures])
	quit(0 if failures == 0 else 1)
