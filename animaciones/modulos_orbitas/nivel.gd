extends Node2D

signal contract_resolved(world: String, result: Dictionary)

@export_enum("Helíade", "Nocturna") var mundo := 0
const NICO = preload("res://scenes/nico_sala.tscn")
const HELIADE_BG = preload("res://modulos_orbitas/costa_v1.png")
const HELIADE_STELE = preload("res://modulos_orbitas/estela_solar_v1.png")
const NOCTURNA_LANTERN = preload("res://modulos_orbitas/farol_apagado_v1.png")
const NOCTURNA_BG = preload("res://modulos_orbitas/ciudad_v1.png")
const PLANO_LEJOS = preload("res://modulos_orbitas/plano_lejos_v1.png")
const PLANO_MEDIO = preload("res://modulos_orbitas/plano_medio_v1.png")
const NEREA_IDLE = preload("res://modulos_orbitas/nerea_idle_v1.png")
const RHEL_IDLE = preload("res://modulos_orbitas/rhel_idle_v1.png")
const AUTOMATA_IDLE = preload("res://modulos_orbitas/automata_idle_v1.png")
const VESPERA = preload("res://modulos_orbitas/vespera.png")
const ESBIRRO_IDLE = preload("res://modulos_orbitas/esbirro_idle_v1.png")
const TALOS = preload("res://modulos_orbitas/talos.png")
const COLOSO = preload("res://modulos_orbitas/coloso.png")
var player: CharacterBody2D
var hud: Label
var dialog: Label
var camera: Camera2D
var switches := [false, false]
var lanzas_desactivadas := false
var ala_suministro := false
var guards := []
var boss_health := 5
var boss_phase := 0.0
var boss_x := 1110.0
var focus_time := 0.0
var luz_calle_tiempo := 0.0
var elapsed := 0.0
var finished := false
var captured := false
var lines: Array[String] = []
var message := ""
var message_time := 0.0
var projectiles: Array[Dictionary] = []
var projectile_clock := 1.2
var hazard_cooldown := 0.0
var platforms: Array = []

func _ready() -> void:
	var ground := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	var suelo_largo := 1600 if mundo == 0 else 1280
	box.size = Vector2(suelo_largo, 32)
	shape.shape = box
	shape.position = Vector2(suelo_largo / 2.0, 176)
	ground.add_child(shape)
	add_child(ground)
	platforms = [Rect2(235, 142, 64, 8), Rect2(518, 142, 64, 8)] if mundo == 0 else [Rect2(245, 142, 64, 8), Rect2(530, 140, 64, 8)]
	if mundo == 0: platforms.append(Rect2(1395, 142, 64, 8))
	for area in platforms:
		var ledge := StaticBody2D.new()
		var collision := CollisionShape2D.new()
		var platform_shape := RectangleShape2D.new()
		platform_shape.size = area.size
		collision.shape = platform_shape
		collision.position = area.position + area.size / 2
		ledge.add_child(collision)
		add_child(ledge)
	player = NICO.instantiate()
	player.position = Vector2(45, 160)
	add_child(player)
	camera = Camera2D.new()
	camera.position = Vector2(0, -70)
	camera.limit_left = 0
	camera.limit_right = 1600 if mundo == 0 else 1280
	camera.limit_top = 0
	camera.limit_bottom = 180
	player.add_child(camera)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(5, 3)
	hud.add_theme_font_size_override("font_size", 8)
	hud.add_theme_color_override("font_outline_color", Color("27212f"))
	hud.add_theme_constant_override("outline_size", 2)
	layer.add_child(hud)
	dialog = Label.new()
	dialog.position = Vector2(6, 122)
	dialog.size = Vector2(308, 54)
	dialog.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog.add_theme_font_size_override("font_size", 9)
	dialog.add_theme_color_override("font_color", Color.WHITE)
	dialog.add_theme_color_override("font_outline_color", Color.BLACK)
	dialog.add_theme_constant_override("outline_size", 3)
	layer.add_child(dialog)
	guards = [{"x": 420.0, "home": 420.0, "hp": 2, "phase": 0.0}, {"x": 670.0, "home": 670.0, "hp": 2, "phase": 1.0}]
	show_message("D: hablar / activar   A: disparar\nFlechas: mover y saltar   S: correr", 8)

func show_message(text: String, seconds := 4.0) -> void:
	message = text
	message_time = seconds

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_R:
		reset_level()
	elif event.keycode == KEY_D:
		interact()

func reset_level() -> void:
	player.reset_at(Vector2(45, 160))
	switches = [false, false]
	lanzas_desactivadas = false
	ala_suministro = false
	guards = [{"x": 420.0, "home": 420.0, "hp": 2, "phase": 0.0}, {"x": 670.0, "home": 670.0, "hp": 2, "phase": 1.0}]
	boss_health = 5
	boss_phase = 0.0
	boss_x = 1110.0
	focus_time = 0.0
	luz_calle_tiempo = 0.0
	elapsed = 0.0
	projectile_clock = 1.2
	hazard_cooldown = 0.0
	projectiles.clear()
	lines.clear()
	finished = false
	captured = false
	show_message("Nivel reiniciado.")

func interact() -> void:
	if player.health <= 0:
		return
	var x := player.position.x
	if not lines.is_empty():
		show_message(lines.pop_front(), 8)
		return
	if absf(x - 100) < 40:
		if mundo == 0:
			lines.assign(["Nerea: Su oráculo es una máquina. Ha secuestrado a quienes lo descubrieron.", "Nico: ¿Y el destino?", "Nerea: Exige una donación.", "Nico: Pues que el destino me haga factura.", "Nerea: Dos interruptores abren la puerta. La palanca corta lanzas; salta el rayo."])
			show_message("Nerea: Talos roba tributos a nuestras caravanas.", 8)
		else:
			lines.assign(["Rhel: Véspera retiene plasma médico y chantajea a los distritos.", "Nico: Yo juzgo por el expediente fiscal.", "Rhel: Un traficante tenía una cara distinta cada vez. Es solo un rumor.", "Rhel: D prolonga la luz y detiene matones. El foco expone a Véspera.", "Rhel: En la fábrica, el haz móvil protege mientras te acompaña."])
			show_message("Dr. Rhel: No juzgues a un planeta por sus colmillos.", 8)
	elif mundo == 0 and absf(x - 280) < 35 and absf(player.position.y - 142) < 24:
		switches[0] = true
		show_message("Primer mecanismo activado.")
	elif mundo == 0 and absf(x - 570) < 35 and absf(player.position.y - 142) < 24:
		switches[1] = true
		show_message("Segundo mecanismo activado. Puerta abierta.")
	elif mundo == 0 and absf(x - 500) < 24 and absf(player.position.y - 160) < 24:
		lanzas_desactivadas = true
		show_message("Lanzas de la puerta desactivadas.")
	elif mundo == 1 and absf(x - 360) < 24 and absf(player.position.y - 160) < 24:
		luz_calle_tiempo = 5.0
		show_message("Lámpara de calle activa durante cinco segundos.")
	elif mundo == 1 and absf(x - 950) < 40 and absf(player.position.y - 160) < 24 and boss_health > 0:
		focus_time = 5.0
		show_message("Foco activo: Véspera vulnerable durante cinco segundos.")
	elif boss_health <= 0 and absf(x - boss_x) < 55 and absf(player.position.y - 160) < 24 and not captured:
		captured = true
		show_message("Talos detenido. Recupera las pruebas en el terminal." if mundo == 0 else "Véspera detenida. Libera los suministros médicos.", 7)
	elif mundo == 0 and captured and absf(x - 1450) < 24 and absf(player.position.y - 160) < 24:
		if ala_suministro:
			show_message("El suministro ya fue utilizado.")
		elif player.health >= 3:
			show_message("Salud completa. El suministro queda disponible.")
		else:
			ala_suministro = true
			player.health = mini(player.health + 1, 3)
			show_message("Suministro de servicio: +1 de salud.")
	elif captured and ((mundo == 0 and absf(x - 1220) < 30) or (mundo == 1 and x > 1190)) and absf(player.position.y - 160) < 24 and not finished:
		finished = true
		show_message("Fraude expuesto. Talos detenido.\nRusk: Eficiente. Pase al siguiente expediente." if mundo == 0 else "Véspera detenida. Suministros médicos liberados.", 10)
		var outcome := {"captured": true, "evidence_recovered": true}
		if mundo == 0:
			outcome["fraud_exposed"] = true
			outcome["ala_suministro"] = ala_suministro
		else: outcome["medical_supplies_released"] = true
		contract_resolved.emit("heliade" if mundo == 0 else "nocturna", outcome)
	else:
		show_message("No hay nada que activar aquí.", 2)

func fire_shot(direction: int) -> void:
	var px := player.position.x
	var target := INF
	var selected := -1
	for i in range(guards.size()):
		var g: Dictionary = guards[i]
		var distance: float = (g.x - px) * direction
		if g.hp > 0 and distance > 0 and distance < 150 and distance < target:
			selected = i
			target = distance
	var bd := (boss_x - px) * direction
	if boss_health > 0 and bd > 0 and bd < 150 and bd < target and px > 850:
		if (mundo == 0 and boss_phase >= 2.0) or (mundo == 1 and focus_time > 0):
			boss_health -= 1
			if boss_health == 0:
				projectiles.clear()
			show_message("Articulación dañada." if mundo == 0 else "Véspera alcanzada.", 1)
		else:
			show_message("Espera a la apertura." if mundo == 0 else "Activa el foco con D.", 2)
	elif selected >= 0:
		var g: Dictionary = guards[selected]
		if g.phase > 1.4 or (mundo == 1 and lit_zone(g.x)):
			g.hp -= 1
			g.phase = 0.0
		else:
			show_message("Guardia protegido: espera el destello dorado.", 2)

func haz_fabrica_x() -> float:
	# Un vaivén completo tarda ocho segundos; dibujo y colisión usan el mismo píxel.
	var t := fposmod(elapsed, 8.0) / 4.0
	var progreso := t if t <= 1.0 else 2.0 - t
	return roundf(580.0 + 140.0 * progreso)

func lit_zone(x: float) -> bool:
	if mundo == 1 and absf(x - haz_fabrica_x()) <= 15.0:
		return true
	for lamp in range(200, 900, 200):
		if x >= lamp and x <= lamp + 30 and ((lamp == 400 and luz_calle_tiempo > 0) or fmod(elapsed + lamp / 200.0, 4.0) < 2.0):
			return true
	return false

func _physics_process(delta: float) -> void:
	elapsed += delta
	message_time = maxf(0, message_time - delta)
	focus_time = maxf(0, focus_time - delta)
	luz_calle_tiempo = maxf(0, luz_calle_tiempo - delta)
	hazard_cooldown = maxf(0, hazard_cooldown - delta)
	if mundo == 0 and not (switches[0] and switches[1]):
		player.position.x = minf(player.position.x, 780.0)
	var limite_derecho := 1585.0 if mundo == 0 and captured else 1265.0
	player.position.x = clampf(player.position.x, 8, limite_derecho)
	for g in guards:
		g.phase = fmod(g.phase + delta, 2.5)
		var inmovilizado: bool = mundo == 1 and lit_zone(g.x)
		if g.hp > 0 and not inmovilizado and absf(player.position.x - g.x) < 100 and absf(player.position.x - g.x) > 28:
			g.x = clampf(g.x + signf(player.position.x - g.x) * (25 if mundo == 0 else 42) * delta, g.home - 35, g.home + 35)
		if g.hp > 0 and not inmovilizado and absf(player.position.x - g.x) < 24 and player.position.y > 137 and g.phase > 0.8 and g.phase < 1.4 and not (mundo == 1 and lit_zone(player.position.x)):
			player.receive_hit()
	if mundo == 0 and ((player.position.x > 315 and player.position.x < 345) or (not lanzas_desactivadas and player.position.x > 735 and player.position.x < 765)) and fmod(elapsed, 3.0) > 2.0 and player.position.y > 136 and hazard_cooldown <= 0:
		if player.receive_hit(): hazard_cooldown = 1.0
	# Pórtico solar: aviso de 0,8 s, barrido bajo breve y recuperación.
	if mundo == 0 and ((player.position.x > 610.0 and player.position.x < 650.0) or (captured and player.position.x > 1320.0 and player.position.x < 1360.0)) and player.position.y > 145.0 and 0.8 <= fmod(elapsed, 4.0) and fmod(elapsed, 4.0) < 1.1:
		player.receive_hit()
	if player.position.x > 850 and boss_health > 0:
		boss_phase = fmod(boss_phase + delta, 3.5)
		if mundo == 0:
			if boss_phase > 1.2 and boss_phase < 1.7 and absf(player.position.x - boss_x) <= 155 and player.position.y > 151:
				player.receive_hit()
		else:
			boss_x = 1100 + 35 * sin(elapsed * 1.8)
			projectile_clock -= delta
			if projectile_clock <= 0:
				var direction := signf(player.position.x - boss_x)
				if direction == 0: direction = -1.0
				projectiles.append({"position": Vector2(boss_x + direction * 15, 135), "direction": direction})
				projectile_clock = 1.5
	for i in range(projectiles.size() - 1, -1, -1):
		var projectile: Dictionary = projectiles[i]
		projectile.position.x += projectile.direction * 80 * delta
		if lit_zone(projectile.position.x):
			projectiles.remove_at(i)
		elif absf(projectile.position.x - player.position.x) < 10 and player.position.y > 135:
			player.receive_hit()
			projectiles.remove_at(i)
		elif projectile.position.x < 0 or projectile.position.x > 1280:
			projectiles.remove_at(i)
	var objective := "Interruptores %d/2" % (int(switches[0]) + int(switches[1])) if mundo == 0 else "Foco: D junto a la consola"
	if mundo == 1 and focus_time > 0 and boss_health > 0:
		objective = "Foco activo: %ds" % ceili(focus_time)
	if boss_health <= 0: objective = "D: detener objetivo" if not captured else "D: recuperar pruebas" if mundo == 0 else "D: liberar suministros"
	if finished: objective = "CONTRATO RESUELTO"
	hud.text = "%s  VIDA %d   %s\nA disparar  D interactuar  R reiniciar" % ["HELIADE" if mundo == 0 else "NOCTURNA", player.health, objective]
	if player.health <= 0: message = "Nico incapacitado. R para reiniciar."; message_time = 1
	dialog.text = message if message_time > 0 else ""
	queue_redraw()

func ala_bloqueada() -> bool:
	return mundo == 0 and not captured

func desplazamiento_planos() -> Vector2i:
	var izquierda := clampf(player.position.x - 160.0, 0.0, 1280.0 if mundo == 0 else 960.0)
	return Vector2i(roundi(izquierda * 0.85), roundi(izquierda * 0.65))

func _draw() -> void:
	if mundo == 0:
		for x in [0, 640, 1280]:
			draw_texture(HELIADE_BG, Vector2(x, 0))
	else:
		for x in [0, 640]:
			draw_texture(NOCTURNA_BG, Vector2(x, 0))
	var planos := desplazamiento_planos()
	for tile in range(-2, 5):
		draw_texture_rect_region(PLANO_LEJOS, Rect2(tile * 640 + planos.x, 0, 640, 100), Rect2(0, mundo * 100, 640, 100))
		draw_texture_rect_region(PLANO_MEDIO, Rect2(tile * 640 + planos.y, 0, 640, 100), Rect2(0, mundo * 100, 640, 100))
	if mundo == 0:
		for x in [155, 870]:
			draw_texture(HELIADE_STELE, Vector2(x, 120))
	else:
		# Apagados y decorativos: no representan las zonas de luz jugables.
		for x in [145, 865]:
			draw_texture(NOCTURNA_LANTERN, Vector2(x, 120))
	var dark := Color("3a394a") if mundo == 1 else Color("80594d")
	var stone := Color("a9a1a8") if mundo == 1 else Color("e9d4b1")
	for area in platforms:
		draw_rect(area, dark)
		draw_rect(Rect2(area.position, Vector2(area.size.x, 3)), stone)
		for x in range(int(area.position.x) + 8, int(area.end.x), 16):
			draw_line(Vector2(x, area.position.y + 3), Vector2(x, area.end.y - 1), stone)
	draw_texture_rect_region(NEREA_IDLE if mundo == 0 else RHEL_IDLE, Rect2(76, 104, 48, 56), Rect2((int(elapsed * 4) % 4) * 48, 0, 48, 56))
	if mundo == 0:
		for i in range(2):
			var x: int = [280, 570][i]
			draw_rect(Rect2(x - 7, 127, 14, 15), dark)
			draw_rect(Rect2(x - 5, 129, 10, 9), Color("e5c574") if switches[i] else Color("559c9d"))
			draw_line(Vector2(x - 3, 136), Vector2(x + (3 if switches[i] else -3), 130), Color.WHITE, 1)
		draw_rect(Rect2(492, 142, 16, 18), dark)
		draw_rect(Rect2(494, 144, 12, 9), Color("7cc9ae") if lanzas_desactivadas else Color("e5c574"))
		var texto_palanca := "LANZAS DESACTIVADAS" if lanzas_desactivadas else "D: DESARMAR LANZAS"
		draw_string_outline(ThemeDB.fallback_font, Vector2(460, 110), texto_palanca, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, 2, Color("263037"))
		draw_string(ThemeDB.fallback_font, Vector2(460, 110), texto_palanca, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
		if not (switches[0] and switches[1]):
			draw_rect(Rect2(782, 75, 10, 85), dark)
			for y in range(80, 160, 12): draw_rect(Rect2(784, y, 6, 3), stone)
		# Emisores y dos estados claramente distinguibles: aviso y descarga.
		draw_rect(Rect2(605, 143, 5, 17), dark)
		draw_rect(Rect2(650, 143, 5, 17), dark)
		draw_rect(Rect2(606, 145, 3, 4), Color("f1ca72"))
		draw_rect(Rect2(651, 145, 3, 4), Color("f1ca72"))
		var rayo_t := fmod(elapsed, 4.0)
		if rayo_t < 0.8:
			draw_line(Vector2(610, 151), Vector2(650, 151), Color("eac16e"), 1)
		elif rayo_t < 1.1:
			draw_rect(Rect2(610, 146, 40, 8), Color("ec795b"))
			draw_line(Vector2(610, 150), Vector2(650, 150), Color("fff1bd"), 2)
		if ala_bloqueada():
			# Señaliza el límite existente; no añade colisión ni altera el recorrido.
			draw_rect(Rect2(1273, 94, 10, 66), dark)
			for y in range(98, 158, 12): draw_rect(Rect2(1275, y, 6, 3), stone)
			var aviso_ala := "ALA: CAPTURA A TALOS"
			draw_string_outline(ThemeDB.fallback_font, Vector2(1220, 86), aviso_ala, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, 2, Color("263037"))
			draw_string(ThemeDB.fallback_font, Vector2(1220, 86), aviso_ala, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
		if captured:
			for x in [1315, 1360]:
				draw_rect(Rect2(x, 143, 5, 17), dark)
				draw_rect(Rect2(x + 1, 145, 3, 4), Color("f1ca72"))
			if rayo_t < 0.8:
				draw_line(Vector2(1320, 151), Vector2(1360, 151), Color("eac16e"), 1)
			elif rayo_t < 1.1:
				draw_rect(Rect2(1320, 146, 40, 8), Color("ec795b"))
				draw_line(Vector2(1320, 150), Vector2(1360, 150), Color("fff1bd"), 2)
			draw_rect(Rect2(1442, 142, 16, 18), dark)
			draw_rect(Rect2(1444, 144, 12, 9), Color("6e87a4") if ala_suministro else Color("7cc9ae"))
			var texto_ala := "USADO" if ala_suministro else "D: +1 SALUD"
			draw_string_outline(ThemeDB.fallback_font, Vector2(1427, 110), texto_ala, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, 2, Color("263037"))
			draw_string(ThemeDB.fallback_font, Vector2(1427, 110), texto_ala, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
			draw_string_outline(ThemeDB.fallback_font, Vector2(1200, 100), "ALA DE SERVICIO OPCIONAL →", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, 2, Color("263037"))
			draw_string(ThemeDB.fallback_font, Vector2(1200, 100), "ALA DE SERVICIO OPCIONAL →", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
		var phase := fmod(elapsed, 3.0)
		for x in [315, 735]:
			draw_rect(Rect2(x, 156, 30, 4), dark)
			if x == 735 and lanzas_desactivadas:
				draw_rect(Rect2(x, 155, 30, 2), Color("7cc9ae"))
			elif phase > 2.0:
				for spike in range(x, x + 30, 6):
					draw_colored_polygon(PackedVector2Array([Vector2(spike, 156), Vector2(spike + 3, 144), Vector2(spike + 6, 156)]), Color("e9d5b6"))
			elif phase > 1.5:
				draw_rect(Rect2(x, 155, 30, 2), Color("edbd64"))
	else:
		draw_rect(Rect2(353, 143, 14, 17), dark)
		draw_rect(Rect2(355, 145, 10, 8), Color("e8bf70") if luz_calle_tiempo > 0 else Color("6e87a4"))
		var texto_luz := "LUZ: %ds" % ceili(luz_calle_tiempo) if luz_calle_tiempo > 0 else "D: LUZ DE CALLE"
		draw_string_outline(ThemeDB.fallback_font, Vector2(329, 110), texto_luz, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, 2, Color("263037"))
		draw_string(ThemeDB.fallback_font, Vector2(329, 110), texto_luz, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
		# Haz de fábrica: vaivén sobre un carril, misma cobertura que las lámparas.
		var haz_x := haz_fabrica_x()
		draw_line(Vector2(580, 66), Vector2(720, 66), Color("728895"), 2)
		draw_rect(Rect2(haz_x - 5, 62, 10, 8), Color("d3bb83"))
		draw_rect(Rect2(haz_x - 15, 70, 30, 90), Color(0.85, 0.78, 0.48, 0.18))
		for x in range(200, 900, 200):
			draw_rect(Rect2(x + 10, 65, 10, 8), Color("c5ab7b"))
			if lit_zone(x + 1): draw_rect(Rect2(x, 73, 30, 87), Color(0.85, 0.78, 0.48, 0.18))
		draw_rect(Rect2(943, 137, 14, 23), dark)
		draw_rect(Rect2(945, 139, 10, 8), Color("e8d580") if focus_time > 0 else Color("6e87a4"))
	for g in guards:
		if g.hp > 0:
			var frame := 0 if mundo == 1 and lit_zone(g.x) else int(elapsed * 6) % 4
			draw_texture_rect_region(AUTOMATA_IDLE if mundo == 0 else ESBIRRO_IDLE, Rect2(g.x - 24, 104, 48, 56), Rect2(frame * 48, 0, 48, 56))
			draw_rect(Rect2(g.x - 10, 100, 20, 3), Color("e6c56d") if g.phase > 1.4 or (mundo == 1 and lit_zone(g.x)) else Color("6f9fc1"))
			if mundo == 1 and lit_zone(g.x):
				draw_string(ThemeDB.fallback_font, Vector2(g.x - 8, 96), "LUZ", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color("ffecab"))
	if boss_health > 0:
		draw_texture(COLOSO if mundo == 0 else VESPERA, Vector2(boss_x - (48 if mundo == 0 else 24), 88 if mundo == 0 else 104))
		if mundo == 0 and boss_phase > 0.65 and boss_phase < 1.7:
			draw_rect(Rect2(boss_x - 155, 156, 310, 4), Color("e4bd65") if boss_phase < 1.2 else Color("e57162"))
		elif mundo == 1 and focus_time > 0:
			draw_colored_polygon(PackedVector2Array([Vector2(boss_x - 5, 65), Vector2(boss_x + 5, 65), Vector2(boss_x + 26, 160), Vector2(boss_x - 26, 160)]), Color(0.95, 0.85, 0.53, 0.16))
		if mundo == 1 and projectile_clock < 0.55:
			draw_rect(Rect2(boss_x - 4, 115, 8, 4), Color("efb5ce"))
			if is_instance_valid(player):
				var aim := signf(player.position.x - boss_x)
				draw_line(Vector2(boss_x, 132), Vector2(boss_x + 25 * aim, 132), Color("efb5ce"), 1)
		draw_rect(Rect2(boss_x - 20, 84, 40, 3), Color("202637"))
		draw_rect(Rect2(boss_x - 20, 84, 8 * boss_health, 3), Color("d46161"))
		draw_rect(Rect2(boss_x - 12, 90, 24, 3), Color("ebc96d") if (boss_phase >= 2.0 if mundo == 0 else focus_time > 0) else Color("7097b3"))
	else:
		draw_texture(TALOS if mundo == 0 else VESPERA, Vector2(boss_x - 24, 104))
	for p in projectiles: draw_rect(Rect2(p.position.x, p.position.y, 5, 5), Color("e792c0"))
	draw_rect(Rect2(1217, 138, 22, 22), dark)
	draw_rect(Rect2(1219, 140, 18, 12), Color("85cbb4") if not finished else Color("e9db89"))
	if is_instance_valid(player) and player.shot_flash > 0:
		var direction := -1 if player.sprite.flip_h else 1
		var start: Vector2 = player.position + Vector2(direction * 12, -25)
		draw_line(start, start + Vector2(direction * player.shot_length, 0), Color("f8e19a"), 1)
