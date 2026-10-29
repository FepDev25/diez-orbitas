# Receta explícita del primer trazado. No se ejecuta al jugar ni durante las pruebas.
# Regenerar solo deliberadamente: sobrescribe la escena de esta sala.
extends SceneTree

var room: Node2D
const TILESET = preload("res://assets/ferruna_terreno/ferruna_16.tres")


func own(node: Node, parent: Node) -> void:
	parent.add_child(node)
	node.owner = room


func put(layer: TileMapLayer, x: int, y: int, id: int) -> void:
	layer.set_cell(Vector2i(x, y), 0, Vector2i(id % 8, id / 8))


func prop(label: String, path: String, pos: Vector2) -> Sprite2D:
	var sprite = Sprite2D.new()
	sprite.name = label
	sprite.texture = load("res://assets/ferruna_objetos/ferruna_" + path + ".png")
	sprite.centered = false
	sprite.position = pos
	own(sprite, room)
	return sprite


func block(label: String, pos: Vector2, size: Vector2) -> StaticBody2D:
	var body = StaticBody2D.new()
	body.name = label
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 2
	own(body, room)
	var shape = CollisionShape2D.new()
	shape.name = "Colision"
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size
	own(shape, body)
	return body


func _initialize() -> void:
	room = Node2D.new()
	room.name = "FerrunaSala01"
	room.set_script(load("res://scripts/ferruna_sala_01.gd"))
	var terrain = TileMapLayer.new()
	terrain.name = "Terreno"
	terrain.tile_set = TILESET
	own(terrain, room)
	for x in range(50):
		var lowered = x in [27, 28]
		put(terrain, x, 10 if lowered else 9, 1 if lowered else 2 if x == 26 else 0 if x == 29 else 1)
		if not lowered: put(terrain, x, 10, 5 if x == 26 else 3 if x == 29 else 4 if x % 2 == 0 else 9)
		put(terrain, x, 11, 4)
	for x in range(12, 15):
		put(terrain, x, 8, 0 if x == 12 else 2 if x == 14 else 1)
		put(terrain, x, 9, 4)
	for x in range(20, 23): put(terrain, x, 7, 16 if x == 20 else 18 if x == 22 else 17)
	for x in [20, 22]:
		var beam = Sprite2D.new()
		beam.name = "VigaPasarela_%d" % x
		beam.texture = TILESET.get_source(0).texture
		beam.region_enabled = true
		beam.region_rect = Rect2(16, 64, 16, 16)
		beam.centered = false
		beam.position = Vector2(x * 16, 120)
		own(beam, room)
		var foot = Sprite2D.new()
		foot.name = "PiePasarela_%d" % x
		foot.texture = beam.texture
		foot.region_enabled = true
		foot.region_rect = Rect2(16, 64, 16, 8)
		foot.centered = false
		foot.position = Vector2(x * 16, 136)
		own(foot, room)
	prop("AvisoDesnivel", "senal", Vector2(400, 124))
	prop("ApoyoSeguro", "lampara", Vector2(504, 120))
	prop("Panel", "panel_inactivo", Vector2(672, 120))
	var gate = block("Compuerta", Vector2(704, 80), Vector2(32, 52))
	gate.get_node("Colision").position = Vector2(24, 34)
	var gate_image = Sprite2D.new()
	gate_image.name = "Imagen"
	gate_image.texture = preload("res://assets/ferruna_objetos/ferruna_compuerta_inactivo.png")
	gate_image.centered = false
	own(gate_image, gate)
	block("LimiteIzquierdo", Vector2(-8, 90), Vector2(16, 180))
	block("LimiteDerecho", Vector2(808, 90), Vector2(16, 180))
	var packed = PackedScene.new()
	var error = packed.pack(room)
	if error == OK: error = ResourceSaver.save(packed, "res://scenes/ferruna_sala_01.tscn")
	room.free()
	if error != OK: push_error("No se pudo guardar la sala: %d" % error)
	else: print("Sala 01 guardada: 800px, terreno editable, desnivel, panel y compuerta.")
	quit(0 if error == OK else 1)
