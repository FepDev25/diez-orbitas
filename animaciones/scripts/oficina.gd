extends Node2D

const NICO = preload("res://scenes/nico_sala.tscn")
const DIALOGUE = preload("res://scripts/dialogo_breve.gd")
const EXIT_NOTICE = preload("res://scripts/aviso_salida_campana.gd")
const CAMPAIGN = preload("res://scripts/campana.gd")
const MARA = preload("res://assets/mara/mara.tres")
const BIXO = preload("res://assets/bixo/bixo.tres")
const ENA = preload("res://assets/ena/ena.tres")
const RUSK = preload("res://assets/veyr_rusk/veyr_rusk.tres")
const SHIP_STATIC = preload("res://assets/cuota37/cuota37_static.png")
const OFFICE_ART = preload("res://assets/oficina/oficina_ogrc.png")
const WIDTH = 768
# Comentarios breves ligados al siguiente contrato; Rusk aún es Veyr.
const REACTIONS = [
 {"Ena": "La señal de Ferruna tiene ruido.\nSi se corta, te encontraré.", "Rusk": "Aquí damos segundas oportunidades.\nProcura no necesitar la tercera."},
 {"Ena": "Helíade mezcla máquinas y templos.\nNo confundas una cosa con la otra.", "Rusk": "Talos disfruta de la atención.\nProcura que deje de recibirla."},
 {"Ena": "Los hospitales de Nocturna esperan\nel cargamento médico.", "Bixo": "Allí necesitan suministros médicos,\nno una lección sobre colmillos."},
 {"Ena": "Hay un rumor en Nocturna: un\ntraficante cambiaba de cara.", "Rusk": "Si Caldor pronuncia un nombre,\nquiero saberlo inmediatamente."},
 {"Ena": "La ruta a Cineria se filtró desde\nla Oficina. Guardaré la insignia.", "Rusk": "Caldor no era de fiar. Espero\nque Neotera sea más sencilla."},
 {"Ena": "El lector de Neotera podría\nservir para verificar identidades.", "Bixo": "La deuda de Nico es más vieja\nque muchas generaciones de Brevía."},
 {"Ena": "La orden de Lía vino del director,\nfuera del circuito ordinario.", "Rusk": "Ese expediente es prioritario.\nNo pierdas tiempo con preguntas."},
 {"Ena": "Mara encontró órdenes especiales\nsin su sello de validación.", "Rusk": "Tu licencia depende de que cumplas\nlas órdenes, Nico."},
 {"Ena": "Los registros de Lía y la insignia\ncomparten los tres cortes.", "Bixo": "Última Brasa necesita aire y comida.\nLa Cuota llegará hasta allí."},
 {"Ena": "La carta de Tera señala Mímesis.\nLleva el lector y ten cuidado.", "Rusk": "El Archivista es peligroso.\nNo permitas que te confunda."},
]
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
	if not state.is_empty():
		state["health"] = 3 # Atención médica al volver de cada misión.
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
			queue_redraw()
			if CAMPAIGN.current(state) == 10:
				lines = [["ENA", "Las pruebas son públicas. Rusk\nha sido rescatado."], ["RUSK", "Recuperaré la Oficina.\nGracias, Nico."], ["MARA", "Tu licencia. Antes, demuestra\nque eres tú."], ["NICO", "¿Cuántas cuotas me quedan?"], ["BIXO", "Según el banco, faltan cuotas\npor nacer."], ["MARA", "Respuesta correcta. Recompensa\nextraordinaria aprobada."], ["BANCO TERRESTRE", "Cuota de regularización\nintergeneracional aplicada."], ["BANCO TERRESTRE", "Enhorabuena, su deuda se ha\nreducido un 0,03 %."], ["ENA", "Hay otro contrato. Ya tengo\nlas coordenadas."], ["BIXO", "¿Qué repararé primero?"], ["NICO", "Vámonos antes de que recalculen."]]
			elif CAMPAIGN.current(state) == 1:
				lines = [["MARA", "Brakk detenido y la carga intacta.\nAhí tienes: mil créditos."], ["BANCO TERRESTRE", "Cargo: interés retroactivo de la\nhipoteca bisabuela. Total: 970."], ["NICO", "Treinta créditos. Voy a pedirle\nal banco una foto de la casa."], ["MARA", "Pídela por escrito. En dos siglos\nquizá te contesten. Buen trabajo."]]
			elif CAMPAIGN.current(state) == 4:
				lines = [["MARA", "Informe recibido. El pago de\nCineria ha quedado retenido."], ["NICO", "Claro. La verdad tampoco cotiza."]]
			elif CAMPAIGN.current(state) == 7:
				lines = [["MARA", "Registré que rechazaste entregar\na Lía. Conservaré el informe."], ["ENA", "La orden vino de Rusk fuera\ndel circuito ordinario."], ["NICO", "Su amenaza a mi licencia no\nconvierte el expediente en verdad."]]
			else:
				lines = [["MARA", "Informe recibido. Contrato cerrado."], ["BANCO TERRESTRE", "La recompensa está sujeta a cargos\nde amortización histórica."], ["NICO", "El banco siempre llega primero."]]
		elif state.get("paid", false):
			if CAMPAIGN.next_contract(state):
				state["accepted"] = true
				lines = CAMPAIGN.BRIEFINGS[CAMPAIGN.current(state) - 1]
			else:
				lines = [["MARA", "Diez contratos cerrados.\nGuarda todos los recibos."]]
		elif CAMPAIGN.current(state) == 1:
			state["accepted"] = true
			lines = [["MARA", "Ferruna. Brakk se llevó los núcleos.\nLa mina se está quedando sin aire."], ["MARA", "Tráelo vivo y recupera la carga.\nDel papeleo me encargo yo."], ["NICO", "¿Tú haces el papeleo?\nEmpieza a gustarme este trabajo."]]
		else:
			state["accepted"] = true
			lines = CAMPAIGN.BRIEFINGS[CAMPAIGN.current(state) - 1]
	elif absf(x - 302) <= 30:
		npc = npcs["Ena"]
		lines = [["ENA", "Las coordenadas del nuevo contrato\nya están listas." if CAMPAIGN.finished(state) else _reaction("Ena", "La señal está clara. Te escucho.")]]
	elif absf(x - 395) <= 30:
		npc = npcs["Rusk"]
		lines = [["RUSK", "Gracias por traerme de vuelta.\nLa Oficina tiene trabajo que hacer." if CAMPAIGN.finished(state) else _reaction("Rusk", "Haz tu trabajo, Nico.")]]
	elif absf(x - 553) <= 30:
		npc = npcs["Bixo"]
		lines = [["BIXO", _reaction("Bixo", "Ajusté los motores. Si oyes algo\nsuelto, seguramente es decorativo.")]]
	elif absf(x - 690) <= 45:
		if CAMPAIGN.finished(state):
			get_tree().set_meta("campana_final", state)
			get_tree().change_scene_to_file("res://scenes/final_campana.tscn")
			return
		var missing: Array = []
		if CAMPAIGN.current(state) == 10:
			missing = CAMPAIGN.missing_mimesis_clues(state)
		if not missing.is_empty():
			lines = [["NICO", "Para ir a Mímesis falta:\n%s." % missing[0]]]
			var missing_dialogue = DIALOGUE.new()
			add_child(missing_dialogue)
			missing_dialogue.start(player, lines)
			return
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

func _reaction(person: String, fallback: String) -> String:
	return REACTIONS[CAMPAIGN.current(state) - 1].get(person, fallback)

func _dialogue_open() -> bool:
	for child in get_children():
		if child.get_script() == DIALOGUE and not child.is_queued_for_deletion(): return true
	return false

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if _dialogue_open(): return
	if event.keycode == KEY_D:
		get_viewport().set_input_as_handled()
		interact()
	elif event.keycode == KEY_ESCAPE or event.keycode == KEY_G:
		get_viewport().set_input_as_handled()
		if not state.is_empty(): EXIT_NOTICE.show(self, player)
		else: get_tree().change_scene_to_file("res://scenes/galeria.tscn")

func _evidence_labels() -> Array[String]:
	var labels: Array[String] = []
	if state.get("mission_4", {}).get("three_cuts_clue", false): labels.append("3 CORTES")
	if state.get("mission_5", {}).get("biometric_reader", false): labels.append("LECTOR")
	if state.get("mission_7", {}).get("evidence_copied", false): labels.append("REGISTROS")
	if state.get("mission_9", {}).get("mimesis_chart", false): labels.append("RUTA")
	if state.get("mission_10", {}).get("evidence_published", false): labels.append("PUBLICADO")
	return labels

func _draw() -> void:
	draw_texture(OFFICE_ART, Vector2.ZERO)
	var evidence := _evidence_labels()
	if evidence.is_empty(): return
	# El monitor de Ena acumula las pistas realmente recogidas.
	draw_rect(Rect2(270, 65, 62, 25), Color("1d3d40"))
	var font := ThemeDB.fallback_font
	for i in evidence.size():
		var column := i % 2
		var row := i / 2
		draw_string(font, Vector2(272 + column * 30, 71 + row * 7), evidence[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 5, Color("b8e4cc"))

func _status_label() -> String:
	if state.get("contract_complete", false) and not state.get("paid", false): return "CONTRATO RESUELTO | Habla con Mara"
	if CAMPAIGN.finished(state): return "DIEZ CONTRATOS | Embarca en La Cuota 37"
	if state.get("paid", false): return "CONTRATO CERRADO | Habla con Mara"
	if state.get("accepted", false): return "%s | %s" % [CAMPAIGN.CONTRACTS[CAMPAIGN.current(state) - 1].world.to_upper(), "Nave a la derecha" if CAMPAIGN.CONTRACTS[CAMPAIGN.current(state) - 1].available else "Ruta no disponible"]
	return "OFICINA | Habla con Mara | D interactuar"

func draw_hud() -> void:
	hud.draw_rect(Rect2(0, 0, 320, 20), Color("171e20ef"))
	hud.draw_string(ThemeDB.fallback_font, Vector2(4, 12), _status_label(), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("f2cd6e"))
