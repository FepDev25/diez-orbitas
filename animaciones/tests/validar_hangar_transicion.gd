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
	set_meta("hangar_estado", {"accepted": true, "test_marker": 37})
	set_meta("hangar_regreso", false)
	change_scene_to_file("res://scenes/hangar_transicion.tscn")
	await scene_changed
	var hangar = current_scene
	await frames(5)
	check(not hangar.returning and hangar.stationary.visible and hangar.stationary.scale == Vector2(3, 3), "Inicio del despegue en hangar a 3x")
	await frames(100)
	check(hangar.ship.visible and hangar.ship.position.x > hangar.RESTING.x and hangar.ship.position.y < hangar.RESTING.y, "Nave despega y asciende")
	await frames(220)
	check(current_scene.scene_file_path.ends_with("viaje_ferruna.tscn"), "Despegue completo conduce al viaje")
	check(current_scene.state.get("accepted", false) and current_scene.state.get("test_marker") == 37, "Contrato preservado al despegar")
	set_meta("hangar_estado", {"contract_complete": true, "test_marker": 37})
	set_meta("hangar_regreso", true)
	change_scene_to_file("res://scenes/hangar_transicion.tscn")
	await scene_changed
	hangar = current_scene
	await frames(5)
	var initial: Vector2 = hangar.ship.position
	check(hangar.returning and initial.x < 0 and hangar.ship.visible, "Llegada inicia fuera del hangar")
	await frames(220)
	check(hangar.stationary.visible and not hangar.ship.visible and hangar.stationary.position == hangar.RESTING, "Nave aterriza en su posición original")
	await frames(100)
	check(current_scene.scene_file_path.ends_with("oficina.tscn"), "Aterrizaje completo vuelve a Oficina")
	check(current_scene.state.get("contract_complete", false) and current_scene.state.get("test_marker") == 37, "Resolución conservada al llegar")
	print("Hangar: %d comprobaciones, %d fallos (animaciones completas sin adelantar reloj)" % [checks, failures])
	quit(0 if failures == 0 else 1)
