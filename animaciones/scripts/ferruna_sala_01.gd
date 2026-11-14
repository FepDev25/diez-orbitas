# Primera sala de recorrido con arte aprobado; no es el nivel ni el contrato completo.
extends Node2D

const WIDTH = 800
const FLOOR_Y = 144
const NICO = preload("res://scenes/nico_sala.tscn")
const EXIT_NOTICE = preload("res://scripts/aviso_salida_campana.gd")
const GUARD = preload("res://scripts/guardia_sala.gd")
const BACKGROUND = preload("res://scripts/fondo_ferruna.gd")
const DORNA_FRAMES = preload("res://assets/dorna/dorna.tres")
const DIALOGUE = preload("res://scripts/dialogo_breve.gd")
const OPEN_GATE = preload("res://assets/ferruna_objetos/ferruna_compuerta_activo.png")
const CLOSED_GATE = preload("res://assets/ferruna_objetos/ferruna_compuerta_inactivo.png")
const ACTIVE_PANEL = preload("res://assets/ferruna_objetos/ferruna_panel_activo.png")
const INACTIVE_PANEL = preload("res://assets/ferruna_objetos/ferruna_panel_inactivo.png")
var player: CharacterBody2D
var guard: Node2D
var camera: Camera2D
var background: Node2D
var hud: Node2D
var checkpoint_x := 80.0
var gate_open := false
var completed := false
var falls := 0
var notice := ""
var notice_time := 0.0
var carried_state: Dictionary = {}
var dorna: AnimatedSprite2D


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Seguir a Nico DESPUÉS de moverlo en este mismo tick, sin un frame de retraso.
	process_physics_priority = 1
	var back_canvas = CanvasLayer.new()
	back_canvas.name = "FondoPantalla"
	back_canvas.layer = -1
	add_child(back_canvas)
	background = BACKGROUND.new()
	back_canvas.add_child(background)
	# El marco conserva su franja libre, pero NO debe quedar detrás del terreno
	# por pertenecer al canvas de fondo: lo reubicamos en otro canvas, bajo el HUD.
	var front_canvas = CanvasLayer.new()
	front_canvas.name = "MarcoPantalla"
	front_canvas.layer = 1
	add_child(front_canvas)
	background.planes[4].reparent(front_canvas, false)
	player = NICO.instantiate()
	add_child(player)
	player.reset_at(Vector2(80, FLOOR_Y))
	guard = GUARD.new()
	guard.name = "Guardia"
	guard.player = player
	add_child(guard)
	guard.reset_guard()
	dorna = AnimatedSprite2D.new()
	dorna.name = "Dorna"
	dorna.sprite_frames = DORNA_FRAMES
	dorna.centered = false
	dorna.offset = Vector2(-14, -32)
	dorna.position = Vector2(128, FLOOR_Y)
	add_child(dorna)
	dorna.play("idle")
	if get_tree().has_meta("ferruna_desde_viaje"):
		carried_state = get_tree().get_meta("ferruna_desde_viaje")
		get_tree().remove_meta("ferruna_desde_viaje")
	if get_tree().has_meta("ferruna_retorno_s1"):
		var saved: Dictionary = get_tree().get_meta("ferruna_retorno_s1")
		carried_state = saved.duplicate(true)
		get_tree().remove_meta("ferruna_retorno_s1")
		player.reset_at(Vector2(760, FLOOR_Y))
		player.health = saved.get("health", 3)
		player.sprite.flip_h = saved.get("player_facing_left", true)
		checkpoint_x = 512.0
		gate_open = true
		$Compuerta/Colision.set_deferred("disabled", true)
		$Compuerta/Imagen.texture = OPEN_GATE
		$Panel.texture = ACTIVE_PANEL
		guard.position = saved.get("guard_position", Vector2(620, FLOOR_Y))
		guard.health = saved.get("guard_health", 3)
		if guard.health <= 0:
			guard.set_state("defeat")
			guard.sprite.stop()
			guard.sprite.frame = guard.sprite.sprite_frames.get_frame_count("defeat") - 1
	camera = Camera2D.new()
	camera.name = "Camara"
	camera.position_smoothing_enabled = false
	camera.limit_left = 0
	camera.limit_right = WIDTH
	camera.limit_top = 0
	camera.limit_bottom = 180
	camera.position = Vector2(160, 90)
	add_child(camera)
	camera.make_current()
	var ui = CanvasLayer.new()
	ui.layer = 2
	ui.name = "Interfaz"
	add_child(ui)
	hud = Node2D.new()
	hud.draw.connect(draw_hud)
	ui.add_child(hud)
	if get_tree().has_meta("ferruna_fade_in"):
		get_tree().remove_meta("ferruna_fade_in")
		var overlay := CanvasLayer.new()
		overlay.layer = 10
		add_child(overlay)
		var fade := ColorRect.new()
		fade.size = Vector2(320, 180)
		fade.color = Color.BLACK
		fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(fade)
		var tween := create_tween()
		tween.tween_property(fade, "color:a", 0.0, 0.6)
		tween.tween_callback(overlay.queue_free)


func _physics_process(delta: float) -> void:
	notice_time = maxf(0, notice_time - delta)
	if player.position.y > 208 and player.active:
		falls += 1
		var previous_health = player.health
		player.reset_at(Vector2(checkpoint_x, FLOOR_Y))
		player.health = previous_health
		notice = "Vuelta al apoyo seguro."
		notice_time = 3.0
	if player.position.x >= 496: checkpoint_x = 512
	if gate_open and player.position.x >= 776 and not completed and player.active:
		completed = true
		player.active = false
		player.clear_input()
		carried_state.merge({"health": player.health, "guard_health": guard.health, "guard_position": guard.position, "player_facing_left": player.sprite.flip_h}, true)
		get_tree().set_meta("ferruna_s1_estado", carried_state)
		get_tree().call_deferred("change_scene_to_file", "res://scenes/ferruna_sala_02.tscn")
	# Cámara real de esta sala, redondeada, con 48px de anticipación y sin scroll vertical.
	camera.position = Vector2(roundf(clampf(player.position.x + 48, 160, WIDTH - 160)), 90)
	background.apply_offset(camera.position.x - 160)
	if hud: hud.queue_redraw()
	queue_redraw()


func fire_shot(direction: int) -> void:
	var dx = (guard.position.x - player.position.x) * direction
	if dx >= 0 and maxf(0, dx - 12) <= player.shot_length and absf(guard.position.y - player.position.y) < 24:
		guard.receive_shot()


func _draw() -> void:
	if is_instance_valid(player) and player.shot_flash > 0:
		var direction = -1 if player.sprite.flip_h else 1
		var start = player.position + Vector2(direction * 12, -25)
		draw_line(start, start + Vector2(direction * player.shot_length, 0), Color("ffe69a"), 1.0)


func interact() -> bool:
	if player.active and absf(player.position.x - dorna.position.x) <= 30 and absf(player.position.y - FLOOR_Y) <= 12:
		dorna.flip_h = player.position.x < dorna.position.x
		player.sprite.flip_h = player.position.x > dorna.position.x
		var dialog = DIALOGUE.new()
		add_child(dialog)
		if carried_state.get("contract_complete", false):
			dialog.finished.connect(return_to_office)
			dialog.start(player, [["DORNA", "Los núcleos han vuelto. Ahí abajo\nya se oye otra vez el ventilador."], ["NICO", "Me alegro. Mi banco no va a cobrar\nsolo; será mejor que regrese."]])
		else:
			dialog.start(player, [["DORNA", "Brakk nos dejó sin núcleos.\nEl aire de abajo no durará mucho."], ["DORNA", "Abre la compuerta con el panel.\nEl ascensor te lleva al depósito."], ["NICO", "Traigo de vuelta a Brakk y la carga.\nSi veo aire por el camino, también."]])
		return true
	if completed or gate_open or absf(player.position.x - 680) > 32 or absf(player.position.y - FLOOR_Y) > 12:
		return false
	gate_open = true
	$Compuerta/Colision.set_deferred("disabled", true)
	$Compuerta/Imagen.texture = OPEN_GATE
	$Panel.texture = ACTIVE_PANEL
	notice = "Compuerta abierta. Salida de prueba hacia el ascensor."
	notice_time = 3
	return true


func return_to_office() -> void:
	get_tree().set_meta("viaje_estado", carried_state)
	get_tree().call_deferred("change_scene_to_file", "res://scenes/viaje_ferruna.tscn")


func restart() -> void:
	# Una vez resuelto el contrato, reiniciar la sala no debe borrar la
	# captura y el cargamento necesarios para regresar con Dorna.
	if carried_state.get("contract_complete", false):
		notice = "Contrato resuelto. Habla con Dorna para regresar."
		notice_time = 3
		return
	gate_open = false
	completed = false
	checkpoint_x = 80
	$Compuerta/Colision.set_deferred("disabled", false)
	$Compuerta/Imagen.texture = CLOSED_GATE
	$Panel.texture = INACTIVE_PANEL
	player.reset_at(Vector2(80, FLOOR_Y))
	guard.reset_guard()
	var accepted = carried_state.get("accepted", false)
	carried_state.clear()
	if accepted: carried_state["accepted"] = true
	notice_time = 0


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
	var label = "MINA / COMBATE  |  SALUD: %s/3" % player.health
	if player.health <= 0: label = "NICO DERROTADO - R PARA REINTENTAR"
	if completed: label = "SALA RECORRIDA - ASCENSOR AUN PENDIENTE"
	hud.draw_string(font, Vector2(4, 9), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d5a353"))
	var hint = "Flechas mueven | Arriba salta | Abajo agacha"
	if completed: hint = "No es contrato completado. R reinicia / ESC galeria"
	elif notice_time > 0: hint = notice
	elif absf(player.position.x - dorna.position.x) <= 30: hint = "D: hablar con Dorna"
	elif carried_state.get("contract_complete", false): hint = "Vuelve a la entrada y habla con Dorna <"
	elif not gate_open and absf(player.position.x - 680) <= 32: hint = "D: activar panel y abrir la compuerta"
	elif player.position.x >= 384 and player.position.x < 488: hint = "Desnivel seguro: salta para volver a subir"
	elif player.position.x >= 496: hint = "Guardia: esquiva y dispara al indicador dorado"
	hud.draw_string(font, Vector2(4, 18), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("aeb3a1"))
	hud.draw_string(font, Vector2(4, 178), "Arriba salto | Abajo agacha | A tiro | S corre | D | R", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d6c39a"))
