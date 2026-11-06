# Generador inicial de S3: vuelve a escribir solo esa escena.
extends SceneTree

const TILESET = preload("res://assets/ferruna_terreno/ferruna_16.tres")
var room: Node2D

func own(node: Node, parent: Node) -> void:
	parent.add_child(node)
	node.owner = room

func put(layer: TileMapLayer, x: int, y: int, id: int) -> void:
	layer.set_cell(Vector2i(x, y), 0, Vector2i(id % 8, id / 8))

func prop(name: String, filename: String, pos: Vector2) -> void:
	var sprite = Sprite2D.new()
	sprite.name = name
	sprite.texture = load("res://assets/ferruna_objetos/ferruna_" + filename + ".png")
	sprite.centered = false
	sprite.position = pos
	own(sprite, room)

func block(name: String, pos: Vector2) -> void:
	var body = StaticBody2D.new()
	body.name = name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 2
	own(body, room)
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(16, 180)
	own(shape, body)

func _initialize() -> void:
	room = Node2D.new()
	room.name = "FerrunaSala03"
	room.set_script(load("res://scripts/ferruna_sala_03.gd"))
	var terrain = TileMapLayer.new()
	terrain.name = "Terreno"
	terrain.tile_set = TILESET
	own(terrain, room)
	for x in range(40):
		put(terrain, x, 9, 1)
		put(terrain, x, 10, 4)
		put(terrain, x, 11, 4)
	for x in range(12, 14):
		put(terrain, x, 8, 0 if x == 12 else 2)
		put(terrain, x, 9, 4)
	for x in range(18, 21): put(terrain, x, 7, 16 if x == 18 else 18 if x == 20 else 17)
	# Raíles decorativos, sin colisión ni reemplazo del terreno jugable.
	var rails = TileMapLayer.new()
	rails.name = "Rieles"
	rails.tile_set = TILESET
	rails.collision_enabled = false
	rails.position.y = -4
	own(rails, room)
	for x in range(40): put(rails, x, 9, 41)
	prop("LamparaEntrada", "lampara", Vector2(72, 120))
	prop("Caja", "caja", Vector2(240, 120))
	prop("LamparaDeposito", "lampara", Vector2(360, 120))
	prop("Cargamento", "cargamento", Vector2(520, 116))
	prop("SenalSalida", "senal", Vector2(592, 124))
	block("LimiteIzquierdo", Vector2(-8, 90))
	block("LimiteDerecho", Vector2(648, 90))
	var packed = PackedScene.new()
	var error = packed.pack(room)
	if error == OK: error = ResourceSaver.save(packed, "res://scenes/ferruna_sala_03.tscn")
	room.free()
	if error != OK: push_error("No se pudo guardar S3: %d" % error)
	else: print("S3 guardada: deposito ferroviario editable de 640px.")
	quit(0 if error == OK else 1)
