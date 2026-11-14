extends SceneTree
# Posiciones y reloj preparados para comprobar aviso, ataque y salto.
var fallos := 0
func check(ok: bool, msg: String) -> void:
	if not ok:
		fallos += 1
		printerr("FALLO: ", msg)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	for world in ["heliade", "nocturna"]:
		var level = load("res://modulos_orbitas/" + world + ".tscn").instantiate()
		root.add_child(level)
		await physics_frame
		level.set_physics_process(false)
		level.player.set_physics_process(false)
		for g in level.guards: g.hp = 0
		level.switches = [true, true]
		for item in [[630.0, 160.0, 0.5, false], [630.0, 160.0, 0.9, world == "heliade"], [630.0, 130.0, 0.9, false], [608.0, 160.0, 0.9, false], [652.0, 160.0, 0.9, false], [630.0, 160.0, 1.2, false]]:
			level.player.position = Vector2(item[0], item[1])
			level.player.health = 3
			level.player.invulnerable = 0
			level.elapsed = item[2]
			level._physics_process(0.0)
			check(level.player.health == (2 if item[3] else 3), world + ": " + str(item))
		level.queue_free()
		await process_frame
	print("Rayo solar: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
