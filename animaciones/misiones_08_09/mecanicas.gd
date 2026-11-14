extends SceneTree
var errores := 0
func verificar(condicion: bool, texto: String) -> void:
	if not condicion:
		errores += 1
		printerr("FALLO: ", texto)
func _initialize() -> void:
	call_deferred("probar")
func esperar(n: int) -> void:
	for i in n: await physics_frame
func probar() -> void:
	var tierra = load("res://misiones_08_09/tierra_silente.tscn").instantiate()
	root.add_child(tierra)
	await process_frame
	while tierra.dialogo != "": tierra.siguiente_dialogo()
	tierra.nico.position = Vector2(360, 158)
	await esperar(75)
	verificar(tierra.colapso == 0, "Tierra: suelo marcado se derrumba")
	await esperar(100)
	verificar(tierra.nico.position.x < 344 and tierra.colapso < 0 and tierra.nico.health == 2, "Tierra: caída recupera apoyo, salud y suelo")
	tierra.queue_free()
	await process_frame
	var brasa = load("res://misiones_08_09/ultima_brasa.tscn").instantiate()
	root.add_child(brasa)
	await process_frame
	while brasa.dialogo != "": brasa.siguiente_dialogo()
	brasa.nico.position = Vector2(550, 160)
	brasa.reloj = 0
	var x: float = brasa.nico.position.x
	await esperar(30)
	verificar(brasa.nico.position.x < x - 5, "Brasa: ráfaga desplaza a Nico")
	brasa.nico.position = Vector2(518, 160)
	brasa.nico.velocity = Vector2.ZERO
	brasa.reloj = 0
	await esperar(30)
	verificar(brasa.nico.position.x >= 515.5, "Brasa: el viento no atraviesa cobertura sólida")
	brasa.nico.position = Vector2(400, 160)
	var ex: float = brasa.enemigos[0].x
	await esperar(30)
	verificar(brasa.enemigos[0].x < ex, "El enemigo persigue")
	brasa.queue_free()
	await process_frame
	print("Mecánicas: ", "OK" if errores == 0 else "%d fallos" % errores)
	quit(1 if errores else 0)
