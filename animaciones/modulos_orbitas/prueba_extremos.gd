extends SceneTree

var failures := 0
var checks := 0

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FALLO: ", description)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for world in ["heliade", "nocturna"]:
		var scene = load("res://modulos_orbitas/%s.tscn" % world).instantiate()
		root.add_child(scene)
		scene.set_physics_process(false)
		scene.player.set_physics_process(false)
		for side in [-1, 1]:
			scene.reset_level()
			scene.switches = [true, true]
			scene.player.position = Vector2(1100 + side * 140, 160)
			if world == "heliade":
				scene.boss_phase = 1.3
				scene._physics_process(0.01)
				check(scene.player.health == 2, "coloso daña a distancia de disparo lado %d" % side)
				scene.player.health = 3
				scene.player.invulnerable = 0.0
				scene.player.position.y = 125
				scene._physics_process(0.01)
				check(scene.player.health == 3, "salto evita ataque del coloso lado %d" % side)
			else:
				scene.elapsed = 0.0
				scene.projectile_clock = 0.0
				scene._physics_process(0.001)
				check(scene.projectiles.size() == 1 and scene.projectiles[0].direction == side, "proyectil apunta hacia lado %d" % side)
				for i in range(45):
					scene._physics_process(0.05)
					if scene.player.health < 3: break
				check(scene.player.health < 3, "proyectil alcanza lado %d" % side)
		scene.queue_free()
		await process_frame
	print("Extremos: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
