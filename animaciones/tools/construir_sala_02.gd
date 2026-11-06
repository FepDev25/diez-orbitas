# Generador inicial de S2. Regenerar sobrescribe la escena; revisar cambios manuales antes.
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

func block(name: String, pos: Vector2, size: Vector2) -> void:
	var body = StaticBody2D.new()
	body.name = name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 2
	own(body, room)
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size
	own(shape, body)

func _initialize() -> void:
	room = Node2D.new()
	room.name = "FerrunaSala02"
	room.set_script(load("res://scripts/ferruna_sala_02.gd"))
	var terrain = TileMapLayer.new()
	terrain.name = "Terreno"
	terrain.tile_set = TILESET
	own(terrain, room)
	# Dos rellanos y hueco de 64px para la plataforma móvil.
	for x in range(20):
		if x < 8 or x >= 12:
			put(terrain, x, 20, 2 if x == 7 else 0 if x == 12 else 1)
			put(terrain, x, 21, 4)
		if x >= 12:
			put(terrain, x, 9, 0 if x == 12 else 1)
			put(terrain, x, 10, 4)
	# Guías detrás de la cabina, decorativas y sin colisiones.
	for x in [128, 184]:
		var rail = Line2D.new()
		rail.name = "Guia%d" % x
		rail.points = PackedVector2Array([Vector2(x, 96), Vector2(x, 320)])
		rail.width = 2
		rail.default_color = Color("73583b")
		rail.z_index = -1
		own(rail, room)
	var lift = AnimatableBody2D.new()
	lift.name = "Ascensor"
	lift.position = Vector2(128, 320)
	lift.collision_layer = 1
	lift.collision_mask = 2
	lift.set_script(load("res://scripts/ferruna_ascensor.gd"))
	own(lift, room)
	var collision = CollisionShape2D.new()
	collision.name = "Colision"
	collision.position = Vector2(32, 5)
	collision.shape = RectangleShape2D.new()
	collision.shape.size = Vector2(64, 10)
	own(collision, lift)
	var image = Sprite2D.new()
	image.name = "Imagen"
	image.texture = load("res://assets/ferruna_objetos/ferruna_ascensor.png")
	image.centered = false
	own(image, lift)
	prop("PanelInferior", "panel_inactivo", Vector2(104, 296))
	prop("PanelSuperior", "panel_inactivo", Vector2(200, 120))
	prop("LamparaInferior", "lampara", Vector2(40, 296))
	prop("LamparaSuperior", "lampara", Vector2(264, 120))
	block("LimiteIzquierdo", Vector2(-8, 176), Vector2(16, 352))
	block("LimiteDerecho", Vector2(328, 176), Vector2(16, 352))
	var packed = PackedScene.new()
	var error = packed.pack(room)
	if error == OK: error = ResourceSaver.save(packed, "res://scenes/ferruna_sala_02.tscn")
	room.free()
	if error != OK: push_error("No se pudo guardar S2: %d" % error)
	else: print("S2 guardada: rellanos editables y ascensor 64px.")
	quit(0 if error == OK else 1)
