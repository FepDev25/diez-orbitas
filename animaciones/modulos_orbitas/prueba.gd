extends SceneTree

var checks := 0
var failures := 0
var result := {}

func check(value: bool, description: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FALLO: ", description)

func on_resolved(world: String, data: Dictionary) -> void:
	result = {"world": world, "data": data}

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for world in ["heliade", "nocturna"]:
		result = {}
		var scene = load("res://modulos_orbitas/%s.tscn" % world).instantiate()
		root.add_child(scene)
		await physics_frame
		scene.contract_resolved.connect(on_resolved)
		check(scene.player.health == 3, world + " salud inicial")
		scene.player.position.x = 100
		scene.interact()
		check(not scene.lines.is_empty(), world + " diálogo inicial")
		scene.lines.clear()
		if world == "heliade":
			scene.player.position.x = 790
			await physics_frame
			check(scene.player.position.x <= 780, "puerta bloqueada")
			scene.player.position.x = 280
			scene.interact()
			scene.player.position.x = 570
			scene.interact()
			check(scene.switches[0] and scene.switches[1], "dos interruptores")
		var g: Dictionary = scene.guards[0]
		scene.player.position.x = g.x - 60
		g.phase = 0.0
		scene.fire_shot(1)
		check(g.hp == 2, world + " guardia protegido")
		g.phase = 2.0
		scene.fire_shot(1)
		check(g.hp == 1, world + " guardia vulnerable")
		scene.player.position.x = 1010
		scene.boss_x = 1100
		scene.boss_phase = 0.0
		scene.fire_shot(1)
		check(scene.boss_health == 5, world + " jefe protegido")
		if world == "heliade":
			scene.boss_phase = 2.3
		else:
			scene.player.position.x = 950
			scene.interact()
			check(scene.focus_time > 0, "foco habilita vulnerabilidad")
			scene.player.position.x = 1010
		for i in range(5): scene.fire_shot(1)
		check(scene.boss_health == 0, world + " derrota")
		scene.player.position.x = scene.boss_x
		scene.interact()
		check(scene.captured, world + " captura")
		check(result.is_empty(), world + " no resuelto antes de recoger")
		scene.player.position.x = 1220
		scene.interact()
		check(result.get("world") == world and result.get("data", {}).get("evidence_recovered", false), world + " señal resolución")
		check(result.get("data", {}).get("fraud_exposed" if world == "heliade" else "medical_supplies_released", false), world + " consecuencia específica")
		scene.reset_level()
		check(scene.player.health == 3 and not scene.finished and scene.boss_health == 5, world + " reinicio local")
		scene.queue_free()
		await process_frame
	print("Módulos: %d comprobaciones, %d fallos" % [checks, failures])
	quit(1 if failures else 0)
