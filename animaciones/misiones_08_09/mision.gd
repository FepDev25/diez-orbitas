extends Node2D

signal mission_completed(result: Dictionary)
@export_enum("Tierra Silente", "Última Brasa") var mundo := 0
const NICO = preload("res://scenes/nico_sala.tscn")
const ARTE = preload("res://misiones_08_09/atlas.png")
const FONDOS = preload("res://misiones_08_09/fondos_v2.png")
const FONDO_TIERRA = preload("res://misiones_08_09/tierra_recorrido_v1.png")
const PARALLAX_LEJOS = preload("res://misiones_08_09/parallax_lejos_v1.png")
const PARALLAX_MEDIO = preload("res://misiones_08_09/parallax_medio_v1.png")
const ENEMIGOS_V2 = preload("res://misiones_08_09/enemigos_v2.png")
const TESTIGOS_IDLE = preload("res://misiones_08_09/testigos_idle.png")
const JEFES_V2 = preload("res://misiones_08_09/jefes_v2.png")
const FILTRO_REFUGIO = preload("res://misiones_08_09/filtro_refugio_v1.png")
const OXIGENO_REFUGIO = preload("res://misiones_08_09/oxigeno_v1.png")
const LARGO := 960.0
var nico: CharacterBody2D
var dialogo := ""
var dialogo_restante: Array[String] = []
var fase := 0
var enemigos: Array[Dictionary] = []
var piezas := [true, true]
var capturado := false
var terminado := false
var reloj := 0.0
var last_shot := Vector2.ZERO
var last_end := Vector2.ZERO
var flash := 0.0
var hud: Label
var texto: Label
var puente: StaticBody2D
var colapso := -1.0
var puente_sec: StaticBody2D
var colapso_sec := -1.0
var puente_rearmado := false
var reserva_recuperada := false
var jefe_reloj := 0.0
var patron := 0
var jefe_golpe := false
var ataque_contacto := false
var jefe_activo := false
var jefe_x := 852.0
var impacto_apertura := false
var aperturas := 0
var ataques_evitados := 0
var jefe_brillo := 0.0
var cobertura_tiempo := 0.0
var cobertura_posicion := Vector2.ZERO
const CARGAMENTO_X := 920.0
var aviso_zona := -1
var cartel_tiempo := 0.0

func solido(rect: Rect2, un_lado := false) -> StaticBody2D:
	var cuerpo := StaticBody2D.new()
	var forma := CollisionShape2D.new()
	var caja := RectangleShape2D.new()
	caja.size = rect.size
	forma.shape = caja
	forma.one_way_collision = un_lado
	forma.position = rect.get_center()
	cuerpo.add_child(forma)
	add_child(cuerpo)
	return cuerpo

func _ready() -> void:
	# Foso bajo el tramo frágil: una caída devuelve al último apoyo.
	solido(Rect2(0, 160, 344, 40))
	if mundo == 0:
		solido(Rect2(392, 160, 168, 40))
		solido(Rect2(592, 160, 368, 40))
		puente_sec = solido(Rect2(560, 160, 32, 8))
	else:
		solido(Rect2(392, 160, 568, 40))
	puente = solido(Rect2(344, 160, 48, 8))
	if mundo == 1:
		# Refugio elevado opcional: se atraviesa desde abajo al saltar.
		solido(Rect2(344, 132, 72, 6), true)
	for r in [Rect2(210, 144, 32, 16), Rect2(485, 142, 24, 18), Rect2(600, 128, 48, 8), Rect2(706, 144, 24, 16)]:
		solido(r)
	enemigos = [{"x": 455.0, "base": 455.0, "vida": 2, "reloj": 0.0, "estado": 0, "golpe": false, "dir": 1.0}, {"x": 680.0, "base": 680.0, "vida": 2, "reloj": 0.0, "estado": 0, "golpe": false, "dir": -1.0}]
	nico = NICO.instantiate()
	nico.position = Vector2(36, 160)
	add_child(nico)
	var camara := Camera2D.new()
	camara.position = Vector2(0, -70)
	camara.limit_left = 0
	camara.limit_top = 0
	camara.limit_right = 960
	camara.limit_bottom = 180
	nico.add_child(camara)
	var capa := CanvasLayer.new()
	add_child(capa)
	hud = Label.new()
	hud.position = Vector2(5, 3)
	hud.add_theme_font_size_override("font_size", 9)
	capa.add_child(hud)
	texto = Label.new()
	texto.position = Vector2(6, 118)
	texto.size = Vector2(308, 58)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.add_theme_font_size_override("font_size", 10)
	capa.add_child(texto)
	mostrar(["TIERRA SILENTE: Vorrek saquea los refugios de esta Tierra ocupada." if mundo == 0 else "ÚLTIMA BRASA: Krann intercepta aire y alimentos de los supervivientes.", "Flechas: mover/saltar/agachar. A: disparar; S: correr; D: hablar; R: reiniciar.", "Jefe: evita el ataque para exponer las piezas. Un impacto por apertura dorada."])

func mostrar(lineas: Array[String]) -> void:
	dialogo_restante = lineas.duplicate()
	siguiente_dialogo()

func siguiente_dialogo() -> void:
	if dialogo_restante.is_empty():
		dialogo = ""
		nico.active = true
	else:
		dialogo = dialogo_restante.pop_front()
		nico.active = false
		nico.clear_input()
	texto.text = dialogo + ("  [D]" if dialogo != "" else "")

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_R:
		get_tree().reload_current_scene()
	elif event.keycode == KEY_D:
		if dialogo != "": siguiente_dialogo()
		else: interactuar()
		get_viewport().set_input_as_handled()

func interactuar() -> void:
	var x: float = nico.position.x
	if absf(x - 100) < 30:
		if mundo == 0:
			mostrar(["Ada: Esta foto muestra la ciudad antes de la conquista. Vorrek robó filtros y generadores.", "Ada: ¿De qué Tierra vienes? Nico: De la que aún cobra impuestos por los cráteres.", "Ada: El suelo marcado del túnel cede. Su vehículo protege dos anclajes: espera a que se expongan."])
		else:
			mostrar(["Tera: Krann roba suministros. La tormenta empuja; agáchate para resistir.", "Tera: Aquí un depósito de aire vale más que una corona. Nico: Mi banco discreparía.", "Tera: Su recolector barre el suelo. Salta el barrido y dispara a las dos piezas durante la pausa."])
	elif mundo == 1 and nico.health > 0 and absf(x - 380) < 20 and absf(nico.position.y - 132) < 12:
		if not reserva_recuperada:
			reserva_recuperada = true
			nico.health = mini(nico.health + 1, 3)
			mostrar(["Nico: Reserva de aire recuperada para el refugio."])
		else:
			mostrar(["Nico: La reserva ya está a salvo."])
	elif mundo == 0 and colapso_sec == 0 and (absf(x - 540) < 20 or absf(x - 610) < 20) and absf(nico.position.y - 160) < 24:
		puente_sec = solido(Rect2(560, 160, 32, 8))
		colapso_sec = -1
		puente_rearmado = true
		mostrar(["Nico: Puente de mantenimiento estabilizado."])
	elif absf(x - jefe_x) < 30 and absf(nico.position.y - 160) < 24 and not piezas.has(true) and not capturado:
		capturado = true
		mostrar(["Vorrek: ¡Los filtros eran mercancía! Nico: Para el refugio son agua. Quedas detenido." if mundo == 0 else "Krann: Nadie sobrevive aquí sin negociar. Nico: La justicia local decidirá si eso es negociar.", "D junto al cargamento para recuperar los suministros."])
	elif absf(x - CARGAMENTO_X) < 26 and absf(nico.position.y - 160) < 24 and capturado and not terminado:
		terminado = true
		var resultado := {"mission": 8 if mundo == 0 else 9, "complete": true, "criminal_captured": true, "supplies_restored": true, "mimesis_chart": mundo == 1}
		if mundo == 0:
			resultado["puente_rearmado"] = puente_rearmado
			mostrar(["Ada: Los filtros y generadores volverán a los refugios. Gracias, Nico.", "Nico: Mi Tierra está endeudada, pero aún es libre. No debería darlo por sentado.", "Contrato resuelto. La Oficina podrá tramitar el cobro."])
		else:
			resultado["reserva_refugio"] = reserva_recuperada
			mostrar(["Tera: Aire y alimentos para las estaciones. Krann será entregado a la justicia local.", "Tera: Encontré esta carta estelar en una nave abandonada. Señala Mímesis, casi borrado de los mapas.", "Ena: La ruta coincide con los registros de Lía y la insignia de Caldor. Hablaré por un canal seguro.", "Mara: Tramitaré la recompensa cuando regreses. Nico: El banco ya estará esperando.", "Ena: El director vigila nuestras comunicaciones. No transmitas la ruta en abierto."])
		mission_completed.emit(resultado)

func fire_shot(direction: int) -> void:
	var inicio := nico.global_position + Vector2(direction * 12, -25)
	var alcance: float = nico.shot_length
	# No confiar solo en el llamador: el rayo también limita impactos desde
	# esta interfaz, incluso si el controlador no calculó shot_length.
	var consulta := PhysicsRayQueryParameters2D.create(inicio, inicio + Vector2(direction * alcance, 0), 1)
	consulta.hit_from_inside = true
	var obstaculo := get_world_2d().direct_space_state.intersect_ray(consulta)
	if not obstaculo.is_empty(): alcance = minf(alcance, inicio.distance_to(obstaculo.position))
	last_shot = inicio
	last_end = inicio + Vector2(direction * alcance, 0)
	flash = 0.1
	var distancia := alcance + 1.0
	var objetivo := -1
	for i in enemigos.size():
		var e: Dictionary = enemigos[i]
		var dx: float = (e.x - inicio.x) * direction
		if e.vida > 0 and dx > 0 and dx <= alcance and dx < distancia and absf(inicio.y - 137.0) < 19:
			distancia = dx
			objetivo = i
	if objetivo >= 0:
		enemigos[objetivo].vida -= 1
		enemigos[objetivo].estado = 4
		enemigos[objetivo].reloj = 0.0
		last_end.x = enemigos[objetivo].x
		return
	if jefe_activo and reloj_phase() == 2 and not ataque_contacto and not impacto_apertura and not enemigos_vivos():
		for i in 2:
			if i != patron: continue
			var px: float = jefe_x - 20.0 + i * 42.0
			var dx: float = (px - inicio.x) * direction
			if piezas[i] and absf(inicio.y - 135.0) < 22 and dx > 0 and dx <= alcance:
				piezas[i] = false
				impacto_apertura = true
				jefe_brillo = 0.2
				last_end.x = px
				break

func contacto_sin_cobertura(enemigo_x: float) -> bool:
	# El centro del ataque cruza el torso bajo y solo consulta sólidos del mapa.
	var origen := Vector2(enemigo_x, nico.position.y - 10)
	var destino := Vector2(nico.position.x, nico.position.y - 10)
	var consulta := PhysicsRayQueryParameters2D.create(origen, destino, 1, [nico.get_rid()])
	consulta.hit_from_inside = true
	var impacto := get_world_2d().direct_space_state.intersect_ray(consulta)
	if not impacto.is_empty(): cobertura_posicion = impacto.position
	return impacto.is_empty()

func enemigos_vivos() -> bool:
	for e in enemigos:
		if e.vida > 0: return true
	return false

func reloj_phase() -> int:
	if jefe_reloj < 1.2: return 0
	if jefe_reloj < 1.9: return 1
	return 2

func _physics_process(delta: float) -> void:
	if dialogo == "" and nico.active:
		reloj += delta
		if mundo == 1 and fmod(reloj, 7.0) < 2.0 and nico.position.x > 320 and nico.position.x < 750:
			# Agacharse en suelo permite resistir parte de la ráfaga.
			nico.position.x -= (5.0 if nico.crouching else 25.0) * delta
		if mundo == 0 and colapso < 0 and nico.position.x > 344 and nico.position.x < 392 and nico.is_on_floor():
			colapso = 0.75
		if colapso > 0:
			colapso -= delta
			if colapso <= 0:
				puente.queue_free()
				colapso = 0
		if mundo == 0 and colapso_sec < 0 and nico.position.x > 560 and nico.position.x < 592 and nico.is_on_floor():
			colapso_sec = 0.75
		if colapso_sec > 0:
			colapso_sec -= delta
			if colapso_sec <= 0:
				puente_sec.queue_free()
				colapso_sec = 0
		if nico.position.y > 210:
			var caida_sec := mundo == 0 and nico.position.x > 512 and nico.position.x < 610
			nico.position = Vector2(536 if caida_sec else 320, 150)
			nico.velocity = Vector2.ZERO
			nico.receive_hit()
			if colapso == 0:
				puente = solido(Rect2(344, 160, 48, 8))
				colapso = -1
			if colapso_sec == 0:
				puente_sec = solido(Rect2(560, 160, 32, 8))
				colapso_sec = -1
		for e in enemigos:
			if e.vida <= 0: continue
			e.reloj += delta
			var distancia: float = nico.position.x - e.x
			if e.estado == 0:
				if absf(distancia) < 100:
					e.dir = signf(distancia)
					e.x = clampf(e.x + signf(distancia) * 25.0 * delta, e.base - 40, e.base + 40)
				else:
					e.x += e.dir * 12.0 * delta
					if absf(e.x - e.base) >= 38: e.dir = -e.dir
				if absf(distancia) < 32:
					e.estado = 1
					e.reloj = 0.0
					e.dir = signf(distancia)
			elif e.estado == 1 and e.reloj > 0.7:
				e.estado = 2
				e.reloj = 0.0
				e.golpe = false
			elif e.estado == 2:
				e.x = clampf(e.x + e.dir * 32.0 * delta, e.base - 40, e.base + 40)
				if absf(distancia) < 33 and absf(nico.position.y - 160) < 24 and not e.golpe:
					if contacto_sin_cobertura(e.x):
						e.golpe = nico.receive_hit()
					else:
						cobertura_tiempo = 0.2
				if e.reloj > 0.45:
					e.estado = 3
					e.reloj = 0.0
			elif e.estado == 3 and e.reloj > 0.7:
				e.estado = 0
			elif e.estado == 4 and e.reloj > 0.25:
				e.estado = 3
				e.reloj = 0.0
		if nico.position.x > 735 and not enemigos_vivos() and piezas.has(true): jefe_activo = true
		if jefe_activo and piezas.has(true):
			nico.position.x = maxf(735.0, nico.position.x)
			jefe_reloj += delta
			if jefe_reloj >= 3.7:
				jefe_reloj = 0
				patron = 1 - patron
				if not ataque_contacto: ataques_evitados += 1
				jefe_golpe = false
				ataque_contacto = false
				impacto_apertura = false
				aperturas += 1
			if reloj_phase() == 1 and patron == 0:
				jefe_x = lerpf(852.0, 760.0, clampf((jefe_reloj - 1.2) / 0.7, 0.0, 1.0))
			elif reloj_phase() != 1:
				jefe_x = move_toward(jefe_x, 852.0, 110.0 * delta)
			if reloj_phase() == 1:
				var en_rango: bool = absf(nico.position.x - jefe_x) < 32 if patron == 0 else jefe_reloj < 1.48
				if en_rango and nico.position.y > 140:
					ataque_contacto = true
					if not jefe_golpe: jefe_golpe = nico.receive_hit()
	nico.position.x = clampf(nico.position.x, 8, 948)
	cobertura_tiempo = maxf(0, cobertura_tiempo - delta)
	flash = maxf(0, flash - delta)
	jefe_brillo = maxf(0, jefe_brillo - delta)
	cartel_tiempo = maxf(0, cartel_tiempo - delta)
	var zona := mini(2, int(nico.position.x / 320))
	if zona != aviso_zona:
		aviso_zona = zona
		cartel_tiempo = 3.0
	var zonas := ["SUBURBIO / REFUGIO", "TÚNEL DE METRO", "TORRE DE ALMACÉN"] if mundo == 0 else ["ESTACIÓN EN RUINAS", "DESIERTO DE VIDRIO", "DEPÓSITO DE EMERGENCIA"]
	var jefe := "derrotado" if not piezas.has(true) else ("DORADO: DISPARA" if reloj_phase() == 2 and piezas[patron] and not impacto_apertura and not ataque_contacto else ("BLINDADO" if reloj_phase() == 2 else ("ATAQUE: SALTA" if reloj_phase() == 1 else ("AVISO: EMBESTIDA" if patron == 0 else "AVISO: BARRIDO"))))
	hud.text = "%s   VIDA %d\n%s" % [zonas[zona], nico.health, "R: reintentar" if nico.health <= 0 else ("JEFE: " + jefe if nico.position.x > 735 and not enemigos_vivos() else "D: hablar   A: disparar")]
	if mundo == 1 and nico.position.x > 320 and nico.position.x < 735 and fmod(reloj, 7.0) < 2.0 and nico.health > 0:
		hud.text += "\nRÁFAGA: ABAJO PARA RESISTIR"
	queue_redraw()

func dibujar_sprite(origen: Rect2, destino: Rect2) -> void:
	draw_texture_rect_region(ARTE, destino, origen)

func parallax_desplazamientos() -> Vector2i:
	# Cámara sin suavizado, redondeada a píxeles enteros como los planos.
	var izquierda := clampf(nico.position.x - 160.0, 0.0, 640.0)
	return Vector2i(roundi(izquierda * 0.85), roundi(izquierda * 0.65))

func _draw() -> void:
	# Fondos a resolución nativa: no agrandar el tamaño de sus píxeles.
	for zona in 3:
		var fondo := FONDO_TIERRA if mundo == 0 else FONDOS
		var origen_y := 0 if mundo == 0 else 160
		draw_texture_rect_region(fondo, Rect2(zona * 320, 0, 320, 160), Rect2(zona * 320, origen_y, 320, 160))
	var desplazamientos := parallax_desplazamientos()
	for tile in range(-2, 4):
		draw_texture_rect_region(PARALLAX_LEJOS, Rect2(tile * 640 + desplazamientos.x, 0, 640, 110), Rect2(0, mundo * 110, 640, 110))
		draw_texture_rect_region(PARALLAX_MEDIO, Rect2(tile * 640 + desplazamientos.y, 0, 640, 110), Rect2(0, mundo * 110, 640, 110))
	if mundo == 0:
		draw_texture(FILTRO_REFUGIO, Vector2(145, 120))
	else:
		draw_texture(OXIGENO_REFUGIO, Vector2(145, 120))
	for x in range(0, 960, 16):
		if x >= 344 and x < 392 and colapso == 0: continue
		if mundo == 0 and x >= 560 and x < 592 and colapso_sec == 0: continue
		dibujar_sprite(Rect2(0 if mundo == 0 else 16, 48, 16, 16), Rect2(x, 160, 16, 16))
	if mundo == 1:
		# Plataforma y reserva opcional; no sustituyen el cargamento principal.
		draw_rect(Rect2(344, 132, 72, 6), Color("73594e"))
		draw_rect(Rect2(344, 132, 72, 2), Color("d6ad88"))
		for x in range(348, 416, 12):
			draw_rect(Rect2(x, 135, 3, 1), Color("e8c4a1"))
		if not reserva_recuperada:
			draw_texture(OXIGENO_REFUGIO, Vector2(364, 92))
			draw_string_outline(ThemeDB.fallback_font, Vector2(350, 76), "D: RESERVA", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, 2, Color("1d2930"))
			draw_string(ThemeDB.fallback_font, Vector2(350, 76), "D: RESERVA", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
	for r in [Rect2(210, 144, 32, 16), Rect2(485, 142, 24, 18), Rect2(600, 128, 48, 8), Rect2(706, 144, 24, 16)]:
		dibujar_sprite(Rect2(32 if mundo == 0 else 48, 48, 16, 16), r)
	if mundo == 0 and colapso != 0:
		for x in range(344, 392, 8): draw_line(Vector2(x, 160), Vector2(x + 4, 165), Color("f3c77a"), 1)
	if mundo == 0:
		if colapso_sec != 0:
			for x in range(560, 592, 8): draw_line(Vector2(x, 160), Vector2(x + 4, 165), Color("f3c77a"), 1)
		for x in [540, 610]:
			draw_rect(Rect2(x - 4, 148, 8, 12), Color("334b51"))
			draw_rect(Rect2(x - 2, 150, 4, 4), Color("f2ca78") if colapso_sec == 0 else Color("81b5a7"))
			if colapso_sec == 0:
				draw_string_outline(ThemeDB.fallback_font, Vector2(x - 23, 110), "D: REARMAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, 2, Color("1d2930"))
				draw_string(ThemeDB.fallback_font, Vector2(x - 23, 110), "D: REARMAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
	draw_texture_rect_region(TESTIGOS_IDLE, Rect2(88, 120, 24, 40), Rect2((int(reloj * 4) % 4) * 24, mundo * 40, 24, 40))
	draw_string(ThemeDB.fallback_font, Vector2(85, 116), "ADA [D]" if mundo == 0 else "TERA [D]", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	for e in enemigos:
		if e.vida > 0:
			var sacudida: float = 2.0 if e.estado == 4 and int(e.reloj * 20) % 2 == 0 else 0.0
			var frame: int = int(reloj * 7) % 4 if e.estado == 0 else 4 if e.estado == 1 else 5 if e.estado == 2 else 6 if e.estado == 3 else 7
			draw_set_transform(Vector2(e.x + sacudida, 160), 0.0, Vector2(-1 if e.dir > 0 else 1, 1))
			draw_texture_rect_region(ENEMIGOS_V2, Rect2(-20, -40, 40, 40), Rect2(frame * 40, mundo * 40, 40, 40))
			draw_set_transform(Vector2.ZERO)
			if e.estado == 1: draw_string(ThemeDB.fallback_font, Vector2(e.x - 3, 124), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("ffce7a"))
	if jefe_activo and piezas.has(true) and reloj_phase() < 2:
		var color := Color("ff654f") if reloj_phase() == 1 else Color("f0ca67")
		if patron == 1:
			draw_rect(Rect2(735, 155, 225, 3), color)
			for x in range(740, 960, 12): draw_line(Vector2(x, 153), Vector2(x + 4, 149), color)
		else:
			draw_rect(Rect2(735, 155, 150, 3), color)
			for x in range(750, 850, 20): draw_line(Vector2(x, 151), Vector2(x - 6, 151), color, 2)
	if jefe_activo and piezas.has(true):
		for y in range(110, 158, 8): draw_line(Vector2(735, y), Vector2(735, y + 4), Color("8cb9be"))
	var vibracion := -1.0 if jefe_activo and reloj_phase() == 0 and int(jefe_reloj * 12) % 2 == 0 else 0.0
	var frame_jefe := int(reloj * 6) % 2
	if not piezas.has(true): frame_jefe = 7
	elif jefe_brillo > 0: frame_jefe = 6
	elif jefe_activo and reloj_phase() == 0: frame_jefe = 2
	elif jefe_activo and reloj_phase() == 1: frame_jefe = 3 + int(reloj * 10) % 2 if patron == 0 else 5
	elif jefe_activo and reloj_phase() == 2: frame_jefe = 1
	draw_texture_rect_region(JEFES_V2, Rect2(jefe_x - 40 + vibracion, 112, 80, 48), Rect2(frame_jefe * 80, mundo * 48, 80, 48))
	if jefe_brillo > 0: draw_rect(Rect2(jefe_x - 27, 124, 54, 24), Color(1, 1, 1, 0.45))
	if jefe_activo and piezas.has(true) and reloj_phase() == 1 and patron == 0:
		for i in 3: draw_line(Vector2(jefe_x + 33 + i * 5, 148 - i * 4), Vector2(jefe_x + 38 + i * 5, 148 - i * 4), Color("e9b66f"))
	for i in 2:
		if piezas[i]: draw_rect(Rect2(jefe_x - 24 + i * 42, 130, 7, 8), Color("f5ca71") if jefe_activo and i == patron and reloj_phase() == 2 and not impacto_apertura and not ataque_contacto else Color("6b9ab7"))
	if not piezas.has(true) and not capturado:
		draw_string(ThemeDB.fallback_font, Vector2(jefe_x - 24, 113), "CAPTURAR [D]", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	elif capturado:
		draw_string(ThemeDB.fallback_font, Vector2(jefe_x - 20, 113), "DETENIDO", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	if not terminado:
		dibujar_sprite(Rect2(32 if mundo == 0 else 48, 48, 16, 16), Rect2(CARGAMENTO_X - 8, 144, 16, 16))
		if capturado: draw_string(ThemeDB.fallback_font, Vector2(CARGAMENTO_X - 23, 138), "SUMINISTROS [D]", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	if mundo == 1 and fmod(reloj, 7.0) < 2.0:
		for i in 12:
			var x := fmod(i * 87.0 - reloj * 55.0 + 1400, 960)
			draw_line(Vector2(x, 55 + i * 7), Vector2(x + 9, 53 + i * 7), Color("d7ad8d"), 1)
	if cobertura_tiempo > 0:
		draw_line(cobertura_posicion + Vector2(-3, -5), cobertura_posicion + Vector2(3, 1), Color("ffe6a2"), 1)
		draw_line(cobertura_posicion + Vector2(3, -5), cobertura_posicion + Vector2(-3, 1), Color("ffe6a2"), 1)
		draw_string(ThemeDB.fallback_font, nico.position + Vector2(-22, -48), "CUBIERTO", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("ffe6a2"))
	if flash > 0: draw_line(last_shot, last_end, Color("fff09c"), 2)
