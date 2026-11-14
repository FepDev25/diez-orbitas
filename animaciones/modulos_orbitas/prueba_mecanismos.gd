extends SceneTree
var failures := 0
func check(value: bool, label: String) -> void:
	if not value:
		failures += 1
		printerr("FALLO: ", label)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	for world in ["heliade", "nocturna"]:
		var scene = load("res://modulos_orbitas/" + world + ".tscn").instantiate()
		root.add_child(scene)
		await physics_frame
		scene.set_physics_process(false)
		scene.player.set_physics_process(false)
		if world == "heliade":
			for i in 2:
				scene.player.position = Vector2([280, 570][i], 80)
				scene.interact()
				check(not scene.switches[i], "interruptor %d no responde desde altura" % i)
				scene.player.position.y = 142
				scene.interact()
				check(scene.switches[i], "interruptor %d accesible desde plataforma" % i)
		else:
			scene.player.position = Vector2(950, 80)
			scene.interact()
			check(scene.focus_time == 0, "foco no responde desde altura")
			scene.player.position.y = 160
			scene.interact()
			check(is_equal_approx(scene.focus_time, 5.0), "foco abre ventana de cinco segundos")
			scene.player.position = Vector2(1010, 160)
			scene.boss_x = 1100
			scene.fire_shot(1)
			check(scene.boss_health == 4, "foco permite un disparo")
			scene._physics_process(5.1)
			scene.fire_shot(1)
			check(scene.focus_time == 0 and scene.boss_health == 4, "foco agotado protege a Véspera")
		scene.queue_free()
		await process_frame
	print("Mecanismos: ", "OK" if failures == 0 else "%d fallos" % failures)
	quit(1 if failures else 0)
