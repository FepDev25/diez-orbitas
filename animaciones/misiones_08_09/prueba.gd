extends SceneTree

var fallos := 0
var emitido: Dictionary = {}

func comprobar(valor: bool, mensaje: String) -> void:
	if not valor:
		fallos += 1
		printerr("FALLO: ", mensaje)

func _initialize() -> void:
	call_deferred("ejecutar")

func ejecutar() -> void:
	for nombre in ["tierra_silente", "ultima_brasa"]:
		var escena = load("res://misiones_08_09/" + nombre + ".tscn").instantiate()
		root.add_child(escena)
		await process_frame
		escena.set_physics_process(false)
		escena.nico.set_physics_process(false)
		escena.mission_completed.connect(func(resultado): emitido = resultado)
		emitido = {}
		comprobar(escena.dialogo != "", nombre + ": introducción")
		while escena.dialogo != "": escena.siguiente_dialogo()
		escena.nico.position = Vector2(100, 160)
		escena.interactuar()
		comprobar(escena.dialogo != "", nombre + ": testigo")
		while escena.dialogo != "": escena.siguiente_dialogo()
		escena.nico.shot_length = 150.0
		for i in 2:
			escena.nico.position = Vector2(410 if i == 0 else 655, 160)
			escena.fire_shot(1)
			escena.fire_shot(1)
		comprobar(not escena.enemigos_vivos(), nombre + ": encuentros")
		escena.nico.position = Vector2(780, 160)
		escena.jefe_activo = true
		escena.jefe_reloj = 0
		escena.fire_shot(1)
		comprobar(escena.piezas == [true, true], nombre + ": blindaje protege")
		escena.jefe_reloj = 3
		escena.fire_shot(1)
		escena.fire_shot(1)
		comprobar(escena.piezas.count(false) == 1, nombre + ": máximo un impacto por apertura")
		escena.impacto_apertura = false
		escena.patron = 1
		escena.fire_shot(1)
		comprobar(not escena.piezas.has(true), nombre + ": dos piezas")
		escena.nico.position.x = 780
		escena.interactuar()
		comprobar(not escena.capturado, nombre + ": captura no es global")
		escena.nico.position.x = escena.jefe_x
		escena.nico.position.y = 100
		escena.interactuar()
		comprobar(not escena.capturado, nombre + ": captura requiere proximidad vertical")
		escena.nico.position.y = 160
		escena.interactuar()
		comprobar(escena.capturado and not escena.terminado and emitido.is_empty(), nombre + ": captura antes de resolución")
		while escena.dialogo != "": escena.siguiente_dialogo()
		escena.interactuar()
		comprobar(not escena.terminado, nombre + ": cargamento requiere proximidad")
		escena.nico.position.x = escena.CARGAMENTO_X
		escena.nico.position.y = 100
		escena.interactuar()
		comprobar(not escena.terminado, nombre + ": cargamento requiere proximidad vertical")
		escena.nico.position.y = 160
		escena.interactuar()
		comprobar(escena.terminado and emitido.get("complete", false), nombre + ": señal de resolución")
		comprobar(emitido.get("mimesis_chart", false) == (nombre == "ultima_brasa"), nombre + ": pista")
		escena.queue_free()
		await process_frame
	print("Pruebas misiones 8 y 9: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
