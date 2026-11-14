extends SceneTree

# Estados preparados para comprobar la respuesta del enemigo a luz y sombra.
var fallos := 0
func check(ok: bool, texto: String) -> void:
	if not ok:
		fallos += 1
		printerr("FALLO: ", texto)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var scene = load("res://modulos_orbitas/nocturna.tscn").instantiate()
	root.add_child(scene)
	await physics_frame
	scene.set_physics_process(false)
	scene.player.set_physics_process(false)
	var guard: Dictionary = scene.guards[0]
	guard.x = 205
	guard.home = 205
	guard.phase = 0
	scene.player.position = Vector2(260, 160)
	scene.elapsed = 3.0 # lámpara de x=200 encendida tras el paso
	scene._physics_process(0.1)
	check(scene.lit_zone(guard.x) and is_equal_approx(guard.x, 205), "la luz detiene al esbirro")
	scene.fire_shot(-1)
	check(guard.hp == 1, "la luz expone al esbirro")
	guard.x = 205
	guard.phase = 0
	scene.elapsed = 1.0 # la misma lámpara apagada
	scene._physics_process(0.1)
	check(not scene.lit_zone(guard.x) and guard.x > 205, "en sombra vuelve a perseguir")
	guard.x = 229
	guard.phase = 1.0
	scene.player.position.x = 252
	scene.player.health = 3
	scene.player.invulnerable = 0
	scene.elapsed = 3.0
	scene._physics_process(0.1)
	check(scene.player.health == 3, "esbirro iluminado no golpea a Nico fuera de la luz")
	guard.x = 229
	guard.phase = 1.0
	scene.elapsed = 1.0
	scene._physics_process(0.1)
	check(scene.player.health == 2, "en sombra el ataque vuelve a dañar")
	scene.queue_free()
	await process_frame
	print("Luz de Nocturna: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
