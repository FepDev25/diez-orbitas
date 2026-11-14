extends SceneTree
# Posiciones y reloj preparados; D es una entrada real.
var errores := 0
func check(ok: bool, mensaje: String) -> void:
	if not ok:
		errores += 1
		printerr("FALLO: ", mensaje)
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
	var level = load("res://modulos_orbitas/heliade.tscn").instantiate()
	root.add_child(level)
	await frames(2)
	level.set_physics_process(false)
	level.player.set_physics_process(false)
	for g in level.guards: g.hp = 0
	level.player.position = Vector2(500, 80)
	await tap(KEY_D)
	check(level.get("lanzas_desactivadas") != true, "no acciona desde altura")
	level.player.position = Vector2(500, 160)
	await tap(KEY_D)
	check(level.get("lanzas_desactivadas") == true, "D desactiva lanzas de la puerta")
	level.player.position = Vector2(750, 160)
	level.elapsed = 2.2
	level.hazard_cooldown = 0
	level.player.invulnerable = 0
	level.player.health = 3
	level._physics_process(0.0)
	check(level.player.health == 3, "lanzas de puerta desactivadas no dañan")
	level.player.position = Vector2(330, 160)
	level.player.invulnerable = 0
	level._physics_process(0.0)
	check(level.player.health == 2, "primera trampa conserva daño")
	level.reset_level()
	check(level.get("lanzas_desactivadas") != true, "reinicio rearma trampa")
	level.queue_free()
	await process_frame
	print("Palanca de lanzas: ", "OK" if errores == 0 else "%d fallos" % errores)
	quit(1 if errores else 0)
