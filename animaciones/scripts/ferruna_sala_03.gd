# Depósito ferroviario experimental: encuentro aislado, antesala pendiente.
extends Node2D

const WIDTH = 640
const FLOOR_Y = 144
const NICO = preload("res://scenes/nico_sala.tscn")
const EXIT_NOTICE = preload("res://scripts/aviso_salida_campana.gd")
const AUTOMATA = preload("res://scripts/automata_sala.gd")
const BACKGROUND = preload("res://scripts/fondo_ferruna.gd")
var player: CharacterBody2D
var automata: Node2D
var camera: Camera2D
var background: Node2D
var hud: Node2D
var carried_state: Dictionary = {}
var transitioning := false
var completed := false
var notice := ""
var notice_time := 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	process_physics_priority = 1
	if get_tree().has_meta("ferruna_entrada_s3"):
		carried_state = get_tree().get_meta("ferruna_entrada_s3")
		get_tree().remove_meta("ferruna_entrada_s3")
	var from_arena = get_tree().has_meta("ferruna_retorno_s3")
	if from_arena:
		carried_state = get_tree().get_meta("ferruna_retorno_s3")
		get_tree().remove_meta("ferruna_retorno_s3")
	var back = CanvasLayer.new()
	back.layer = -1
	add_child(back)
	background = BACKGROUND.new()
	back.add_child(background)
	background.set_variant(true)
	var front = CanvasLayer.new()
	front.layer = 1
	add_child(front)
	background.planes[4].reparent(front, false)
	player = NICO.instantiate()
	add_child(player)
	player.reset_at(Vector2(48, FLOOR_Y))
	if from_arena: player.reset_at(Vector2(600, FLOOR_Y))
	player.health = carried_state.get("health", 3)
	player.sprite.flip_h = carried_state.get("player_facing_left", from_arena)
	automata = AUTOMATA.new()
	automata.name = "Automata"
	automata.player = player
	add_child(automata)
	automata.reset_automata()
	automata.position = carried_state.get("automata_position", automata.position)
	automata.health = carried_state.get("automata_health", 3)
	$Cargamento.visible = not carried_state.get("cargo_recovered", false)
	if automata.health <= 0:
		automata.set_state("deactivate")
		automata.sprite.stop()
		automata.sprite.frame = automata.sprite.sprite_frames.get_frame_count("deactivate") - 1
	camera = Camera2D.new()
	camera.name = "Camara"
	camera.position_smoothing_enabled = false
	camera.limit_left = 0
	camera.limit_right = WIDTH
	camera.limit_top = 0
	camera.limit_bottom = 180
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
	camera.position = Vector2(roundf(clampf(player.position.x + 48, 160, WIDTH - 160)), 90)
	background.apply_offset(camera.position.x - 160)

func _physics_process(delta: float) -> void:
	notice_time = maxf(0.0, notice_time - delta)
	if player.position.y > 208 and player.active:
		var health = player.health
		player.reset_at(Vector2(80, FLOOR_Y))
		player.health = health
		notice = "Caida recuperada en la entrada."
		notice_time = 2.5
	if player.position.x <= 16 and player.active and not transitioning:
		transitioning = true
		player.active = false
		player.clear_input()
		carried_state.merge({"health": player.health, "automata_health": automata.health, "automata_position": automata.position, "player_facing_left": player.sprite.flip_h}, true)
		get_tree().set_meta("ferruna_retorno_s2", carried_state)
		get_tree().call_deferred("change_scene_to_file", "res://scenes/ferruna_sala_02.tscn")
	if player.position.x >= 616 and player.active and not transitioning:
		completed = true
		transitioning = true
		player.active = false
		player.clear_input()
		carried_state.merge({"health": player.health, "automata_health": automata.health, "automata_position": automata.position, "player_facing_left": player.sprite.flip_h}, true)
		get_tree().set_meta("ferruna_entrada_s4", carried_state)
		get_tree().call_deferred("change_scene_to_file", "res://scenes/ferruna_sala_04.tscn")
	update_camera()
	if hud: hud.queue_redraw()
	queue_redraw()

func fire_shot(direction: int) -> void:
	var dx = (automata.position.x - player.position.x) * direction
	if dx >= 0 and maxf(0, dx - 12) <= player.shot_length and absf(automata.position.y - player.position.y) < 24:
		automata.receive_shot()

func interact() -> bool:
	if not player.active or absf(player.position.x - 544) > 35 or absf(player.position.y - FLOOR_Y) > 12: return false
	if carried_state.get("cargo_recovered", false):
		notice = "Los nucleos ya estan recuperados."
	elif carried_state.get("brakk_captured", false) and carried_state.get("boss_health", 5) <= 0:
		carried_state["cargo_recovered"] = true
		carried_state["contract_complete"] = true
		$Cargamento.visible = false
		notice = "Nucleos recuperados. Vuelve con Dorna."
	else:
		notice = "Nucleos localizados. Brakk sigue adelante."
	notice_time = 3.5
	return true

func _draw() -> void:
	if is_instance_valid(player) and player.shot_flash > 0:
		var direction = -1 if player.sprite.flip_h else 1
		var start = player.position + Vector2(direction * 12, -25)
		draw_line(start, start + Vector2(direction * player.shot_length, 0), Color("ffe69a"), 1.0)

func restart() -> void:
	transitioning = false
	completed = false
	player.reset_at(Vector2(48, FLOOR_Y))
	automata.reset_automata()
	carried_state.erase("automata_health")
	carried_state.erase("automata_position")
	notice_time = 0.0

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_D: interact()
		KEY_R: restart()
		KEY_ESCAPE, KEY_G:
			get_viewport().set_input_as_handled()
			if carried_state.get("accepted", false): EXIT_NOTICE.show(self, player)
			else: get_tree().change_scene_to_file("res://scenes/galeria.tscn")
			return
		_: return
	get_viewport().set_input_as_handled()

func draw_hud() -> void:
	var font = ThemeDB.fallback_font
	hud.draw_rect(Rect2(0, 0, 320, 20), Color("171e20e8"))
	var label = "DEPOSITO FERROVIARIO  |  SALUD: %s/3" % player.health
	if player.health <= 0: label = "NICO DERROTADO - R PARA REINTENTAR"
	elif carried_state.get("contract_complete", false): label = "CONTRATO RESUELTO - REGRESO PENDIENTE"
	elif completed: label = "ANTESALA - BRAKK Y ARENA PENDIENTES"
	hud.draw_string(font, Vector2(4, 9), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d5a353"))
	var hint = "Automata: esquiva y dispara cuando abra"
	if carried_state.get("contract_complete", false): hint = "Vuelve por el ascensor y habla con Dorna."
	if notice_time > 0: hint = notice
	elif completed: hint = "Fin de S3; el contrato aun no esta completo."
	hud.draw_string(font, Vector2(4, 18), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("aeb3a1"))
	hud.draw_string(font, Vector2(4, 178), "Arriba salto | Abajo agacha | A tiro | S corre | D | R", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d6c39a"))
