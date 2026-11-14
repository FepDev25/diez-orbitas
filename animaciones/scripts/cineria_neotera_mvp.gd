extends Node2D

signal completed(result: Dictionary)

@export_enum("cineria", "neotera") var world := "cineria"
const NICO = preload("res://scenes/nico_sala.tscn")
const LENGTH := 960.0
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
		show_lines(["CINERIA — Orden excepcional: localizar a Ser Caldor.", "MENSAJERA: No es el asesino que dice tu expediente."])
	else:
		show_lines(["NEOTERA — Detén los sabotajes de Keira Vox.", "OMI-4: Necesito acceso al panel para abrir la compuerta."])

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
	if world == "neotera" and absf(player.position.x - 340) < 32 and not gate_open:
		gate_open = true
		show_lines(["OMI-4: Compuerta abierta. La fábrica funciona sola.", "NICO: Entonces, ¿quién cobra las horas extra?"])
	elif phase == 2 and absf(player.position.x - 850) < 65:
		finish_contract()

func fire_shot(direction: int) -> void:
	if finished or not lines.is_empty(): return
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
	if player.position.x > 730 and enemy_hp <= 0 and phase == 0:
		phase = 1
		show_lines(["CALDOR: No pienso volver a esa guarnición." if world == "cineria" else "VOX: Prueba mi exoesqueleto."])
	if lines.is_empty() and not finished and hit_cooldown <= 0:
		var enemy_active := enemy_hp > 0 and absf(player.position.x - 590) < 40 and fmod(clock, 3.0) < 1.0
		var boss_active := phase == 1 and absf(player.position.x - 850) < (75 if world == "cineria" else 100) and fmod(clock, 4.0) < 1.0
		if enemy_active or boss_active:
			player.receive_hit()
			hit_cooldown = 1.1
	if world == "neotera" and player.is_on_floor() and player.position.x > 440 and player.position.x < 530:
		player.position.x += 20 * delta
	hud.text = "%s  VIDA %d  %s\n←→ mover  ↑ saltar  A disparar  S correr  D hablar  R reiniciar" % [world.to_upper(), player.health, "DORADO: VULNERABLE" if (fmod(clock, 3.0) > 1.5 if enemy_hp > 0 else fmod(clock, 4.0) > 2.0) else "AZUL: ATAQUE"]
	if player.health <= 0: hud.text += "\nDERROTA: pulsa R"
	queue_redraw()

func _draw() -> void:
	var ash := world == "cineria"
	draw_rect(Rect2(0, 0, LENGTH, 180), Color("25212c") if ash else Color("0c2336"))
	for i in range(0, 20):
		var x := i * 50.0
		draw_rect(Rect2(x, 38 + (i % 3) * 12, 35, 110), Color("40343b") if ash else Color("164054"))
		draw_rect(Rect2(x + 5, 55, 3, 15), Color("a85e44") if ash else Color("38b4bb"))
	draw_rect(Rect2(0, 160, LENGTH, 20), Color("635055") if ash else Color("355b68"))
	if not ash:
		draw_rect(Rect2(320, 132, 12, 28), Color("76d5ce"))
		if not gate_open: draw_rect(Rect2(417, 90, 10, 70), Color("cf7259"))
		draw_rect(Rect2(440, 155, 90, 5), Color("f4bb51"))
	if enemy_hp > 0:
		draw_rect(Rect2(578, 129, 24, 31), Color("9a827c") if ash else Color("70b8c8"))
		draw_rect(Rect2(578, 124, 24, 3), Color("e8bf60") if fmod(clock, 3.0) > 1.5 else Color("478bda"))
	if phase > 0:
		draw_rect(Rect2(830, 112, 40, 48), Color("a2887a") if ash else Color("bd6d91"))
		draw_rect(Rect2(825, 106, 50, 4), Color("e8bf60") if phase == 1 and fmod(clock, 4.0) > 2.0 else Color("478bda"))
