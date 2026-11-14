# Arena de Ferruna; la captura y el cargamento cierran el contrato terrestre.
extends Node2D

const NICO = preload("res://scenes/nico_sala.tscn")
const EXIT_NOTICE = preload("res://scripts/aviso_salida_campana.gd")
const BOSS = preload("res://scripts/perforadora_sala.gd")
const BACKGROUND = preload("res://scripts/fondo_ferruna.gd")
const BRAKK_FRAMES = preload("res://assets/brakk/brakk.tres")
const CAPTURE_FIELD = preload("res://assets/brakk/baliza_captura.png")
const DIALOGUE = preload("res://scripts/dialogo_breve.gd")
const FLOOR_Y = 144
var player: CharacterBody2D
var boss: Node2D
var camera: Camera2D
var hud: Node2D
var background: Node2D
var carried_state: Dictionary = {}
var transitioning := false
var marker: Node2D
var brakk: AnimatedSprite2D

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	process_physics_priority = 1
	if get_tree().has_meta("ferruna_entrada_s4"):
		carried_state = get_tree().get_meta("ferruna_entrada_s4")
		get_tree().remove_meta("ferruna_entrada_s4")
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
	player.reset_at(Vector2(32, FLOOR_Y))
	player.health = carried_state.get("health", 3)
	player.sprite.flip_h = carried_state.get("player_facing_left", false)
	boss = BOSS.new()
	boss.name = "Perforadora"
	boss.player = player
	add_child(boss)
	boss.health = carried_state.get("boss_health", boss.MAX_HEALTH)
	boss.position = carried_state.get("boss_position", boss.position)
	boss.facing = carried_state.get("boss_facing", boss.facing)
	boss.sprite.flip_h = boss.facing < 0
	boss.sprite.animation_finished.connect(_on_boss_animation_finished)
	if boss.health <= 0:
		boss.restore_defeated()
		show_brakk()
	marker = Node2D.new()
	marker.name = "IndicadorNucleo"
	marker.z_index = 10
	marker.draw.connect(draw_core_marker)
	add_child(marker)
	camera = Camera2D.new()
	camera.name = "Camara"
	camera.position = Vector2(160, 90)
	camera.limit_left = 0
	camera.limit_right = 320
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

func _physics_process(_delta: float) -> void:
	if player.position.y > 208 and player.active:
		var health = player.health
		player.reset_at(Vector2(32, FLOOR_Y))
		player.health = health
	if player.position.x <= 12 and player.active and not transitioning:
		transitioning = true
		player.active = false
		player.clear_input()
		carried_state.merge({"health": player.health, "boss_health": boss.health, "boss_position": boss.position, "boss_facing": boss.facing, "player_facing_left": player.sprite.flip_h}, true)
		get_tree().set_meta("ferruna_retorno_s3", carried_state)
		get_tree().call_deferred("change_scene_to_file", "res://scenes/ferruna_sala_03.tscn")
	if hud: hud.queue_redraw()
	if marker: marker.queue_redraw()
	queue_redraw()

func fire_shot(direction: int) -> void:
	var origin = player.position + Vector2(direction * 12, -25)
	var core_distance = (boss.core_position().x - origin.x) * direction
	if core_distance <= player.shot_length:
		boss.receive_shot(origin, direction)

func _draw() -> void:
	if is_instance_valid(player) and player.shot_flash > 0:
		var direction = -1 if player.sprite.flip_h else 1
		var start = player.position + Vector2(direction * 12, -25)
		draw_line(start, start + Vector2(direction * player.shot_length, 0), Color("ffe69a"), 1.0)

func draw_core_marker() -> void:
	if is_instance_valid(boss) and boss.state == "exposed":
		var core = boss.core_position()
		var color = Color("f2cd6e") if boss.hits_this_window < boss.HITS_PER_WINDOW else Color("719a9b")
		marker.draw_rect(Rect2(core - Vector2(7, 7), Vector2(14, 14)), color, false, 1.0)
	if is_instance_valid(brakk) and carried_state.get("brakk_captured", false):
		# Señal persistente fuera del sprite aprobado: se conserva al volver a S4.
		if brakk.animation == &"capture" and not brakk.is_playing():
			marker.draw_texture(CAPTURE_FIELD, brakk.position + Vector2(-18, -36))
		var at: Vector2 = brakk.position + Vector2(-22, -50)
		marker.draw_rect(Rect2(at, Vector2(44, 11)), Color("172b2be8"))
		marker.draw_rect(Rect2(at, Vector2(44, 11)), Color("d9c58e"), false)
		marker.draw_string(ThemeDB.fallback_font, at + Vector2(3, 8), "DETENIDO", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color("f2cd6e"))

func _on_boss_animation_finished() -> void:
	if boss.state == "deactivate" and boss.sprite.animation == &"deactivate": show_brakk()

func show_brakk() -> void:
	if is_instance_valid(brakk): return
	brakk = AnimatedSprite2D.new()
	brakk.name = "Brakk"
	brakk.sprite_frames = BRAKK_FRAMES
	brakk.centered = false
	brakk.offset = Vector2(-14, -32)
	brakk.position = Vector2(clampf(boss.position.x - boss.facing * 52, 24, 296), FLOOR_Y)
	brakk.flip_h = boss.facing > 0
	add_child(brakk)
	if carried_state.get("brakk_captured", false):
		brakk.play("capture")
		brakk.stop()
		brakk.frame = brakk.sprite_frames.get_frame_count("capture") - 1
	else:
		brakk.play("idle")

func interact() -> bool:
	if not player.active or not is_instance_valid(brakk) or carried_state.get("brakk_captured", false): return false
	if absf(player.position.x - brakk.position.x) > 32 or absf(player.position.y - FLOOR_Y) > 12: return false
	brakk.flip_h = player.position.x < brakk.position.x
	player.sprite.flip_h = player.position.x > brakk.position.x
	carried_state["brakk_captured"] = true
	var dialogue = DIALOGUE.new()
	add_child(dialogue)
	dialogue.finished.connect(func() -> void:
		if is_instance_valid(brakk): brakk.play("capture")
	)
	dialogue.start(player, [["BRAKK", "¡Me rindo! Los núcleos están en el\ndepósito. No le hagas más a mi niña."], ["NICO", "Tu niña intentó atropellarme.\nManos arriba, Brakk."]])
	return true

func restart() -> void:
	transitioning = false
	player.reset_at(Vector2(32, FLOOR_Y))
	boss.reset_boss()
	if is_instance_valid(brakk):
		brakk.queue_free()
		brakk = null
	for field in ["boss_health", "boss_position", "boss_facing", "brakk_captured", "cargo_recovered", "contract_complete"]:
		carried_state.erase(field)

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
	var label = "BRAKK / PERFORADORA | NICO %s/3 | NUCLEO %s/5" % [player.health, boss.health]
	if player.health <= 0: label = "NICO DERROTADO - R PARA REINTENTAR"
	elif boss.health <= 0: label = "PERFORADORA DESACTIVADA"
	if carried_state.get("contract_complete", false): label = "CONTRATO RESUELTO - REGRESO PENDIENTE"
	hud.draw_string(font, Vector2(4, 9), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d5a353"))
	var hint = "Salta el chasis y dispara desde atras"
	if boss.state == "anticipation": hint = "AVISO: EMBESTIDA" if boss.attack_kind == "charge" else "AVISO: TALADRO FRONTAL"
	elif boss.state == "exposed": hint = "NUCLEO EXPUESTO: DISPARA DESDE ATRAS" if boss.hits_this_window < boss.HITS_PER_WINDOW else "BLINDAJE CERRADO: ESPERA NUEVO ATAQUE"
	elif boss.state == "deactivate":
		if carried_state.get("contract_complete", false): hint = "Brakk capturado y nucleos recuperados."
		elif carried_state.get("brakk_captured", false): hint = "Brakk capturado. Regresa al cargamento."
		elif is_instance_valid(brakk): hint = "D junto a Brakk: capturarlo sin violencia."
		else: hint = "La perforadora se esta desactivando..."
	hud.draw_string(font, Vector2(4, 18), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("aeb3a1"))
	hud.draw_string(font, Vector2(4, 178), "Arriba salto | Abajo agacha | A tiro | S corre | D | R", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d6c39a"))
