extends SceneTree
var fallos := 0
func check(ok: bool, text: String) -> void:
	if not ok:
		fallos += 1
		printerr("FALLO: ", text)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	for world in ["heliade", "nocturna"]:
		var level = load("res://modulos_orbitas/" + world + ".tscn").instantiate()
		root.add_child(level)
		await physics_frame
		level.set_physics_process(false)
		level.player.set_physics_process(false)
		level.player.position.x = 160
		check(level.desplazamiento_planos() == Vector2i.ZERO, world + ": límite inicial")
		level.player.position.x = 480
		check(level.desplazamiento_planos() == Vector2i(272, 208), world + ": velocidades")
		level.player.position.x = 1200
		check(level.desplazamiento_planos() == (Vector2i(884, 676) if world == "heliade" else Vector2i(816, 624)), world + ": desplazamiento")
		level.player.position.x = 2000
		check(level.desplazamiento_planos() == (Vector2i(1088, 832) if world == "heliade" else Vector2i(816, 624)), world + ": límite final")
		level.queue_free()
		await process_frame
	print("Planos Helíade/Nocturna: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
