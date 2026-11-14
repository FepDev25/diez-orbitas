extends SceneTree

# Casos aislados preparados para auditar límites y ventanas del combate.
var fallos := 0
var total := 0
func check(ok: bool, description: String) -> void:
	total += 1
	if not ok:
		fallos += 1
		printerr("FALLO: ", description)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var escena = load("res://mimesis/mimesis.tscn").instantiate()
	root.add_child(escena)
	await process_frame
	escena.set_physics_process(false)
	escena.dialogos.clear()
	escena.fase = "jefe"
	escena.objetivo_x = 245
	for distancia in [-61.0, -59.0, 59.0, 61.0]:
		escena.x = 245 + distancia
		escena.y = 144
		escena.vy = 0
		escena.salud = 3
		escena.invulnerable = 0
		escena.reloj = 0.9
		escena._physics_process(0.0)
		check(escena.salud == (2 if absf(distancia) < 60 else 3), "barrido de Veyr a distancia %s" % distancia)
	escena.x = 205
	escena.y = 110
	escena.salud = 3
	escena.invulnerable = 0
	escena.reloj = 0.9
	escena._physics_process(0.0)
	check(escena.salud == 3, "salto evita barrido")
	for tiempo in [0.79, 0.9, 1.14, 1.15, 2.79]:
		escena.x = 205
		escena.y = 144
		escena.direccion = 1
		escena.jefe_vida = 6
		escena.disparo = 0
		escena.reloj = tiempo
		escena._disparar()
		check(escena.jefe_vida == (5 if tiempo >= 1.15 else 6), "ventana de disparo en %.2f" % tiempo)
	for pos in [185.0, 197.0, 293.0, 305.0]:
		escena.x = pos
		escena.y = 144
		escena.direccion = 1 if pos < 245 else -1
		escena.jefe_vida = 6
		escena.disparo = 0
		escena.reloj = 2
		escena._disparar()
		check(escena.jefe_vida == 6, "sin disparo desde zona segura o borde del alcance x=%s" % pos)
	# El enemigo menor solo golpea delante durante su ventana de ataque.
	escena.fase = "sendero"
	escena.enemigo.visible = true
	escena.objetivo_x = 245
	for item in [[-55.0, 2.2, true, false], [-53.0, 1.8, true, false], [-53.0, 2.2, true, true], [53.0, 2.2, false, true], [53.0, 2.2, true, false]]:
		escena.x = 245 + item[0]
		escena.y = 144
		escena.vy = 0
		escena.salud = 3
		escena.invulnerable = 0
		escena.enemigo_reloj = item[1]
		escena.enemigo.flip_h = item[2]
		escena._physics_process(0.0)
		check(escena.salud == (2 if item[3] else 3), "ataque de guardia: %s" % str(item))
	for tiempo in [2.49, 2.5]:
		escena.x = 205
		escena.y = 144
		escena.direccion = 1
		escena.disparo = 0
		escena.enemigo_vida = 2
		escena.enemigo_reloj = tiempo
		escena._disparar()
		check(escena.enemigo_vida == (1 if tiempo >= 2.5 else 2), "recuperación de guardia %.2f" % tiempo)
	escena.queue_free()
	await process_frame
	print("Mímesis extremos: %d comprobaciones, %d fallos" % [total, fallos])
	quit(1 if fallos else 0)
