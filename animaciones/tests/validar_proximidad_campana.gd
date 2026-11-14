extends SceneTree

var failures := 0
func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		printerr("FALLO: ", label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for world in ["heliade", "nocturna"]:
		var s = load("res://modulos_orbitas/%s.tscn" % world).instantiate()
		root.add_child(s)
		s.player.set_physics_process(false)
		s.boss_health = 0
		s.player.position = Vector2(s.boss_x, 80)
		s.interact()
		check(not s.captured, world + ": no capturar desde arriba")
		s.player.position.y = 160
		s.interact()
		check(s.captured, world + ": captura cerca")
		s.player.position = Vector2(1220, 80)
		s.interact()
		check(not s.finished, world + ": no recoger desde arriba")
		s.player.position.y = 160
		s.interact()
		check(s.finished, world + ": recoge cerca")
		s.queue_free()
		await process_frame
	for world in ["cineria", "neotera"]:
		var s = load("res://scenes/%s_mvp.tscn" % world).instantiate()
		root.add_child(s)
		s.player.set_physics_process(false)
		s.lines.clear()
		s.phase = 2
		s.player.position = Vector2(850, 80)
		s.interact()
		check(not s.finished, world + ": no resolver desde arriba")
		s.player.position.y = 160
		s.interact()
		check(s.finished, world + ": resolver cerca")
		s.queue_free()
		await process_frame
	for world in ["brevia", "dominio_aureo"]:
		var s = load("res://misiones_06_07/%s.tscn" % world).instantiate()
		root.add_child(s)
		s.set_physics_process(false)
		s.talk.clear()
		s.phase = 2
		s.x = 875
		s.y = 80
		s.interact()
		check(s.phase == 2, world + ": no resolver desde arriba")
		s.y = 148
		s.interact()
		check(s.phase == 3, world + ": resolver cerca")
		s.queue_free()
		await process_frame
	for world in ["tierra_silente", "ultima_brasa"]:
		var s = load("res://misiones_08_09/%s.tscn" % world).instantiate()
		root.add_child(s)
		s.set_physics_process(false)
		s.nico.set_physics_process(false)
		s.piezas = [false, false]
		s.nico.position = Vector2(s.jefe_x, 80)
		s.interactuar()
		check(not s.capturado, world + ": no capturar desde arriba")
		s.nico.position.y = 160
		s.interactuar()
		check(s.capturado, world + ": captura cerca")
		s.nico.position = Vector2(s.CARGAMENTO_X, 80)
		s.interactuar()
		check(not s.terminado, world + ": no recoger desde arriba")
		s.nico.position.y = 160
		s.interactuar()
		check(s.terminado, world + ": recoge cerca")
		s.queue_free()
		await process_frame
	print("Proximidad campaña: %d fallos" % failures)
	quit(1 if failures else 0)
