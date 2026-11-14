extends Node2D

const NICO = preload("res://scenes/nico_sala.tscn")
const DIALOGUE = preload("res://scripts/dialogo_breve.gd")
const CAMPAIGN = preload("res://scripts/campana.gd")
const MARA = preload("res://assets/mara/mara.tres")
const BIXO = preload("res://assets/bixo/bixo.tres")
const ENA = preload("res://assets/ena/ena.tres")
const RUSK = preload("res://assets/veyr_rusk/veyr_rusk.tres")
const SHIP_STATIC = preload("res://assets/cuota37/cuota37_static.png")
const OFFICE_ART = preload("res://assets/oficina/oficina_ogrc.png")
const WIDTH = 768
var player: CharacterBody2D
var state: Dictionary = {}
var hud: Node2D
var camera: Camera2D
var npcs: Dictionary = {}
var hangar_ship: Sprite2D

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if get_tree().has_meta("oficina_retorno"):
		state = get_tree().get_meta("oficina_retorno")
		get_tree().remove_meta("oficina_retorno")
	var floor_body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(WIDTH + 20, 20)
	shape.shape = rect
	shape.position = Vector2(WIDTH / 2, 154)
	floor_body.add_child(shape)
	add_child(floor_body)
	npcs["Mara"] = _add_npc(MARA, Vector2(155, 144), Vector2(-16, -48))
	npcs["Ena"] = _add_npc(ENA, Vector2(302, 144), Vector2(-16, -48))
	npcs["Rusk"] = _add_npc(RUSK, Vector2(395, 144), Vector2(-16, -48))
	npcs["Bixo"] = _add_npc(BIXO, Vector2(553, 144), Vector2(-16, -40))
	# En reposo usa el casco aprobado sin estelas; el vuelo conserva su atlas.
	hangar_ship = Sprite2D.new()
	hangar_ship.name = "NaveHangar"
	hangar_ship.texture = SHIP_STATIC
	hangar_ship.centered = false
	hangar_ship.offset = Vector2(-24, -16)
	hangar_ship.position = Vector2(690, 107)
	hangar_ship.scale = Vector2(3, 3)
	add_child(hangar_ship)
	player = NICO.instantiate()
	add_child(player)
	player.reset_at(Vector2(82 if state.is_empty() else 650, 144))
	camera = Camera2D.new()
	camera.position = Vector2(clampf(player.position.x, 160, WIDTH - 160), 90)
	camera.limit_left = 0
	camera.limit_right = WIDTH
	camera.limit_top = 0
	camera.limit_bottom = 180
	add_child(camera)
	camera.make_current()
	var ui := CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	hud = Node2D.new()
	hud.draw.connect(draw_hud)
	ui.add_child(hud)
	if get_tree().has_meta("oficina_fade_in"):
		get_tree().remove_meta("oficina_fade_in")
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

func _add_npc(frames: SpriteFrames, pos: Vector2, offset: Vector2, animation: String = "idle") -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.centered = false
	sprite.offset = offset
	sprite.position = pos
	add_child(sprite)
	sprite.play(animation)
	return sprite

func _physics_process(_delta: float) -> void:
	player.position.x = clampf(player.position.x, 12, WIDTH - 12)
	camera.position = Vector2(roundf(clampf(player.position.x, 160, WIDTH - 160)), 90)
	hud.queue_redraw()

func fire_shot(_direction: int) -> void:
	pass # No hay combate en la Oficina.

func interact() -> void:
	var x: float = player.position.x
	var lines: Array = []
	var npc: AnimatedSprite2D
	if absf(player.position.y - 144) > 12: return
	if absf(x - 155) <= 36:
		npc = npcs["Mara"]
		if state.get("contract_complete", false) and not state.get("paid", false):
			CAMPAIGN.settle(state)
			if CAMPAIGN.current(state) == 1:
				lines = [["MARA", "Brakk detenido y la carga intacta.\nAhí tienes: mil créditos."], ["BANCO TERRESTRE", "Cargo: interés retroactivo de la\nhipoteca bisabuela. Total: 970."], ["NICO", "Treinta créditos. Voy a pedirle\nal banco una foto de la casa."], ["MARA", "Pídela por escrito. En dos siglos\nquizá te contesten. Buen trabajo."]]
			elif CAMPAIGN.current(state) == 4:
				lines = [["MARA", "Informe recibido. El pago de\nCineria ha quedado retenido."], ["NICO", "Claro. La verdad tampoco cotiza."]]
			else:
				lines = [["MARA", "Informe recibido. Contrato cerrado."], ["BANCO TERRESTRE", "La recompensa está sujeta a cargos\nde amortización histórica."], ["NICO", "El banco siempre llega primero."]]
		elif state.get("paid", false):
			if CAMPAIGN.next_contract(state):
				var contract: Dictionary = CAMPAIGN.CONTRACTS[CAMPAIGN.current(state) - 1]
				state["accepted"] = true
				lines = [["MARA", "Siguiente contrato: %s.\nObjetivo: %s." % [contract.world, contract.target]], ["NICO", "Otro expediente. Espero que el\nbanco no haya llegado ya."]]
			else:
				lines = [["MARA", "Diez contratos cerrados.\nGuarda todos los recibos."]]
		elif CAMPAIGN.current(state) == 1:
			state["accepted"] = true
			lines = [["MARA", "Ferruna. Brakk se llevó los núcleos.\nLa mina se está quedando sin aire."], ["MARA", "Tráelo vivo y recupera la carga.\nDel papeleo me encargo yo."], ["NICO", "¿Tú haces el papeleo?\nEmpieza a gustarme este trabajo."]]
		else:
			var contract: Dictionary = CAMPAIGN.CONTRACTS[CAMPAIGN.current(state) - 1]
			state["accepted"] = true
			lines = [["MARA", "Contrato: %s.\nObjetivo: %s." % [contract.world, contract.target]]]
	elif absf(x - 302) <= 30:
		npc = npcs["Ena"]
		lines = [["ENA", "La señal de Ferruna tiene ruido.\nSi se corta, espera. Te encontraré."]]
	elif absf(x - 395) <= 30:
		npc = npcs["Rusk"]
		lines = [["RUSK", "Aquí damos segundas oportunidades.\nProcura no necesitar la tercera."]]
	elif absf(x - 553) <= 30:
		npc = npcs["Bixo"]
		lines = [["BIXO", "Ajusté los motores. Si oyes algo\nsuelto, seguramente es decorativo."], ["NICO", "¿Seguramente?\nBixo, me llenas de confianza."]]
	elif absf(x - 690) <= 45:
		if state.get("accepted", false) and not state.get("contract_complete", false) and CAMPAIGN.CONTRACTS[CAMPAIGN.current(state) - 1].available:
			get_tree().set_meta("hangar_estado", state)
			get_tree().set_meta("hangar_regreso", false)
			get_tree().change_scene_to_file("res://scenes/hangar_transicion.tscn")
			return
		if state.get("accepted", false) and not CAMPAIGN.CONTRACTS[CAMPAIGN.current(state) - 1].available:
			lines = [["NICO", "Destino aún no disponible.\nLa ruta necesita preparación."]]
		else:
			lines = [["NICO", "Primero, un contrato.\nLuego ya veremos si esto despega."]] if not state.get("paid", false) else [["NICO", "Descansa, Cuota. Hoy nos lo ganamos."]]
	else:
		return
	if is_instance_valid(npc):
		npc.flip_h = player.position.x < npc.position.x
		player.sprite.flip_h = player.position.x > npc.position.x
	var dialogue = DIALOGUE.new()
	add_child(dialogue)
	dialogue.start(player, lines)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode == KEY_D:
		get_viewport().set_input_as_handled()
		interact()
	elif event.keycode == KEY_ESCAPE or event.keycode == KEY_G:
		get_tree().change_scene_to_file("res://scenes/galeria.tscn")

func _draw() -> void:
	draw_texture(OFFICE_ART, Vector2.ZERO)

func draw_hud() -> void:
	hud.draw_rect(Rect2(0, 0, 320, 20), Color("171e20ef"))
	var label := "OFICINA | Flechas mover | D interactuar"
	if state.get("contract_complete", false) and not state.get("paid", false): label = "CONTRATO RESUELTO | Cobra con Mara"
	elif CAMPAIGN.finished(state): label = "DIEZ CONTRATOS CERRADOS"
	elif state.get("paid", false): label = "CONTRATO CERRADO | Habla con Mara"
	elif state.get("accepted", false): label = "%s | %s" % [CAMPAIGN.CONTRACTS[CAMPAIGN.current(state) - 1].world.to_upper(), "Nave a la derecha" if CAMPAIGN.CONTRACTS[CAMPAIGN.current(state) - 1].available else "Ruta no disponible"]
	hud.draw_string(ThemeDB.fallback_font, Vector2(4, 12), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("f2cd6e"))
