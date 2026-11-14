# Ascensor y rellano conectados con el depósito S3.
extends Node2D

const NICO = preload("res://scenes/nico_sala.tscn")
const EXIT_NOTICE = preload("res://scripts/aviso_salida_campana.gd")
const BACKGROUND = preload("res://scripts/fondo_ferruna.gd")
const PANEL_ON = preload("res://assets/ferruna_objetos/ferruna_panel_activo.png")
const PANEL_OFF = preload("res://assets/ferruna_objetos/ferruna_panel_inactivo.png")
const LOWER = 320.0
const UPPER = 144.0
var player: CharacterBody2D
var camera: Camera2D
var background: Node2D
var hud: Node2D
var lift: AnimatableBody2D
var state_from_s1: Dictionary = {}
var completed := false
var transitioning := false
var notice := ""
var notice_time := 0.0
var falls := 0
var from_depot := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	process_physics_priority = 1
	if get_tree().has_meta("ferruna_s1_estado"):
		state_from_s1 = get_tree().get_meta("ferruna_s1_estado")
		get_tree().remove_meta("ferruna_s1_estado")
	if get_tree().has_meta("ferruna_retorno_s2"):
		state_from_s1 = get_tree().get_meta("ferruna_retorno_s2")
		get_tree().remove_meta("ferruna_retorno_s2")
		from_depot = true
	var back = CanvasLayer.new()
	back.layer = -1
	add_child(back)
	background = BACKGROUND.new()
	back.add_child(background)
	var front = CanvasLayer.new()
	front.layer = 1
	add_child(front)
	background.planes[4].reparent(front, false)
	player = NICO.instantiate()
	add_child(player)
	player.reset_at(Vector2(48, LOWER))
	player.health = state_from_s1.get("health", 3)
	lift = $Ascensor
	if from_depot:
		lift.position.y = UPPER
		lift.target_y = UPPER
		player.reset_at(Vector2(280, UPPER))
		player.health = state_from_s1.get("health", 3)
	player.sprite.flip_h = state_from_s1.get("player_facing_left", from_depot)
	camera = Camera2D.new()
	camera.name = "Camara"
	camera.position_smoothing_enabled = false
	camera.limit_left = 0
	camera.limit_right = 320
	camera.limit_top = 0
	camera.limit_bottom = 352
	add_child(camera)
	camera.make_current()
	var ui = CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	hud = Node2D.new()
	hud.draw.connect(draw_hud)
	ui.add_child(hud)
	update_camera()


func update_camera() -> void:
	camera.position = Vector2(160, roundf(clampf(player.position.y - 54, 90, 262)))


func _physics_process(delta: float) -> void:
	notice_time = maxf(0.0, notice_time - delta)
	if player.position.y > 348 and player.active:
		falls += 1
		var health = player.health
		player.reset_at(Vector2(64, LOWER))
		player.health = health
		notice = "Caida recuperada en el acceso inferior."
		notice_time = 2.5
	if player.position.x <= 16 and player.position.y > 290 and player.active and not transitioning:
		transitioning = true
		player.active = false
		player.clear_input()
		state_from_s1["health"] = player.health
		state_from_s1["player_facing_left"] = player.sprite.flip_h
		get_tree().set_meta("ferruna_retorno_s1", state_from_s1)
		get_tree().call_deferred("change_scene_to_file", "res://scenes/ferruna_sala_01.tscn")
	if player.position.x >= 300 and player.position.y <= UPPER + 4 and player.active and not transitioning:
		completed = true
		transitioning = true
		player.active = false
		player.clear_input()
		state_from_s1["health"] = player.health
		state_from_s1["player_facing_left"] = player.sprite.flip_h
		get_tree().set_meta("ferruna_entrada_s3", state_from_s1)
		get_tree().call_deferred("change_scene_to_file", "res://scenes/ferruna_sala_03.tscn")
	$PanelInferior.texture = PANEL_ON if not lift.is_moving() and is_equal_approx(lift.position.y, LOWER) else PANEL_OFF
	$PanelSuperior.texture = PANEL_ON if not lift.is_moving() and is_equal_approx(lift.position.y, UPPER) else PANEL_OFF
	update_camera()
	if hud: hud.queue_redraw()
	queue_redraw()


func interact() -> bool:
	if not player.active or lift.is_moving(): return false
	var on_lift = player.is_on_floor() and player.get_floor_normal().y < -0.9 and absf(player.position.y - lift.position.y) < 3 and player.position.x >= 135 and player.position.x <= 185
	var lower_panel = absf(player.position.x - 112) <= 26 and absf(player.position.y - LOWER) <= 8
	var upper_panel = absf(player.position.x - 208) <= 26 and absf(player.position.y - UPPER) <= 8
	if on_lift:
		lift.target_y = UPPER if lift.position.y > (UPPER + LOWER) / 2 else LOWER
	elif lower_panel and lift.position.y < LOWER - 1:
		lift.target_y = LOWER
	elif upper_panel and lift.position.y > UPPER + 1:
		lift.target_y = UPPER
	else:
		return false
	notice = "Ascensor en marcha."
	notice_time = 2.0
	return true


func fire_shot(_direction: int) -> void:
	# Aún no hay enemigos en esta sala.
	pass


func _draw() -> void:
	if is_instance_valid(player) and player.shot_flash > 0:
		var direction = -1 if player.sprite.flip_h else 1
		var start = player.position + Vector2(direction * 12, -25)
		draw_line(start, start + Vector2(direction * player.shot_length, 0), Color("ffe69a"), 1.0)


func restart() -> void:
	completed = false
	transitioning = false
	lift.reset_lift()
	player.reset_at(Vector2(48, LOWER))
	notice = ""
	notice_time = 0.0


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_D: interact()
		KEY_R: restart()
		KEY_ESCAPE, KEY_G:
			get_viewport().set_input_as_handled()
			if state_from_s1.get("accepted", false): EXIT_NOTICE.show(self, player)
			else: get_tree().change_scene_to_file("res://scenes/galeria.tscn")
			return
		_: return
	get_viewport().set_input_as_handled()


func draw_hud() -> void:
	var font = ThemeDB.fallback_font
	hud.draw_rect(Rect2(0, 0, 320, 20), Color("171e20e8"))
	var label = "MINA / ASCENSOR  |  SALUD: %s/3" % player.health
	if player.health <= 0: label = "NICO DERROTADO - R PARA REINTENTAR"
	if completed: label = "SALIDA AL DEPOSITO"
	hud.draw_string(font, Vector2(4, 9), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d5a353"))
	var hint = "D: usa o llama ascensor | izquierda: volver"
	if notice_time > 0: hint = notice
	if completed: hint = "Entrada al deposito."
	hud.draw_string(font, Vector2(4, 18), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("aeb3a1"))
	hud.draw_string(font, Vector2(4, 178), "Arriba salto | Abajo agacha | A tiro | S corre | D | R", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d6c39a"))
