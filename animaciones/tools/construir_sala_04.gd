# Receta de S4: regenerar sobrescribe únicamente la escena de la arena.
extends SceneTree

const TILESET = preload("res://assets/ferruna_terreno/ferruna_16.tres")
var room: Node2D

func own(node: Node, parent: Node) -> void:
	parent.add_child(node)
	node.owner = room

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
	room.name = "FerrunaSala04"
	room.set_script(load("res://scripts/ferruna_sala_04.gd"))
	var terrain = TileMapLayer.new()
	terrain.name = "Terreno"
	terrain.tile_set = TILESET
	own(terrain, room)
	for x in range(20):
		terrain.set_cell(Vector2i(x, 9), 0, Vector2i(1, 0))
		terrain.set_cell(Vector2i(x, 10), 0, Vector2i(4, 0))
		terrain.set_cell(Vector2i(x, 11), 0, Vector2i(4, 0))
	var rails = TileMapLayer.new()
	rails.name = "Rieles"
	rails.tile_set = TILESET
	rails.collision_enabled = false
	rails.position.y = -4
	own(rails, room)
	for x in range(20): rails.set_cell(Vector2i(x, 9), 0, Vector2i(1, 5))
	block("LimiteIzquierdo", Vector2(-8, 90))
	block("LimiteDerecho", Vector2(328, 90))
	var packed = PackedScene.new()
	var error = packed.pack(room)
	if error == OK: error = ResourceSaver.save(packed, "res://scenes/ferruna_sala_04.tscn")
	room.free()
	if error != OK: push_error("No se pudo guardar S4: %d" % error)
	else: print("S4 guardada: arena editable de una pantalla.")
	quit(0 if error == OK else 1)
