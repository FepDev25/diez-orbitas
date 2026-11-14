extends SceneTree
# Casos preparados de salto, recogida y resultado; D usa teclado real.
var fallos := 0
var resultado := {}
func check(ok: bool, msg: String) -> void:
	if not ok:
		fallos += 1
		printerr("FALLO: ", msg)
func frames(n: int) -> void:
	for i in n: await physics_frame
func tap(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = true
	Input.parse_input_event(e)
	await frames(3)
	e.pressed = false
	Input.parse_input_event(e)
	await frames(3)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var level = load("res://misiones_08_09/ultima_brasa.tscn").instantiate()
	root.add_child(level)
	level.mission_completed.connect(func(data): resultado = data)
	await frames(3)
	while level.dialogo != "": level.siguiente_dialogo()
	for e in level.enemigos: e.vida = 0
	level.nico.position = Vector2(380, 95)
	level.reloj = 2.1 # caso aislado sin ráfaga durante el aterrizaje
	level.nico.velocity = Vector2.ZERO
	await frames(90)
	check(absf(level.nico.position.y - 132) < 2 and level.nico.is_on_floor(), "plataforma elevada sostiene a Nico")
	level.nico.health = 0
	await tap(KEY_D)
	check(level.get("reserva_recuperada") != true, "Nico incapacitado no recoge reserva")
	level.nico.health = 2
	await tap(KEY_D)
	check(level.get("reserva_recuperada") == true and level.nico.health == 3, "D recupera reserva y restaura salud")
	while level.dialogo != "": level.siguiente_dialogo()
	level.nico.health = 1
	await tap(KEY_D)
	check(level.nico.health == 1, "reserva no cura dos veces")
	while level.dialogo != "": level.siguiente_dialogo()
	level.capturado = true
	level.nico.position = Vector2(920, 160)
	await tap(KEY_D)
	check(resultado.get("complete", false) and resultado.get("reserva_refugio", false), "reserva viaja en resultado sin sustituir contrato")
	level.queue_free()
	await process_frame
	print("Reserva del refugio: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
