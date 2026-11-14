extends Node2D

signal completed(result: Dictionary)

@export_enum("cineria", "neotera") var world := "cineria"
const NICO = preload("res://scenes/nico_sala.tscn")
const LENGTH := 960.0
const NEOTERA_LENGTH := 1280.0
const CINERIA_SKY = preload("res://assets/cineria_neotera/fondos_v2/cineria_cielo_v2.png")
const CINERIA_RUINS = preload("res://assets/cineria_neotera/fondos_v2/cineria_ruinas_v2.png")
const CINERIA_DETAIL = preload("res://assets/cineria_neotera/fondos_v2/cineria_detalle_v2.png")
const NEOTERA_SKY = preload("res://assets/cineria_neotera/fondos_neotera_v2/neotera_cielo_v2.png")
const NEOTERA_INDUSTRY = preload("res://assets/cineria_neotera/fondos_neotera_v2/neotera_industria_v2.png")
const NEOTERA_DETAIL = preload("res://assets/cineria_neotera/fondos_neotera_v2/neotera_detalle_v2.png")
const PEOPLE = preload("res://assets/cineria_neotera/personajes_v0.png")
const OMI_IDLE = preload("res://assets/cineria_neotera/omi_4_idle_v1.png")
const DRONE_IDLE = preload("res://assets/cineria_neotera/dron_neotera_idle_v1.png")
const CINERIA_CAST = preload("res://assets/cineria_neotera/elenco_cineria_v1.png")
const CINERIA_BRAZIER = preload("res://assets/cineria_neotera/brasero_v1.png")
const NEOTERA_COOLER = preload("res://assets/cineria_neotera/refrigerador_v1.png")
const VOX_EXOSKELETON = preload("res://assets/cineria_neotera/vox_exoesqueleto.png")
var player: CharacterBody2D
var camera: Camera2D
var hud: Label
var dialog: Label
var dialog_panel: ColorRect
var lines: Array[String] = []
var phase := 0
var boss_hp := 3
var enemy_hp := 2
var clock := 0.0
var hit_cooldown := 0.0
var gate_open := false
var finished := false
var result: Dictionary = {}
var messenger_spoken := false
var mercenary_hp := 2
var drone_hp := 2
var shots: Array[Dictionary] = []
var boss_clock := 0.0
var boss_cycle := -1
var boss_direction := -1
var boss_shots_fired := 0
var boss_hit_this_cycle := false
var platforms: Array[Rect2] = []
var beam_body: StaticBody2D
var beam_stress := 0.0
var beam_repair := 0.0
var beam_fallen := false
var access_gate: StaticBody2D
var timed_gate: StaticBody2D
var security_gate: StaticBody2D
var security_released := false
var muralla_gate: StaticBody2D
var muralla_open := false
var exit_gate: StaticBody2D
var vox_captured := false

func _ready() -> void:
	if world == "cineria":
		add_ground(0, 300)
		add_ground(420, LENGTH - 420)
		muralla_gate = add_gate(Rect2(705, 0, 8, 160))
	else:
		add_ground(0, NEOTERA_LENGTH)
		exit_gate = add_gate(Rect2(940, 0, 8, 160))
		access_gate = add_gate(Rect2(417, 90, 10, 70))
		timed_gate = add_gate(Rect2(550, 90, 6, 70))
		security_gate = add_gate(Rect2(735, 90, 8, 70))
	if world == "cineria":
		for rectangle in [Rect2(175, 126, 72, 5), Rect2(275, 110, 60, 5), Rect2(365, 126, 70, 5), Rect2(480, 126, 55, 5), Rect2(555, 104, 60, 5)]:
			var body := add_platform(rectangle)
			if rectangle.position.x == 275: beam_body = body
	player = NICO.instantiate()
	player.position = Vector2(35, 160)
	add_child(player)
	camera = Camera2D.new()
	camera.position = Vector2(0, -70)
	camera.limit_left = 0
	camera.limit_right = int(LENGTH if world == "cineria" else NEOTERA_LENGTH)
	camera.limit_top = 0
	camera.limit_bottom = 180
	player.add_child(camera)
	var ui := CanvasLayer.new()
	add_child(ui)
	hud = Label.new()
	hud.position = Vector2(5, 3)
	hud.add_theme_font_size_override("font_size", 9)
	ui.add_child(hud)
	dialog_panel = ColorRect.new()
	dialog_panel.position = Vector2(2, 116)
	dialog_panel.size = Vector2(316, 62)
	dialog_panel.color = Color(0.035, 0.05, 0.075, 0.91)
	ui.add_child(dialog_panel)
	dialog = Label.new()
	dialog.position = Vector2(6, 119)
	dialog.size = Vector2(308, 58)
	dialog.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog.add_theme_font_size_override("font_size", 10)
	ui.add_child(dialog)
	if world == "cineria":
		show_lines(["CINERIA — Orden excepcional: localizar y ejecutar a Ser Caldor.", "Mensajera: D para hablar. La viga agrietada cede si te detienes; salta al ver el aviso."])
	else:
		show_lines(["NEOTERA — Detén los sabotajes de Keira Vox.", "OMI-4: Necesito acceso al panel para abrir la compuerta."])

func add_ground(x: float, width: float) -> void:
	var ground := StaticBody2D.new()
	ground.collision_layer = 1
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, 32)
	collider.shape = shape
	collider.position = Vector2(x + width / 2, 176)
	ground.add_child(collider)
	add_child(ground)

func add_gate(rectangle: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rectangle.size
	collider.shape = shape
	collider.position = rectangle.get_center()
	body.add_child(collider)
	add_child(body)
	return body

func merc_x() -> float: return 245.0 + 14.0 * sin(clock * 0.8)
func enemy_x() -> float: return 590.0 + 18.0 * sin(clock)
func drone_x() -> float: return 665.0 + 22.0 * sin(clock * 1.2)
func vox_y() -> float:
	var t := fmod(boss_clock, 4.0)
	return 160.0 - (40.0 * sin(t * PI / 2.0) if phase == 1 and t < 2.0 else 0.0)

func add_platform(rectangle: Rect2) -> StaticBody2D:
	platforms.append(rectangle)
	var body := StaticBody2D.new()
	body.collision_layer = 1
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rectangle.size
	collision.shape = shape
	collision.position = rectangle.get_center()
	collision.one_way_collision = true
	body.add_child(collision)
	add_child(body)
	return body

func show_lines(text: Array[String]) -> void:
	lines = text.duplicate()
	player.active = false
	player.clear_input()
	_update_dialog()

func _update_dialog() -> void:
	dialog.text = ("[D] " + lines[0]) if not lines.is_empty() else ""
	dialog_panel.visible = not lines.is_empty()
	player.active = lines.is_empty() and player.health > 0 and not finished

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_R:
		get_tree().reload_current_scene()
	elif event.keycode == KEY_D:
		if not lines.is_empty():
			lines.pop_front()
			_update_dialog()
		elif not finished:
			interact()

func interact() -> void:
	if world == "cineria" and absf(player.position.x - 130) < 32:
		messenger_spoken = true
		show_lines(["MENSAJERA: Lo escondí de los contratistas. No asesinó a la guarnición.", "NICO: Hablaré con Caldor antes de cerrar el expediente."])
	elif world == "cineria" and absf(player.position.x - 585) < 30 and absf(player.position.y - 104) < 12 and not muralla_open:
		muralla_open = true
		muralla_gate.collision_layer = 0
		show_lines(["NICO: El mecanismo libera el paso al patio."])
	elif world == "neotera" and absf(player.position.x - 340) < 32 and not gate_open:
		gate_open = true
		access_gate.collision_layer = 0
		show_lines(["OMI-4: Compuerta abierta. Tras el dron, usa D en la consola de seguridad.", "NICO: Entonces, ¿quién cobra las horas extra?"])
	elif world == "neotera" and absf(player.position.x - 700) < 28 and absf(player.position.y - 160) < 24 and not security_released:
		if drone_hp > 0:
			show_lines(["OMI-4: El dron bloquea la consola. Desactívalo primero."])
		else:
			security_released = true
			security_gate.collision_layer = 0
			show_lines(["OMI-4: Seguridad liberada. El acceso al control central está abierto."])
	elif world == "neotera" and phase == 2 and not vox_captured and absf(player.position.x - 850) < 45 and absf(player.position.y - 160) < 24:
		vox_captured = true
		exit_gate.collision_layer = 0
		show_lines(["NICO: Keira Vox, quedas detenida. Omi, abre el control.", "OMI-4: Sigue la cinta hasta el control central; salta el pulso rojo."])
	elif world == "neotera" and phase == 2 and vox_captured and absf(player.position.x - 1170) < 28 and absf(player.position.y - 160) < 24:
		finish_contract()
	elif world == "cineria" and phase == 2 and absf(player.position.x - 850) < 65 and absf(player.position.y - 160) < 24:
		finish_contract()

func fire_shot(direction: int) -> void:
	if finished or not lines.is_empty(): return
	if world == "cineria" and mercenary_hp > 0:
		var d := (merc_x() - player.position.x) * direction
		if d >= 0 and d <= player.shot_length and absf(player.position.y - 160) < 30:
			if fmod(clock, 3.0) > 1.5: mercenary_hp -= 1
			return
	if world == "neotera" and drone_hp > 0:
		var d := (drone_x() - player.position.x) * direction
		if d >= 0 and d <= player.shot_length and absf(player.position.y - 140) < 25:
			drone_hp -= 1
			return
	var target := enemy_x() if enemy_hp > 0 else 850.0
	var distance := (target - player.position.x) * direction
	if distance < 0 or distance > player.shot_length: return
	if enemy_hp > 0:
		if fmod(clock, 3.0) > 1.5: enemy_hp -= 1
	elif phase == 1 and boss_vulnerable() and not boss_hit_this_cycle:
		boss_hit_this_cycle = true
		boss_hp -= 1
		if boss_hp <= 0:
			phase = 2
			if world == "cineria":
				show_lines(["NICO: Me ofrecen dinero por tu cabeza.", "CALDOR: Entonces pregunta quién necesita que no hable.", "CALDOR: El director llevaba otro rostro. Mira esta insignia: tres cortes paralelos.", "NICO: Datos contradictorios. No voy a entregarte. [D cerca de Caldor]"])
			else:
				show_lines(["VOX: ¡El control central queda expuesto!", "NICO: Se acabó el rescate. [D cerca de Vox para detenerla]"])

func finish_contract() -> void:
	finished = true
	if world == "cineria":
		result = {"world": world, "caldor_escaped": true, "payment_withheld": true, "three_cuts_clue": true}
		show_lines(["Caldor escapa. Informe: objetivo no apto para entrega; datos contradictorios.", "RUSK: ¿Dijo algún nombre? — El pago queda retenido."])
	else:
		result = {"world": world, "vox_captured": true, "service_restored": true, "biometric_reader": true}
		show_lines(["Keira Vox detenida. Omi-4 restaura el servicio.", "Nico recupera un lector biométrico de identidades."])
	completed.emit(result.duplicate(true))

func boss_vulnerable() -> bool:
	var t := fmod(boss_clock, 4.0)
	return phase == 1 and t >= 2.1 and t < 3.2 and not boss_hit_this_cycle

func _physics_process(delta: float) -> void:
	clock += delta
	if world == "cineria" and lines.is_empty() and not finished:
		if beam_fallen:
			beam_repair = maxf(0.0, beam_repair - delta)
			if beam_repair == 0.0:
				beam_fallen = false
				beam_body.collision_layer = 1
		elif player.is_on_floor() and player.position.x >= 275 and player.position.x <= 335 and absf(player.position.y - 110.0) < 3:
			beam_stress += delta
			if beam_stress >= 1.2:
				beam_fallen = true
				beam_body.collision_layer = 0
				beam_stress = 0.0
				beam_repair = 2.5
		else:
			beam_stress = 0.0
	if world == "cineria" and player.position.y > 205:
		player.position = Vector2(270, 155)
		player.velocity = Vector2.ZERO
		player.receive_hit()
	player.position.x = clampf(player.position.x, 8.0, (LENGTH if world == "cineria" else NEOTERA_LENGTH) - 8.0)
	hit_cooldown = maxf(0.0, hit_cooldown - delta)
	if world == "neotera":
		# Evita cerrar encima de Nico; la puerta se cierra cuando despeja el vano.
		var in_doorway := absf(player.position.x - 553.0) < 12.0 and player.position.y > 90
		var closed := gate_open and fmod(clock, 4.0) < 2.0 and not in_doorway
		timed_gate.collision_layer = 1 if closed else 0
	if player.position.x > 730 and enemy_hp <= 0 and (world != "cineria" or mercenary_hp <= 0) and (world != "neotera" or security_released) and phase == 0:
		phase = 1
		show_lines(["CALDOR: No pienso volver a esa guarnición." if world == "cineria" else "VOX: Prueba mi exoesqueleto."])
	if lines.is_empty() and not finished and hit_cooldown <= 0:
		var enemy_active := enemy_hp > 0 and absf(player.position.x - enemy_x()) < 40 and player.position.y > 140 and fmod(clock, 3.0) > 0.7 and fmod(clock, 3.0) < 1.2
		var boss_t := fmod(boss_clock, 4.0)
		var boss_distance := (player.position.x - 850) * boss_direction
		var boss_active := world == "cineria" and phase == 1 and boss_t >= 0.85 and boss_t < 1.2 and boss_distance >= 0 and boss_distance <= 150 and player.position.y > 140
		var merc_active := world == "cineria" and mercenary_hp > 0 and absf(player.position.x - merc_x()) < 45 and absf(player.position.y - 160) < 25 and fmod(clock, 3.0) > 0.7 and fmod(clock, 3.0) < 1.2
		var drone_active := world == "neotera" and drone_hp > 0 and absf(player.position.x - drone_x()) < 25 and absf(player.position.y - 140) < 30 and fmod(clock, 3.0) > 0.7 and fmod(clock, 3.0) < 1.2
		var vox_contact := world == "neotera" and phase == 1 and boss_t >= 0.8 and boss_t < 2.0 and absf(player.position.x - 850) < 28 and absf(player.position.y - vox_y()) < 38
		if enemy_active or merc_active or drone_active or vox_contact or boss_active:
			player.receive_hit()
			hit_cooldown = 1.1
	# El aviso fija el lado del ataque durante todo el ciclo; no sigue a Nico.
	if phase == 1 and lines.is_empty() and not finished:
		boss_clock += delta
		var cycle := int(boss_clock / 4.0)
		if cycle != boss_cycle:
			boss_cycle = cycle
			boss_direction = -1 if player.position.x < 850 else 1
			boss_shots_fired = 0
			boss_hit_this_cycle = false
		var t := fmod(boss_clock, 4.0)
		if world == "neotera" and boss_shots_fired < 3 and t >= 0.8 + boss_shots_fired * 0.25:
			shots.append({"position": Vector2(850 + boss_direction * 15, 135), "direction": boss_direction})
			boss_shots_fired += 1
	for i in range(shots.size() - 1, -1, -1):
		var shot_pos: Vector2 = shots[i].position
		shot_pos.x += shots[i].direction * 180.0 * delta
		shots[i].position = shot_pos
		if absf(shot_pos.x - 850) > 185 or phase != 1:
			shots.remove_at(i)
		elif absf(shot_pos.x - player.position.x) < 9 and absf(shot_pos.y - (player.position.y - 25)) < 15:
			player.receive_hit()
			shots.remove_at(i)
	if world == "neotera" and player.is_on_floor() and player.position.x > 440 and player.position.x < 530:
		player.position.x += 20 * delta
	if world == "neotera" and phase == 2 and vox_captured:
		if player.is_on_floor() and player.position.x > 980 and player.position.x < 1120:
			player.position.x -= 22 * delta
		if fmod(clock, 4.0) >= 1.2 and fmod(clock, 4.0) < 1.8 and player.position.x > 1010 and player.position.x < 1070 and player.position.y > 140 and hit_cooldown <= 0:
			player.receive_hit()
			hit_cooldown = 1.1
	var combat_hint := "RESOLUCIÓN" if phase == 2 else ("DORADO: VULNERABLE" if (fmod(clock, 3.0) > 1.5 if enemy_hp > 0 else boss_vulnerable()) else "AVISO / ATAQUE")
	hud.text = "%s  VIDA %d  %s\n←→ mover  ↑ saltar  A disparar  S correr  D hablar  R reiniciar" % [world.to_upper(), player.health, combat_hint]
	if world == "cineria" and player.position.x > 230 and player.position.x < 370:
		hud.text += "\n" + ("VIGA ROTA: ESPERA" if beam_fallen else "VIGA CEDE: SALTA" if beam_stress >= 0.6 else "VIGA AGRIETADA: NO TE DETENGAS")
	if world == "cineria" and player.position.x > 430 and not muralla_open:
		hud.text += "\nMURALLA: SUBE A LA PALANCA Y PULSA D"
	if world == "neotera" and phase == 0 and player.position.x > 600 and not security_released:
		hud.text += "\nCONSOLA: %s" % ("DESACTIVA EL DRON" if drone_hp > 0 else "D PARA ABRIR ACCESO")
	if world == "neotera" and phase == 2:
		hud.text += "\n" + ("D JUNTO A VOX: DETENER" if not vox_captured else "CONTROL AL FINAL | PULSO: SALTA" if player.position.x < 1140 else "D: RESTAURAR CONTROL")
	if player.health <= 0: hud.text += "\nDERROTA: pulsa R"
	queue_redraw()

func _draw() -> void:
	var ash := world == "cineria"
	var cast_frame := int(clock * 6.0) % 4
	if ash:
		var scroll := clampf(player.global_position.x - 160.0, 0.0, LENGTH - 320.0)
		# Desplazamiento entero para conservar píxeles nítidos.
		draw_texture(CINERIA_SKY, Vector2(roundf(scroll * 0.30), 0))
		draw_texture(CINERIA_RUINS, Vector2(roundf(scroll * 0.15), 0))
		draw_texture(CINERIA_DETAIL, Vector2(roundf(scroll * 0.05), 0))
	else:
		var scroll := clampf(player.global_position.x - 160.0, 0.0, NEOTERA_LENGTH - 320.0)
		draw_texture(NEOTERA_SKY, Vector2(roundf(scroll * 0.30), 0))
		draw_texture(NEOTERA_INDUSTRY, Vector2(roundf(scroll * 0.15), 0))
		draw_texture(NEOTERA_DETAIL, Vector2(roundf(scroll * 0.05), 0))
	if ash:
		draw_rect(Rect2(0, 160, 300, 20), Color("635055"))
		draw_rect(Rect2(420, 160, LENGTH - 420, 20), Color("635055"))
		for x in [480, 780]:
			draw_texture(CINERIA_BRAZIER, Vector2(x, 120))
	else:
		draw_rect(Rect2(0, 160, NEOTERA_LENGTH, 20), Color("355b68"))
		for x in [170, 610]:
			draw_texture(NEOTERA_COOLER, Vector2(x, 120))
	for platform in platforms:
		if ash and platform.position.x == 275:
			if beam_fallen:
				draw_line(platform.position, platform.position + Vector2(8, 3), Color("725452"))
				draw_line(platform.end - Vector2(8, 2), platform.end, Color("725452"))
				continue
			draw_rect(platform, Color("e2aa6c") if beam_stress >= 0.6 else Color("a98772"))
			var middle := platform.get_center()
			draw_line(middle + Vector2(-3, -2), middle + Vector2(0, 0), Color("4b3639"))
			draw_line(middle + Vector2(0, 0), middle + Vector2(-1, 2), Color("4b3639"))
		else:
			draw_rect(platform, Color("a98772"))
		draw_line(platform.position + Vector2(0, 2), platform.end - Vector2(0, 3), Color("4b3639"))
	if ash:
		# El mecanismo elevado no amplía los recursos ni la geometría de Ferruna.
		draw_rect(Rect2(578, 81, 14, 23), Color("352e38"))
		draw_rect(Rect2(581, 84, 8, 12), Color("83b5a4") if muralla_open else Color("e2aa6c"))
		draw_string(ThemeDB.fallback_font, Vector2(582, 77), "D", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
		if not muralla_open: draw_rect(Rect2(705, 0, 8, 160), Color("725452"))
		draw_texture_rect_region(CINERIA_CAST, Rect2(114, 112, 32, 48), Rect2(cast_frame * 32, 0, 32, 48))
		if mercenary_hp > 0:
			draw_texture_rect_region(CINERIA_CAST, Rect2(merc_x() - 16, 112, 32, 48), Rect2(cast_frame * 32, 48, 32, 48))
			draw_rect(Rect2(merc_x() - 12, 108, 24, 3), Color("e8bf60") if fmod(clock, 3.0) > 1.5 else Color("ef8a5a") if fmod(clock, 3.0) < 0.7 else Color("478bda"))
			if fmod(clock, 3.0) > 0.7 and fmod(clock, 3.0) < 1.2: draw_rect(Rect2(merc_x() - 34, 139, 25, 3), Color("ddd0b8"))
	if not ash:
		draw_rect(Rect2(980, 155, 140, 5), Color("6a9b94"))
		for x in range(990, 1120, 20): draw_line(Vector2(x + 8, 157), Vector2(x, 157), Color("d9c591"), 1)
		var pulse_t := fmod(clock, 4.0)
		var pulse_color := Color("e46d59") if pulse_t >= 1.2 and pulse_t < 1.8 else Color("e8bf60") if pulse_t >= 0.6 and pulse_t < 1.2 else Color("547b7d")
		draw_rect(Rect2(1010, 151, 60, 4), pulse_color)
		draw_rect(Rect2(1158, 126, 24, 34), Color("284f5b"))
		draw_rect(Rect2(1162, 130, 16, 10), Color("83b5a4"))
		draw_string(ThemeDB.fallback_font, Vector2(1166, 121), "D", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
		if not vox_captured: draw_rect(Rect2(940, 0, 8, 160), Color("cf7259"))
		draw_texture_rect_region(OMI_IDLE, Rect2(310, 112, 32, 48), Rect2((int(clock * 4) % 4) * 32, 0, 32, 48))
		if not gate_open: draw_rect(Rect2(417, 90, 10, 70), Color("cf7259"))
		draw_rect(Rect2(440, 155, 90, 5), Color("f4bb51"))
		if gate_open and timed_gate.collision_layer != 0: draw_rect(Rect2(550, 90, 6, 70), Color("cf7259"))
		draw_rect(Rect2(691, 135, 18, 25), Color("284f5b"))
		draw_rect(Rect2(694, 138, 12, 8), Color("7bc6ad") if security_released else Color("e8bf60") if drone_hp <= 0 else Color("cf7259"))
		if not security_released:
			draw_rect(Rect2(735, 90, 8, 70), Color("cf7259"))
			draw_string(ThemeDB.fallback_font, Vector2(685, 131), "D", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
		if drone_hp > 0:
			draw_texture_rect_region(DRONE_IDLE, Rect2(drone_x() - 16, 93, 32, 48), Rect2((int(clock * 6) % 4) * 32, 0, 32, 48))
			draw_rect(Rect2(drone_x() - 10, 90, 20, 2), Color("ef8a5a") if fmod(clock, 3.0) < 0.7 else Color("478bda"))
		for shot in shots: draw_rect(Rect2(shot.position - Vector2(3, 2), Vector2(6, 4)), Color("ffd16a"))
	if enemy_hp > 0:
		if ash:
			draw_texture_rect_region(CINERIA_CAST, Rect2(enemy_x() - 16, 112, 32, 48), Rect2(cast_frame * 32, 48, 32, 48))
		else:
			draw_texture_rect_region(PEOPLE, Rect2(enemy_x() - 16, 112, 32, 48), Rect2(128, 0, 32, 48))
		draw_rect(Rect2(enemy_x() - 12, 108, 24, 3), Color("e8bf60") if fmod(clock, 3.0) > 1.5 else Color("ef8a5a") if fmod(clock, 3.0) < 0.7 else Color("478bda"))
		if fmod(clock, 3.0) > 0.7 and fmod(clock, 3.0) < 1.2: draw_rect(Rect2(enemy_x() - 32, 139, 24, 3), Color("ddd0b8") if ash else Color("f4bb51"))
	if phase > 0:
		if ash:
			draw_texture_rect_region(CINERIA_CAST, Rect2(834, 112, 32, 48), Rect2(cast_frame * 32, 96, 32, 48))
		else:
			var frame := int(clock * 6.0) % 4
			draw_texture_rect_region(VOX_EXOSKELETON, Rect2(834, vox_y() - 48, 32, 48), Rect2(frame * 32, 0, 32, 48))
		if not ash and phase == 2:
			draw_string(ThemeDB.fallback_font, Vector2(823, 100), "DETENIDA" if vox_captured else "D: DETENER", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
		if phase == 1:
			var t := fmod(boss_clock, 4.0)
			var start_x := 850.0 if boss_direction > 0 else 700.0
			if t < 0.8: draw_rect(Rect2(start_x, 153, 150, 3), Color("ef8a5a"))
			elif ash and t < 1.2: draw_rect(Rect2(start_x, 138, 150, 5), Color("e2d4bb"))
		draw_rect(Rect2(825, 106, 50, 4), Color("e8bf60") if boss_vulnerable() else Color("ef8a5a") if phase == 1 and fmod(boss_clock, 4.0) < 0.8 else Color("478bda"))
