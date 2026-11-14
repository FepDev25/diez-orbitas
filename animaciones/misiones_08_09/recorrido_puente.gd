extends SceneTree

var mantenidas: Dictionary = {}
func tecla(codigo: Key, presionada: bool) -> void:
	if mantenidas.get(codigo, false) == presionada: return
	mantenidas[codigo] = presionada
	var evento := InputEventKey.new()
	evento.keycode = codigo
	evento.pressed = presionada
	Input.parse_input_event(evento)

func _initialize() -> void:
	call_deferred("ejecutar")

func ejecutar() -> void:
	Engine.time_scale = 1.0
	var fallos := 0
	for nombre in ["tierra_silente"]:
		var escena = load("res://misiones_08_09/" + nombre + ".tscn").instantiate()
		root.add_child(escena)
		await process_frame
		var salida := {}
		escena.mission_completed.connect(func(res): salida.merge(res))
		var tiempo := 0.0
		var disparo := 0.0
		var salto := 0.0
		var charla := 0.0
		var ultimo_x := 0.0
		var quieto := 0.0
		var saltos_jefe := 0
		var prueba_puente := "acercarse"
		var salud_antes := -1
		while tiempo < 120.0 and not escena.terminado and escena.nico.health > 0:
			await physics_frame
			var dt := 1.0 / 60.0
			tiempo += dt
			disparo -= dt
			salto -= dt
			charla -= dt
			var x: float = escena.nico.position.x
			if absf(x - ultimo_x) < 0.15: quieto += dt
			else: quieto = 0.0
			ultimo_x = x
			tecla(KEY_UP, false)
			tecla(KEY_A, false)
			tecla(KEY_D, false)
			if escena.dialogo != "":
				tecla(KEY_RIGHT, false)
				if charla <= 0:
					tecla(KEY_D, true)
					charla = 0.3
				continue
			# Recorrido real: provocar caída, recuperar, provocar de nuevo y rearmar.
			if prueba_puente == "acercarse" and x >= 535 and escena.enemigos[0].vida <= 0:
				tecla(KEY_LEFT, false)
				tecla(KEY_RIGHT, true)
				if x >= 570:
					salud_antes = escena.nico.health
					prueba_puente = "caer"
				continue
			if prueba_puente == "caer":
				tecla(KEY_LEFT, false)
				tecla(KEY_RIGHT, false)
				if escena.colapso_sec < 0 and x < 550 and escena.nico.health < salud_antes:
					prueba_puente = "activar"
				continue
			if prueba_puente == "activar":
				tecla(KEY_LEFT, false)
				tecla(KEY_RIGHT, true)
				if escena.colapso_sec > 0: prueba_puente = "salir"
				continue
			if prueba_puente == "salir":
				tecla(KEY_RIGHT, false)
				tecla(KEY_LEFT, x > 540)
				if x <= 540 and escena.colapso_sec == 0:
					tecla(KEY_LEFT, false)
					tecla(KEY_D, true)
					prueba_puente = "normal"
				continue
			if not escena.piezas.has(true):
				var destino: float = escena.CARGAMENTO_X if escena.capturado else escena.jefe_x
				tecla(KEY_LEFT, x > destino + 15)
				tecla(KEY_RIGHT, x < destino - 15)
				if absf(x - destino) < 20 and charla <= 0:
					tecla(KEY_D, true)
					charla = 0.3
				continue
			var esperando_jefe: bool = not escena.enemigos_vivos() and escena.piezas.has(true) and x >= 740
			var enemigo_cerca := false
			var direccion := 1
			var regresar := false
			for enemigo in escena.enemigos:
				var distancia: float = enemigo.x - x
				if enemigo.vida > 0 and distancia < -110: regresar = true
				var tapa: bool = minf(x, enemigo.x) < 648 and maxf(x, enemigo.x) > 600
				if enemigo.vida > 0 and absf(distancia) < 110 and not tapa:
					enemigo_cerca = true
					direccion = 1 if distancia > 0 else -1
					break
			if enemigo_cerca and escena.nico.is_on_floor():
				tecla(KEY_LEFT, direccion < 0 and not escena.nico.sprite.flip_h)
				tecla(KEY_RIGHT, direccion > 0 and escena.nico.sprite.flip_h)
			elif esperando_jefe:
				tecla(KEY_LEFT, x > 752)
				tecla(KEY_RIGHT, x <= 752 and escena.nico.sprite.flip_h)
			elif regresar:
				tecla(KEY_LEFT, true)
				tecla(KEY_RIGHT, false)
			else:
				tecla(KEY_LEFT, false)
				tecla(KEY_RIGHT, not esperando_jefe)
			tecla(KEY_S, false)
			if disparo <= 0:
				tecla(KEY_A, true)
				disparo = 0.5
			if not esperando_jefe and escena.nico.is_on_floor() and salto <= 0 and (quieto > 0.25 or (x > 315 and x < 350)):
				tecla(KEY_UP, true)
				salto = 1.0
			elif esperando_jefe and escena.nico.is_on_floor() and salto <= 0 and ((escena.patron == 0 and escena.jefe_reloj > 1.35 and escena.jefe_reloj < 1.65) or (escena.patron == 1 and escena.jefe_reloj > 1.0 and escena.jefe_reloj < 1.2)):
				tecla(KEY_UP, true)
				salto = 1.0
				saltos_jefe += 1
		for key in mantenidas.keys(): tecla(key, false)
		print(nombre, ": x=", escena.nico.position.x, " vida=", escena.nico.health, " enemigos=", escena.enemigos, " piezas=", escena.piezas, " saltos jefe=", saltos_jefe, " ataques evitados=", escena.ataques_evitados, " aperturas=", escena.aperturas, " final=", escena.terminado, " tiempo=", tiempo)
		if not escena.terminado or not salida.get("complete", false) or not salida.get("puente_rearmado", false) or prueba_puente != "normal" or saltos_jefe < 2 or escena.ataques_evitados < 1 or escena.aperturas < 1: fallos += 1
		escena.queue_free()
		await process_frame
	quit(1 if fallos else 0)
