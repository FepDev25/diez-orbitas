extends Node2D

signal contract_resolved(world: String, result: Dictionary)

@export_enum("Helíade", "Nocturna") var mundo := 0
const NICO = preload("res://scenes/nico_sala.tscn")
var player: CharacterBody2D
var hud: Label
var dialog: Label
var camera: Camera2D
var switches := [false, false]
var guards := []
var boss_health := 5
var boss_phase := 0.0
var boss_x := 1110.0
var focus_time := 0.0
var elapsed := 0.0
var finished := false
var captured := false
var lines: Array[String] = []
var message := ""
var message_time := 0.0
var projectiles: Array[Vector2] = []
var projectile_clock := 0.0
var hazard_cooldown := 0.0

func _ready() -> void:
	var ground := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(1280, 32)
	shape.shape = box
	shape.position = Vector2(640, 176)
	ground.add_child(shape)
	add_child(ground)
	player = NICO.instantiate()
	player.position = Vector2(45, 160)
	add_child(player)
	camera = Camera2D.new()
	camera.position = Vector2(0, -70)
	camera.limit_left = 0
	camera.limit_right = 1280
	camera.limit_top = 0
	camera.limit_bottom = 180
	player.add_child(camera)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(5, 3)
	hud.add_theme_font_size_override("font_size", 8)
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
	guards = [{"x": 420.0, "hp": 2, "phase": 0.0}, {"x": 670.0, "hp": 2, "phase": 1.0}]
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
	guards = [{"x": 420.0, "hp": 2, "phase": 0.0}, {"x": 670.0, "hp": 2, "phase": 1.0}]
	boss_health = 5
	boss_phase = 0.0
	boss_x = 1110.0
	focus_time = 0.0
	elapsed = 0.0
	projectile_clock = 0.0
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
			lines.assign(["Nico: Que el destino me haga factura.", "Nerea: Dos interruptores abren el templo. Las lanzas siguen un ritmo."])
			show_message("Nerea: Talos roba tributos y encierra comerciantes.", 8)
		else:
			lines.assign(["Nico: Yo juzgo por el expediente fiscal.", "Rhel: Un traficante tenía una cara distinta cada vez. Es solo un rumor."])
			show_message("Dr. Rhel: No juzgues a un planeta por sus colmillos.", 8)
	elif mundo == 0 and absf(x - 280) < 35:
		switches[0] = true
		show_message("Primer mecanismo activado.")
	elif mundo == 0 and absf(x - 570) < 35:
		switches[1] = true
		show_message("Segundo mecanismo activado. Puerta abierta.")
	elif mundo == 1 and absf(x - 950) < 40 and boss_health > 0:
		focus_time = 5.0
		show_message("Foco activo: Véspera vulnerable durante cinco segundos.")
	elif boss_health <= 0 and absf(x - boss_x) < 55 and not captured:
		captured = true
		show_message("Talos detenido. Recupera las pruebas en el terminal." if mundo == 0 else "Véspera detenida. Libera los suministros médicos.", 7)
	elif captured and x > 1190 and not finished:
		finished = true
		show_message("Fraude expuesto. Contrato resuelto." if mundo == 0 else "Suministros liberados. Contrato resuelto.", 10)
		contract_resolved.emit("heliade" if mundo == 0 else "nocturna", {"captured": true, "evidence_recovered": true})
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
			show_message("Articulación dañada." if mundo == 0 else "Véspera alcanzada.", 1)
		else:
			show_message("Espera a la apertura." if mundo == 0 else "Activa el foco con D.", 2)
	elif selected >= 0:
		var g: Dictionary = guards[selected]
		if g.phase > 1.4:
			g.hp -= 1
			g.phase = 0.0
		else:
			show_message("Guardia protegido: espera el destello dorado.", 2)

func lit_zone(x: float) -> bool:
	for lamp in range(200, 900, 200):
		if x >= lamp and x <= lamp + 30 and fmod(elapsed + lamp / 200.0, 4.0) < 2.0:
			return true
	return false

func _physics_process(delta: float) -> void:
	elapsed += delta
	message_time = maxf(0, message_time - delta)
	focus_time = maxf(0, focus_time - delta)
	hazard_cooldown = maxf(0, hazard_cooldown - delta)
	if mundo == 0 and not (switches[0] and switches[1]):
		player.position.x = minf(player.position.x, 780.0)
	player.position.x = clampf(player.position.x, 8, 1265)
	for g in guards:
		g.phase = fmod(g.phase + delta, 2.5)
		if g.hp > 0 and absf(player.position.x - g.x) < 24 and g.phase > 0.8 and g.phase < 1.4:
			player.receive_hit()
	if mundo == 0 and player.position.x > 315 and player.position.x < 345 and fmod(elapsed, 3.0) > 2.0 and player.position.y > 136 and hazard_cooldown <= 0:
		if player.receive_hit(): hazard_cooldown = 1.0
	if player.position.x > 850 and boss_health > 0:
		boss_phase = fmod(boss_phase + delta, 3.5)
		if mundo == 0:
			if boss_phase > 1.2 and boss_phase < 1.7 and absf(player.position.x - boss_x) < 70:
				player.receive_hit()
		else:
			boss_x = 1100 + 35 * sin(elapsed * 1.8)
			projectile_clock -= delta
			if projectile_clock <= 0:
				projectiles.append(Vector2(boss_x - 15, 135))
				projectile_clock = 1.5
	for i in range(projectiles.size() - 1, -1, -1):
		projectiles[i].x -= 80 * delta
		if lit_zone(projectiles[i].x):
			projectiles.remove_at(i)
		elif absf(projectiles[i].x - player.position.x) < 10 and player.position.y > 135:
			player.receive_hit()
			projectiles.remove_at(i)
		elif projectiles[i].x < 800:
			projectiles.remove_at(i)
	var objective := "Interruptores %d/2" % (int(switches[0]) + int(switches[1])) if mundo == 0 else "Foco: D junto a la consola"
	if boss_health <= 0: objective = "D: detener objetivo" if not captured else "D: recuperar pruebas" if mundo == 0 else "D: liberar suministros"
	if finished: objective = "CONTRATO RESUELTO"
	hud.text = "%s  VIDA %d   %s\nA disparar  D interactuar  R reiniciar" % ["HELIADE" if mundo == 0 else "NOCTURNA", player.health, objective]
	if player.health <= 0: message = "Nico incapacitado. R para reiniciar."; message_time = 1
	dialog.text = message if message_time > 0 else ""
	queue_redraw()

func _draw() -> void:
	var sky := Color("d2a77d") if mundo == 0 else Color("17172c")
	var far := Color("ae795f") if mundo == 0 else Color("34304b")
	var stone := Color("d9cfb3") if mundo == 0 else Color("575469")
	var dark := Color("865c50") if mundo == 0 else Color("27283d")
	draw_rect(Rect2(0, 0, 1280, 180), sky)
	for x in range(0, 1280, 100):
		draw_rect(Rect2(x + 10, 65 - (x % 3) * 8, 65, 95), far)
		if mundo == 0:
			draw_rect(Rect2(x + 30, 30, 12, 130), stone)
			draw_rect(Rect2(x + 24, 25, 24, 7), stone)
		else:
			draw_rect(Rect2(x + 25, 85, 10, 30), Color("c9a169"))
			draw_rect(Rect2(x + 20, 68, 20, 10), dark)
	draw_rect(Rect2(0, 160, 1280, 20), stone)
	for x in range(0, 1280, 32): draw_rect(Rect2(x, 164, 30, 2), dark)
	# Civil de referencia, mecanismos, guardianes y adversarios son figuras provisionales.
	draw_rect(Rect2(93, 121, 14, 39), Color("57a9a2"))
	if mundo == 0:
		for i in range(2):
			draw_rect(Rect2([280, 570][i] - 6, 142, 12, 18), Color("e1c66f") if switches[i] else dark)
		if not (switches[0] and switches[1]): draw_rect(Rect2(782, 75, 10, 85), dark)
		if fmod(elapsed, 3.0) > 2.0: draw_rect(Rect2(315, 152, 30, 8), Color("c25e49"))
	else:
		for x in range(200, 900, 200):
			if fmod(elapsed + x / 200.0, 4.0) < 2.0: draw_rect(Rect2(x, 90, 30, 70), Color(0.85, 0.78, 0.48, 0.22))
		draw_rect(Rect2(943, 137, 14, 23), Color("e8d580") if focus_time > 0 else dark)
	for g in guards:
		if g.hp > 0:
			draw_rect(Rect2(g.x - 9, 127, 18, 33), dark)
			draw_rect(Rect2(g.x - 9, 122, 18, 4), Color("e6c56d") if g.phase > 1.4 else Color("6f9fc1"))
	if boss_health > 0:
		draw_rect(Rect2(boss_x - 20, 105, 40, 55), dark)
		draw_rect(Rect2(boss_x - 15, 112, 30, 10), Color("ebc96d") if (boss_phase >= 2.0 if mundo == 0 else focus_time > 0) else Color("7097b3"))
		draw_rect(Rect2(boss_x - 20, 99, 8 * boss_health, 3), Color("d46161"))
	else:
		draw_rect(Rect2(boss_x - 8, 135, 16, 25), Color("b68883"))
	for p in projectiles: draw_rect(Rect2(p.x, p.y, 5, 5), Color("e792c0"))
	draw_rect(Rect2(1220, 140, 18, 20), Color("85cbb4") if not finished else Color("e9db89"))
