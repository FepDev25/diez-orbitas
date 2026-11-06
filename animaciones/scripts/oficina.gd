extends Node2D

const NICO = preload("res://scenes/nico_sala.tscn")
const DIALOGUE = preload("res://scripts/dialogo_breve.gd")
const MARA = preload("res://assets/mara/mara.tres")
const BIXO = preload("res://assets/bixo/bixo.tres")
const ENA = preload("res://assets/ena/ena.tres")
const RUSK = preload("res://assets/veyr_rusk/veyr_rusk.tres")
const SHIP = preload("res://assets/cuota37/cuota37.tres")
var player: CharacterBody2D
var state: Dictionary = {}
var hud: Node2D

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if get_tree().has_meta("oficina_retorno"):
		state = get_tree().get_meta("oficina_retorno")
		get_tree().remove_meta("oficina_retorno")
	var floor_body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(340, 20)
	shape.shape = rect
	shape.position = Vector2(160, 154)
	floor_body.add_child(shape)
	add_child(floor_body)
	_add_npc(MARA, Vector2(68, 144), Vector2(-16, -48))
	_add_npc(ENA, Vector2(115, 144), Vector2(-16, -48))
	_add_npc(RUSK, Vector2(162, 144), Vector2(-16, -48))
	_add_npc(BIXO, Vector2(211, 144), Vector2(-16, -40))
	_add_npc(SHIP, Vector2(274, 112), Vector2(-40, -16), "cruise")
	player = NICO.instantiate()
	add_child(player)
	player.reset_at(Vector2(32 if state.is_empty() else 250, 144))
	var ui := CanvasLayer.new()
	ui.layer = 2
	add_child(ui)
	hud = Node2D.new()
	hud.draw.connect(draw_hud)
	ui.add_child(hud)

func _add_npc(frames: SpriteFrames, pos: Vector2, offset: Vector2, animation: String = "idle") -> void:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.centered = false
	sprite.offset = offset
	sprite.position = pos
	add_child(sprite)
	sprite.play(animation)

func _physics_process(_delta: float) -> void:
	player.position.x = clampf(player.position.x, 12, 308)
	hud.queue_redraw()

func fire_shot(_direction: int) -> void:
	pass # No hay combate en la Oficina.

func interact() -> void:
	var x: float = player.position.x
	var lines: Array = []
	if x < 91:
		if state.get("contract_complete", false) and not state.get("paid", false):
			state["paid"] = true
			lines = [["MARA", "Brakk detenido y nucleos recuperados.\nContrato cerrado: 1.000 creditos."], ["BANCO TERRESTRE", "Interes retroactivo de hipoteca\nbisabuela: 970 creditos."], ["NICO", "Treinta creditos. Mi deuda acaba\nde conocer a mis nietos."], ["MARA", "Buen trabajo, Nico. La Oficina\nte avisara del siguiente contrato."]]
		elif state.get("paid", false):
			lines = [["MARA", "El contrato de Ferruna esta cerrado.\nConserva el recibo, por si acaso."]]
		else:
			state["accepted"] = true
			lines = [["MARA", "Contrato: Ferruna. Brakk robo\nnucleos vitales para la mina."], ["MARA", "Capturalo y recupera el cargamento.\nBixo te espera junto a la nave."], ["NICO", "Con una oportunidad me vale,\nsi paga."]]
	elif x < 140:
		lines = [["ENA", "Las comunicaciones con Ferruna\nestan abiertas. Buena suerte."]]
	elif x < 185:
		lines = [["RUSK", "La Oficina ofrece segundas\noportunidades, Nico."]]
	elif x < 235:
		lines = [["BIXO", "La Cuota 37 esta lista. Esquiva\nlos restos minerales al acercarte."], ["NICO", "La cinta estructural tambien\ncuenta como reparacion, supongo."]]
	else:
		if state.get("accepted", false) and not state.get("contract_complete", false):
			get_tree().set_meta("viaje_estado", state)
			get_tree().change_scene_to_file("res://scenes/viaje_ferruna.tscn")
			return
		lines = [["NICO", "Primero necesito un contrato.\nMara esta en el mostrador."]] if not state.get("paid", false) else [["NICO", "La Cuota 37 merece un descanso."]]
	var dialogue = DIALOGUE.new()
	add_child(dialogue)
	dialogue.start(player, lines)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode == KEY_E:
		get_viewport().set_input_as_handled()
		interact()
	elif event.keycode == KEY_ESCAPE or event.keycode == KEY_G:
		get_tree().change_scene_to_file("res://scenes/galeria.tscn")

func _draw() -> void:
	draw_rect(Rect2(0, 0, 320, 180), Color("26343c"))
	draw_rect(Rect2(0, 22, 320, 91), Color("344a52"))
	for x in range(0, 320, 40):
		draw_rect(Rect2(x, 25, 2, 87), Color("1b2930"))
	draw_rect(Rect2(0, 144, 320, 36), Color("5c5649"))
	draw_rect(Rect2(0, 144, 320, 3), Color("b49966"))
	draw_rect(Rect2(24, 75, 72, 5), Color("b49966"))
	draw_rect(Rect2(24, 80, 72, 6), Color("273338"))
	draw_string(ThemeDB.fallback_font, Vector2(242, 76), "HANGAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d5a353"))

func draw_hud() -> void:
	hud.draw_rect(Rect2(0, 0, 320, 20), Color("171e20ef"))
	var label := "OFICINA | E hablar / interactuar"
	if state.get("contract_complete", false) and not state.get("paid", false): label = "FERRUNA RESUELTO | Cobra con Mara a la izquierda"
	elif state.get("paid", false): label = "CONTRATO COBRADO | Primera version completa"
	elif state.get("accepted", false): label = "FERRUNA ACEPTADO | Nave a la derecha"
	hud.draw_string(ThemeDB.fallback_font, Vector2(4, 12), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("f2cd6e"))
