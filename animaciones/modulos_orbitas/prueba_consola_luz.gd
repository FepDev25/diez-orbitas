extends SceneTree
# Preparación de posición y reloj para casos aislados; D es entrada real.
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
	await frames(2)
	e.pressed = false
	Input.parse_input_event(e)
	await frames(2)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var level = load("res://modulos_orbitas/nocturna.tscn").instantiate()
	root.add_child(level)
	await frames(2)
	level.set_physics_process(false)
	level.player.set_physics_process(false)
	level.elapsed = 1.0 # foco 400 naturalmente apagado
	check(not level.lit_zone(410), "lámpara inicia apagada")
	level.player.position = Vector2(360, 80)
	await tap(KEY_D)
	check(not level.lit_zone(410), "no acciona desde gran altura")
	level.player.position.y = 160
	await tap(KEY_D)
	check(level.lit_zone(410), "D enciende foco de calle")
	check(not level.lit_zone(210), "otras lámparas conservan su ciclo")
	var guard: Dictionary = level.guards[0]
	guard.x = 410
	guard.home = 410
	guard.phase = 0
	level.player.position.x = 450
	level._physics_process(0.1)
	check(is_equal_approx(guard.x, 410), "luz adicional inmoviliza al esbirro")
	level._physics_process(5.0)
	level.elapsed = 1.0
	check(not level.lit_zone(410), "luz temporal termina")
	level.reset_level()
	level.elapsed = 1.0
	check(not level.lit_zone(410), "R restablece foco")
	level.queue_free()
	await process_frame
	print("Consola de luz: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
