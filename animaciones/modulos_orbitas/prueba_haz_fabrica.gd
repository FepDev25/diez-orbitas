extends SceneTree
# Relojes y posiciones preparados para comprobar el haz, esbirro y proyectil.
var fallos := 0
func check(ok: bool, msg: String) -> void:
	if not ok:
		fallos += 1
		printerr("FALLO: ", msg)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var level = load("res://modulos_orbitas/nocturna.tscn").instantiate()
	root.add_child(level)
	await physics_frame
	level.set_physics_process(false)
	level.player.set_physics_process(false)
	level.elapsed = 2.0
	check(level.lit_zone(645), "haz móvil ilumina x645")
	check(not level.lit_zone(690), "la sombra fuera del haz no protege")
	var guard: Dictionary = level.guards[1]
	guard.x = 645
	guard.home = 645
	guard.phase = 0
	level.player.position = Vector2(700, 160)
	level._physics_process(0.1)
	check(is_equal_approx(guard.x, 645), "haz detiene esbirro")
	level.projectiles.clear()
	level.projectiles.append({"position": Vector2(645, 135), "direction": -1.0})
	level._physics_process(0.0)
	check(level.projectiles.is_empty(), "haz disipa proyectil")
	level.elapsed = 8.0
	check(not level.lit_zone(645), "el haz se desplaza y deja sombra")
	guard.x = 645
	level._physics_process(0.1)
	check(guard.x > 645, "esbirro vuelve a perseguir en sombra")
	level.queue_free()
	await process_frame
	print("Haz de fábrica: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
