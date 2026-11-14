extends SceneTree

# Posición y reloj preparados; el agachado se aplica con eventos de teclado.
var fallos := 0
func check(ok: bool, texto: String) -> void:
	if not ok:
		fallos += 1
		printerr("FALLO: ", texto)
func frames(n: int) -> void:
	for i in n: await physics_frame
func key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var level = load("res://misiones_08_09/ultima_brasa.tscn").instantiate()
	root.add_child(level)
	await frames(3)
	while level.dialogo != "": level.siguiente_dialogo()
	level.nico.position = Vector2(550, 160)
	level.nico.velocity = Vector2.ZERO
	level.reloj = 0
	await frames(5)
	var start: float = level.nico.position.x
	await frames(30)
	var standing: float = start - level.nico.position.x
	check(standing > 10, "ráfaga desplaza a Nico de pie")
	level.nico.position = Vector2(550, 160)
	level.nico.velocity = Vector2.ZERO
	level.reloj = 0
	key(KEY_DOWN, true)
	await frames(5)
	check(level.nico.crouching, "entrada abajo agacha a Nico en suelo")
	start = level.nico.position.x
	await frames(30)
	var crouched: float = start - level.nico.position.x
	check(crouched > 0 and crouched < standing * 0.4, "agacharse reduce el arrastre")
	key(KEY_DOWN, false)
	await frames(5)
	check(not level.nico.crouching, "soltar abajo termina apoyo")
	level.nico.position = Vector2(550, 100)
	level.nico.velocity = Vector2.ZERO
	level.reloj = 0
	key(KEY_DOWN, true)
	await frames(5)
	check(not level.nico.crouching, "abajo en el aire no ofrece apoyo")
	start = level.nico.position.x
	await frames(15)
	check(start - level.nico.position.x > 5, "la ráfaga desplaza en el aire")
	key(KEY_DOWN, false)
	level.queue_free()
	await process_frame
	print("Ráfaga y apoyo: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
