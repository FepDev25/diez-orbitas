extends SceneTree
var fallos := 0
func check(ok: bool, text: String) -> void:
	if not ok:
		fallos += 1
		printerr("FALLO: ", text)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	for world in ["tierra_silente", "ultima_brasa"]:
		var level = load("res://misiones_08_09/" + world + ".tscn").instantiate()
		root.add_child(level)
		await physics_frame
		level.set_physics_process(false)
		level.nico.set_physics_process(false)
		level.nico.position.x = 160
		check(level.parallax_desplazamientos() == Vector2i.ZERO, world + ": borde inicial")
		level.nico.position.x = 480
		check(level.parallax_desplazamientos() == Vector2i(272, 208), world + ": velocidades distintas")
		level.nico.position.x = 950
		check(level.parallax_desplazamientos() == Vector2i(544, 416), world + ": límite derecho")
		level.queue_free()
		await process_frame
	print("Parallax 8–9: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
