extends SceneTree
# Posiciones preparadas para comprobar derrumbe, rescate y consolas.
var fallos := 0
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
	var level = load("res://misiones_08_09/tierra_silente.tscn").instantiate()
	root.add_child(level)
	await frames(3)
	while level.dialogo != "": level.siguiente_dialogo()
	for e in level.enemigos: e.vida = 0
	level.nico.position = Vector2(576, 160)
	await frames(50)
	check(level.get("colapso_sec") == 0, "segundo piso se derrumba")
	await frames(100)
	check(level.nico.position.x < 560 and level.nico.position.x > 510 and level.nico.health == 2 and level.get("colapso_sec") == -1, "caída recupera apoyo cercano y repara")
	level.nico.position = Vector2(576, 160)
	level.nico.velocity = Vector2.ZERO
	await frames(50)
	level.nico.position = Vector2(540, 160)
	level.nico.velocity = Vector2.ZERO
	await tap(KEY_D)
	check(level.get("colapso_sec") == -1, "D rearma desde apoyo izquierdo")
	level.nico.position = Vector2(576, 160)
	level.nico.velocity = Vector2.ZERO
	await frames(50)
	level.nico.position = Vector2(610, 160)
	level.nico.velocity = Vector2.ZERO
	await tap(KEY_D)
	check(level.get("colapso_sec") == -1, "D rearma desde apoyo derecho")
	level.queue_free()
	await process_frame
	print("Segundo puente: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
