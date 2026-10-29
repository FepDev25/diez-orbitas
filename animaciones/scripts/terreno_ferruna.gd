# Banco técnico de arte/colisiones; la sonda NO es el controlador de Nico.
extends Node2D

const TILESET = preload("res://assets/ferruna_terreno/ferruna_16.tres")
const NICO = preload("res://assets/nico_v2/nico_v2.tres")
const GUARD = preload("res://assets/guardia/guardia.tres")
const AUTOMATA = preload("res://assets/automata/automata.tres")
var terrain: TileMapLayer
var decor: TileMapLayer
var actors: Node2D
var probe: CharacterBody2D
var hud: Node2D
var overlay := false
var catalog := false
var depot := false
var held_left := false
var held_right := false
var jump_requested := false


func put(layer: TileMapLayer, cell: Vector2i, id: int) -> void:
	layer.set_cell(cell, 0, Vector2i(id % 8, id / 8))


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	terrain = TileMapLayer.new()
	terrain.name = "Terreno"
	terrain.tile_set = TILESET
	add_child(terrain)
	decor = TileMapLayer.new()
	decor.name = "Decoracion"
	decor.tile_set = TILESET
	decor.collision_enabled = false
	add_child(decor)
	actors = Node2D.new()
	actors.name = "Referencias"
	add_child(actors)
	actor("Nico", NICO, Vector2(96, 144), Vector2(-16, -48))
	actor("Guardia", GUARD, Vector2(232, 144), Vector2(-40, -48))
	actor("Automata", AUTOMATA, Vector2(280, 144), Vector2(-24, -39))
	var panel = Sprite2D.new()
	panel.texture = preload("res://assets/ferruna_objetos/ferruna_panel_inactivo.png")
	panel.centered = false
	panel.position = Vector2(192, 120)
	actors.add_child(panel)
	probe = CharacterBody2D.new()
	probe.name = "Sonda"
	probe.collision_layer = 2
	probe.collision_mask = 1
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(8, 12)
	probe.add_child(shape)
	var marker = Polygon2D.new()
	marker.polygon = PackedVector2Array([Vector2(-4, -6), Vector2(4, -6), Vector2(4, 6), Vector2(-4, 6)])
	marker.color = Color("47d4be")
	probe.add_child(marker)
	add_child(probe)
	hud = Node2D.new()
	hud.name = "HUD"
	hud.z_index = 10
	hud.draw.connect(_draw_hud)
	add_child(hud)
	terrain.collision_visibility_mode = TileMapLayer.DEBUG_VISIBILITY_MODE_FORCE_HIDE
	build_sample()
	reset_probe()


func actor(label: String, frames: SpriteFrames, pos: Vector2, anchor: Vector2) -> void:
	var sprite = AnimatedSprite2D.new()
	sprite.name = label
	sprite.sprite_frames = frames
	sprite.centered = false
	sprite.offset = anchor
	sprite.position = pos
	sprite.play("idle")
	actors.add_child(sprite)


func build_sample() -> void:
	terrain.clear()
	decor.clear()
	for child in decor.get_children():
		decor.remove_child(child)
		child.queue_free()
	for x in range(20):
		put(terrain, Vector2i(x, 9), 1)
		put(terrain, Vector2i(x, 10), 4 if x % 2 == 0 else 9)
		put(terrain, Vector2i(x, 11), 10)
		if depot: detail(41, Vector2(x * 16, 140))
	# Pared decorativa y soporte no bloquean el paso de la sonda.
	for y in range(3):
		for x in range(3): put(decor, Vector2i(16 + x, 6 + y), 24 + y * 3 + x)
	for x in range(8, 13): put(terrain, Vector2i(x, 6), 16 if x == 8 else 18 if x == 12 else 17)
	# Las vigas empiezan justo bajo la cubierta de 8px, no 16px más abajo.
	for x in [8, 12]:
		for y in range(3):
			detail(33, Vector2(x * 16, 104 + y * 16), mini(16, 40 - y * 16))
	for y in range(2, 9):
		put(decor, Vector2i(1, y), 51)
		put(decor, Vector2i(3, y), 52)
		if y < 7: put(decor, Vector2i(2, y), 55)
	for x in range(3): put(terrain, Vector2i(1 + x, 7), 48 + x)
	put(decor, Vector2i(2, 2), 60)
	terrain.update_internals()
	decor.update_internals()
	queue_redraw()


func detail(id: int, pos: Vector2, height: int = 16) -> void:
	var sprite = Sprite2D.new()
	sprite.texture = TILESET.get_source(0).texture
	sprite.region_enabled = true
	sprite.region_rect = Rect2((id % 8) * 16, (id / 8) * 16, 16, height)
	sprite.centered = false
	sprite.position = pos
	decor.add_child(sprite)


func reset_probe() -> void:
	probe.position = Vector2(108, 64)
	probe.velocity = Vector2.ZERO
	held_left = false
	held_right = false
	jump_requested = false


func _physics_process(delta: float) -> void:
	if catalog: return
	probe.velocity.x = (float(held_right) - float(held_left)) * 80.0
	probe.velocity.y += 420.0 * delta
	if jump_requested and probe.is_on_floor(): probe.velocity.y = -180.0
	jump_requested = false
	probe.move_and_slide()
	if probe.position.y > 200 or probe.position.x < -8 or probe.position.x > 328: reset_probe()
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo: return
	if event.keycode == KEY_LEFT: held_left = event.pressed
	if event.keycode == KEY_RIGHT: held_right = event.pressed
	if not event.pressed: return
	match event.keycode:
		KEY_SPACE: jump_requested = true
		KEY_R: reset_probe()
		KEY_C: overlay = not overlay
		KEY_TAB:
			catalog = not catalog
			terrain.visible = not catalog
			decor.visible = not catalog
			actors.visible = not catalog
			probe.visible = not catalog
			held_left = false
			held_right = false
		KEY_D:
			depot = not depot
			build_sample()
		KEY_G:
			get_viewport().set_input_as_handled()
			get_tree().change_scene_to_file("res://scenes/galeria.tscn")
			return
	terrain.collision_visibility_mode = TileMapLayer.DEBUG_VISIBILITY_MODE_FORCE_SHOW if overlay and not catalog else TileMapLayer.DEBUG_VISIBILITY_MODE_FORCE_HIDE
	queue_redraw()
	get_viewport().set_input_as_handled()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 320, 180), Color("202729"))
	if hud: hud.queue_redraw()


func _draw_hud() -> void:
	var font = ThemeDB.fallback_font
	hud.draw_rect(Rect2(0, 164, 320, 16), Color("171e20"))
	hud.draw_string(font, Vector2(4, 10), "FERRUNA 16x16 | " + ("64 tiles" if catalog else "Prueba tecnica, no gameplay"), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d5a353"))
	if catalog:
		var texture = TILESET.get_source(0).texture
		for id in range(64):
			var pos = Vector2(16 + (id % 16) * 18, 30 + (id / 16) * 30)
			hud.draw_texture_rect_region(texture, Rect2(pos, Vector2(16, 16)), Rect2((id % 8) * 16, (id / 8) * 16, 16, 16))
			hud.draw_string(font, pos + Vector2(1, 24), "%02d" % id, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color("aeb3a1"))
	else:
		hud.draw_string(font, Vector2(4, 22), "SONDA: flechas / ESP salto / R reinicio", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("aeb3a1"))
	hud.draw_string(font, Vector2(4, 176), "TAB catalogo | C colisiones | D mina/rail | G galeria", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d6c39a"))
