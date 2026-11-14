extends SceneTree

var fallos := 0
func comprobar(condicion: bool, texto: String) -> void:
	if not condicion:
		fallos += 1
		printerr("FALLO: ", texto)

func _initialize() -> void:
	call_deferred("probar")

func ataque(escena: Node, jugador_x: float, enemigo_x: float) -> void:
	escena.nico.position = Vector2(jugador_x, 160)
	escena.nico.velocity = Vector2.ZERO
	escena.nico.health = 3
	escena.nico.invulnerable = 0
	escena.enemigos[1].vida = 0
	var enemigo: Dictionary = escena.enemigos[0]
	enemigo.x = enemigo_x
	enemigo.base = enemigo_x
	enemigo.vida = 2
	enemigo.estado = 2
	enemigo.dir = signf(jugador_x - enemigo_x)
	enemigo.reloj = 0.0
	enemigo.golpe = false
	for i in 6: await physics_frame

func probar() -> void:
	for nombre in ["tierra_silente", "ultima_brasa"]:
		var escena = load("res://misiones_08_09/" + nombre + ".tscn").instantiate()
		root.add_child(escena)
		await process_frame
		while escena.dialogo != "": escena.siguiente_dialogo()
		await ataque(escena, 477, 509)
		comprobar(escena.nico.health == 3 and escena.cobertura_tiempo > 0, nombre + ": cobertura bloquea y anuncia")
		await ataque(escena, 517, 485)
		comprobar(escena.nico.health == 3, nombre + ": cobertura bloquea desde el otro lado")
		await ataque(escena, 115, 140)
		comprobar(escena.nico.health == 2, nombre + ": contacto libre causa daño")
		escena.queue_free()
		await process_frame
	print("Cobertura: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
