extends SceneTree
var fallos := 0
func comprobar(condicion: bool, texto: String) -> void:
	if not condicion:
		fallos += 1
		printerr("FALLO: ", texto)
func _initialize() -> void:
	call_deferred("ejecutar")
func ejecutar() -> void:
	for nombre in ["tierra_silente", "ultima_brasa"]:
		var s = load("res://misiones_08_09/" + nombre + ".tscn").instantiate()
		root.add_child(s)
		await physics_frame
		while s.dialogo != "": s.siguiente_dialogo()
		s.set_physics_process(false)
		s.nico.set_physics_process(false)
		s.enemigos[0].vida = 0
		s.enemigos[1].x = 680.0
		s.nico.position = Vector2(560, 160)
		s.nico.sprite.flip_h = false
		await physics_frame
		s.nico.shoot()
		comprobar(s.nico.shot_length < 40 and s.enemigos[1].vida == 2, nombre + ": cobertura bloquea disparo real")
		s.nico.shot_length = 150
		s.fire_shot(1)
		comprobar(s.enemigos[1].vida == 2 and s.last_end.x <= 601, nombre + ": fire_shot también verifica cobertura")
		s.nico.position.y = 150
		s.nico.shot_cooldown = 0
		s.nico.shoot()
		comprobar(s.enemigos[1].vida == 1, nombre + ": sin cobertura el disparo alcanza")
		s.enemigos[1].vida = 0
		s.jefe_activo = true
		# El barrido cubre toda la arena: ningún punto en suelo es seguro.
		for x in [736.0, 760.0, 800.0, 850.0, 900.0, 947.0]:
			s.nico.position = Vector2(x, 160)
			s.nico.health = 3
			s.nico.invulnerable = 0
			s.nico.dodge_time = 0
			s.patron = 1
			s.jefe_golpe = false
			s.ataque_contacto = false
			s.jefe_reloj = 1.2
			s._physics_process(0.016)
			comprobar(s.nico.health == 2, nombre + ": barrido alcanza suelo en x=" + str(x))
			comprobar(s.ataque_contacto, nombre + ": contacto bloquea siguiente apertura")
		s.nico.position = Vector2(800, 130)
		s.nico.health = 3
		s.nico.invulnerable = 0
		s.jefe_golpe = false
		s.ataque_contacto = false
		s.jefe_reloj = 1.2
		s._physics_process(0.016)
		comprobar(s.nico.health == 3, nombre + ": salto evita barrido")
		s.nico.position = Vector2(780, 160)
		s.nico.invulnerable = 1
		s.ataque_contacto = false
		s.jefe_golpe = false
		s.jefe_reloj = 1.2
		s._physics_process(0.016)
		s.jefe_reloj = 2.5
		s.nico.shot_length = 150
		s.fire_shot(1)
		comprobar(s.ataque_contacto and s.piezas == [true, true], nombre + ": invulnerabilidad no permite apertura con contacto")
		s.queue_free()
		await process_frame
	print("Auditoría: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
