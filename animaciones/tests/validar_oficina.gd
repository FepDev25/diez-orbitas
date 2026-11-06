extends SceneTree

var failures := 0
var checks := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func key(code: int, pressed: bool) -> void:
	code = preload("res://tests/controles_prueba.gd").actual(code)
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	await process_frame

func frames(n: int) -> void:
	for i in range(n):
		await physics_frame
		await process_frame

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/oficina.tscn")
	await scene_changed
	var office = current_scene
	await frames(5)
	check(office.WIDTH == 768 and office.player.is_on_floor(), "Oficina amplia con suelo")
	check(office.hangar_ship.scale == Vector2(3, 3) and office.player.scale == Vector2.ONE, "Escala 3x solo en nave del hangar")
	check(office.hangar_ship.texture == load("res://assets/cuota37/cuota37_static.png") and office.hangar_ship.offset == Vector2(-24, -16), "Nave aparcada sin estelas y con anclaje correcto")
	check(office.camera.position.x == 160, "Cámara limitada al extremo izquierdo")
	# Desde la entrada, recorrer de verdad hacia el hangar con teclado.
	await key(KEY_SHIFT, true)
	await key(KEY_D, true)
	await frames(330)
	await key(KEY_D, false)
	await key(KEY_SHIFT, false)
	check(office.player.position.x > 670 and office.player.position.x < 756, "Nico recorre la oficina hasta el hangar")
	check(office.camera.position.x >= 600, "Cámara sigue el recorrido")
	await key(KEY_E, true)
	await key(KEY_E, false)
	check(current_scene == office and not office.state.get("accepted", false), "Nave bloqueada si falta contrato")
	print("Oficina: %d comprobaciones, %d fallos" % [checks, failures])
	quit(0 if failures == 0 else 1)
