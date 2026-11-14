extends SceneTree
# Posiciones preparadas para verificar acceso, suministro, resolución y R.
var fallos := 0
var resultado := {}
func check(ok: bool, msg: String) -> void:
	if not ok:
		fallos += 1
		printerr("FALLO: ", msg)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var level = load("res://modulos_orbitas/heliade.tscn").instantiate()
	root.add_child(level)
	await physics_frame
	level.set_physics_process(false)
	level.player.set_physics_process(false)
	level.contract_resolved.connect(func(_world, data): resultado = data)
	level.switches = [true, true]
	level.player.position = Vector2(1450, 160)
	level._physics_process(0.0)
	check(level.player.position.x <= 1265 and level.ala_bloqueada(), "ala señalizada e inaccesible antes de captura")
	level.boss_health = 0
	level.captured = true
	level.player.position = Vector2(1450, 160)
	level._physics_process(0.0)
	check(level.player.position.x > 1400 and not level.ala_bloqueada(), "ala accesible y sin señal de bloqueo tras captura")
	level.player.health = 3
	level.interact()
	check(level.get("ala_suministro") == false, "salud completa no consume suministro")
	level.player.health = 2
	level.interact()
	check(level.player.health == 3 and level.get("ala_suministro") == true, "panel recupera una unidad")
	level.player.health = 1
	level.interact()
	check(level.player.health == 1, "panel no se puede usar dos veces")
	level.player.position = Vector2(1340, 160)
	level.player.health = 3
	level.player.invulnerable = 0
	level.elapsed = 0.9
	level._physics_process(0.0)
	check(level.player.health == 2, "rayo del ala daña en suelo")
	level.player.position.y = 130
	level.player.health = 3
	level.player.invulnerable = 0
	level._physics_process(0.0)
	check(level.player.health == 3, "salto evita rayo del ala")
	level.player.position = Vector2(1210, 160)
	level.interact()
	check(level.finished and resultado.get("captured", false) and resultado.get("evidence_recovered", false) and resultado.get("ala_suministro", false), "retorno al terminal conserva resolución y suministro")
	level.reset_level()
	check(level.get("ala_suministro") == false and not level.captured, "R reinicia el ala")
	level.queue_free()
	await process_frame
	print("Ala de servicio: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
