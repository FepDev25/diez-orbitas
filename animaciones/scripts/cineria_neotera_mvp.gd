extends Node2D

signal completed(result: Dictionary)

@export_enum("cineria", "neotera") var world := "cineria"
const NICO = preload("res://scenes/nico_sala.tscn")
const LENGTH := 960.0
const CINERIA_BG = preload("res://assets/cineria_neotera/cineria_fondo.png")
const NEOTERA_BG = preload("res://assets/cineria_neotera/neotera_fondo.png")
var player: CharacterBody2D
var camera: Camera2D
var hud: Label
var dialog: Label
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
var shots: Array[Vector2] = []
var burst_tick := -1
var platforms: Array[Rect2] = []

func _ready() -> void:
	var ground := StaticBody2D.new()
	ground.collision_layer = 1
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(LENGTH, 32)
	collider.shape = shape
	collider.position = Vector2(LENGTH / 2, 176)
	ground.add_child(collider)
	add_child(ground)
	if world == "cineria":
		for rectangle in [Rect2(175, 126, 72, 5), Rect2(275, 110, 60, 5), Rect2(365, 126, 70, 5)]:
			add_platform(rectangle)
	player = NICO.instantiate()
	player.position = Vector2(35, 160)
	add_child(player)
	camera = Camera2D.new()
	camera.position = Vector2(0, -70)
	camera.limit_left = 0
	camera.limit_right = int(LENGTH)
	camera.limit_top = 0
	camera.limit_bottom = 180
	player.add_child(camera)
	var ui := CanvasLayer.new()
	add_child(ui)
	hud = Label.new()
	hud.position = Vector2(5, 3)
	hud.add_theme_font_size_override("font_size", 9)
	ui.add_child(hud)
	dialog = Label.new()
	dialog.position = Vector2(6, 119)
	dialog.size = Vector2(308, 58)
	dialog.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog.add_theme_font_size_override("font_size", 10)
	ui.add_child(dialog)
	if world == "cineria":
		show_lines(["CINERIA — Orden excepcional: localizar a Ser Caldor.", "Una mensajera aguarda junto al camino. Acércate y pulsa D."])
	else:
		show_lines(["NEOTERA — Detén los sabotajes de Keira Vox.", "OMI-4: Necesito acceso al panel para abrir la compuerta."])

func add_platform(rectangle: Rect2) -> void:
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

func show_lines(text: Array[String]) -> void:
	lines = text.duplicate()
	player.active = false
	player.clear_input()
	_update_dialog()

func _update_dialog() -> void:
	dialog.text = ("[D] " + lines[0]) if not lines.is_empty() else ""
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
	elif world == "neotera" and absf(player.position.x - 340) < 32 and not gate_open:
		gate_open = true
		show_lines(["OMI-4: Compuerta abierta. La fábrica funciona sola.", "NICO: Entonces, ¿quién cobra las horas extra?"])
	elif phase == 2 and absf(player.position.x - 850) < 65:
		finish_contract()

func fire_shot(direction: int) -> void:
	if finished or not lines.is_empty(): return
	if world == "cineria" and mercenary_hp > 0:
		var d := (245.0 - player.position.x) * direction
		if d >= 0 and d <= player.shot_length and absf(player.position.y - 160) < 30:
			if fmod(clock, 3.0) > 1.5: mercenary_hp -= 1
			return
	if world == "neotera" and drone_hp > 0:
		var d := (665.0 - player.position.x) * direction
		if d >= 0 and d <= player.shot_length and absf(player.position.y - 140) < 25:
			drone_hp -= 1
			return
	var target := 590.0 if enemy_hp > 0 else 850.0
	var distance := (target - player.position.x) * direction
	if distance < 0 or distance > player.shot_length: return
	if enemy_hp > 0:
		if fmod(clock, 3.0) > 1.5: enemy_hp -= 1
	elif phase == 1 and fmod(clock, 4.0) > 2.0:
		boss_hp -= 1
		if boss_hp <= 0:
			phase = 2
			if world == "cineria":
				show_lines(["NICO: Me ofrecen dinero por tu cabeza.", "CALDOR: Entonces pregunta quién necesita que no hable.", "CALDOR: El director llevaba otro rostro. Mira esta insignia: tres cortes paralelos.", "NICO: Datos contradictorios. No voy a entregarte. [D cerca de Caldor]"])
			else:
				show_lines(["VOX: ¡El control central queda expuesto!", "NICO: Se acabó el rescate. [D junto al control]"])

func finish_contract() -> void:
	finished = true
	if world == "cineria":
		result = {"world": world, "caldor_escaped": true, "payment_withheld": true, "three_cuts_clue": true}
		show_lines(["Caldor escapa. Informe: objetivo no apto para entrega; datos contradictorios.", "RUSK: ¿Dijo algún nombre? — El pago queda retenido."])
	else:
		result = {"world": world, "vox_captured": true, "service_restored": true, "biometric_reader": true}
		show_lines(["Keira Vox detenida. Omi-4 restaura el servicio.", "Nico recupera un lector biométrico de identidades."])
	completed.emit(result.duplicate(true))

func _physics_process(delta: float) -> void:
	clock += delta
	player.position.x = clampf(player.position.x, 8.0, LENGTH - 8.0)
	hit_cooldown = maxf(0.0, hit_cooldown - delta)
	if not gate_open and world == "neotera" and player.position.x > 410:
		player.position.x = 410
	# Después de la ayuda de Omi, la segunda puerta alterna 2 s abierta / 2 s cerrada.
	if world == "neotera" and gate_open and fmod(clock, 4.0) < 2.0 and player.position.x > 544 and player.position.x < 555:
		player.position.x = 544
	if player.position.x > 730 and enemy_hp <= 0 and (world != "cineria" or mercenary_hp <= 0) and phase == 0:
		phase = 1
		show_lines(["CALDOR: No pienso volver a esa guarnición." if world == "cineria" else "VOX: Prueba mi exoesqueleto."])
	if lines.is_empty() and not finished and hit_cooldown <= 0:
		var enemy_active := enemy_hp > 0 and absf(player.position.x - 590) < 40 and fmod(clock, 3.0) < 1.0
		var boss_active := phase == 1 and absf(player.position.x - 850) < (75 if world == "cineria" else 100) and fmod(clock, 4.0) < 1.0
		var merc_active := world == "cineria" and mercenary_hp > 0 and absf(player.position.x - 245) < 45 and absf(player.position.y - 160) < 25 and fmod(clock, 3.0) < 1.0
		var drone_active := world == "neotera" and drone_hp > 0 and absf(player.position.x - 665) < 25 and absf(player.position.y - 140) < 30
		if enemy_active or merc_active or drone_active or (boss_active and world == "cineria" and player.position.y > 140):
			player.receive_hit()
			hit_cooldown = 1.1
	# Vox salta en cada ciclo y dispara tres proyectiles durante la fase anunciada.
	if world == "neotera" and phase == 1 and lines.is_empty():
		var tick := int(clock * 4.0)
		if fmod(clock, 4.0) < 0.75 and tick != burst_tick:
			burst_tick = tick
			shots.append(Vector2(825, 125 - 18 * sin(fmod(clock, 4.0) * PI / 2)))
	for i in range(shots.size() - 1, -1, -1):
		shots[i].x -= 105.0 * delta
		if shots[i].x < 0:
			shots.remove_at(i)
		elif absf(shots[i].x - player.position.x) < 9 and absf(shots[i].y - (player.position.y - 25)) < 15:
			player.receive_hit()
			shots.remove_at(i)
	if world == "neotera" and player.is_on_floor() and player.position.x > 440 and player.position.x < 530:
		player.position.x += 20 * delta
	hud.text = "%s  VIDA %d  %s\n←→ mover  ↑ saltar  A disparar  S correr  D hablar  R reiniciar" % [world.to_upper(), player.health, "DORADO: VULNERABLE" if (fmod(clock, 3.0) > 1.5 if enemy_hp > 0 else fmod(clock, 4.0) > 2.0) else "AZUL: ATAQUE"]
	if player.health <= 0: hud.text += "\nDERROTA: pulsa R"
	queue_redraw()

func _draw() -> void:
	var ash := world == "cineria"
	for i in range(3):
		draw_texture(CINERIA_BG if ash else NEOTERA_BG, Vector2(i * 320, 0))
	draw_rect(Rect2(0, 160, LENGTH, 20), Color("635055") if ash else Color("355b68"))
	for platform in platforms:
		draw_rect(platform, Color("a98772"))
		draw_line(platform.position + Vector2(0, 2), platform.end - Vector2(0, 3), Color("4b3639"))
	if ash:
		# Mensajera y mercenario son aún arte provisional, no sprites aprobados.
		draw_rect(Rect2(122, 131, 16, 29), Color("baa99a"))
		if mercenary_hp > 0:
			draw_rect(Rect2(233, 129, 24, 31), Color("9a827c"))
			draw_rect(Rect2(233, 124, 24, 3), Color("e8bf60") if fmod(clock, 3.0) > 1.5 else Color("478bda"))
			if fmod(clock, 3.0) < 1.0: draw_rect(Rect2(211, 139, 25, 3), Color("ddd0b8"))
	if not ash:
		draw_rect(Rect2(320, 132, 12, 28), Color("76d5ce"))
		if not gate_open: draw_rect(Rect2(417, 90, 10, 70), Color("cf7259"))
		draw_rect(Rect2(440, 155, 90, 5), Color("f4bb51"))
		if gate_open and fmod(clock, 4.0) < 2.0: draw_rect(Rect2(550, 90, 6, 70), Color("cf7259"))
		if drone_hp > 0:
			draw_rect(Rect2(654, 108, 22, 10), Color("70b8c8"))
			draw_rect(Rect2(662, 111, 5, 3), Color("f4bb51"))
		for shot in shots: draw_rect(Rect2(shot - Vector2(3, 2), Vector2(6, 4)), Color("ffd16a"))
	if enemy_hp > 0:
		draw_rect(Rect2(578, 129, 24, 31), Color("9a827c") if ash else Color("70b8c8"))
		draw_rect(Rect2(578, 124, 24, 3), Color("e8bf60") if fmod(clock, 3.0) > 1.5 else Color("478bda"))
	if phase > 0:
		var jump := 18.0 * sin(fmod(clock, 4.0) * PI / 2) if not ash and phase == 1 and fmod(clock, 4.0) < 2.0 else 0.0
		draw_rect(Rect2(830, 112 - jump, 40, 48), Color("a2887a") if ash else Color("bd6d91"))
		if ash and phase == 1 and fmod(clock, 4.0) < 1.0: draw_rect(Rect2(775, 138, 56, 5), Color("e2d4bb"))
		draw_rect(Rect2(825, 106, 50, 4), Color("e8bf60") if phase == 1 and fmod(clock, 4.0) > 2.0 else Color("478bda"))
