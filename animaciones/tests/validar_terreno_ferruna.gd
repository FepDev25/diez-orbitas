extends SceneTree

var failures: Array[String] = []
var checks := 0
const SET = preload("res://assets/ferruna_terreno/ferruna_16.tres")


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		push_error(message)


func ray(layer: TileMapLayer, x: float, y: float, end_y: float) -> Dictionary:
	var query = PhysicsRayQueryParameters2D.create(Vector2(x, y), Vector2(x, end_y), 1)
	return layer.get_world_2d().direct_space_state.intersect_ray(query)


func settle() -> void:
	await physics_frame
	await physics_frame
	await process_frame


func key(code: int) -> void:
	for pressed in [true, false]:
		var event = InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame


func run() -> void:
	check(SET.tile_size == Vector2i(16, 16), "Rejilla 16x16")
	check(SET.get_physics_layers_count() == 1, "Una capa física")
	var source = SET.get_source(0) as TileSetAtlasSource
	check(source.texture.get_size() == Vector2(128, 128), "Atlas nativo sin reescalar")
	check(source.get_tiles_count() == 64, "64 celdas disponibles")
	var host = Node2D.new()
	root.add_child(host)
	var layer = TileMapLayer.new()
	layer.tile_set = SET
	host.add_child(layer)
	for id in range(64):
		var coords = Vector2i(id % 8, id / 8)
		check(source.has_tile(coords), "Existe celda %d" % id)
		layer.set_cell(Vector2i(id * 3, 0), 0, coords)
		var data = source.get_tile_data(coords, 0)
		var solid = id < 20 or id in [48, 49, 50, 56, 57, 58]
		check(data.get_collision_polygons_count(0) == (1 if solid else 0), "Clasificación física %d" % id)
		if solid:
			var expected_h = 8 if id in [16, 17, 18, 19] else 10 if id in [48, 49, 50] else 16
			var points = data.get_collision_polygon_points(0, 0)
			check(points == PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, expected_h - 8), Vector2(-8, expected_h - 8)]), "Polígono sin margen transparente %d" % id)
	layer.update_internals()
	await settle()
	for id in range(64):
		var solid = id < 20 or id in [48, 49, 50, 56, 57, 58]
		var hit = ray(layer, id * 48 + 8, -16, 32)
		check(not hit.is_empty() if solid else hit.is_empty(), "Raycast físico celda %d" % id)
		if solid and not hit.is_empty(): check(is_equal_approx(hit.position.y, 0), "Superficie visible y física %d" % id)
	# Cadena de pasarelas: sin huecos en cada píxel y sin colisión en el alfa inferior.
	layer.clear()
	for x in range(8): layer.set_cell(Vector2i(x, 4), 0, Vector2i(0 if x == 0 else 2 if x == 7 else 1, 2))
	layer.update_internals()
	await settle()
	for x in range(1, 128):
		var hit = ray(layer, x + 0.25, 48, 96)
		check(not hit.is_empty() and is_equal_approx(hit.position.y, 64), "Empalme pasarela x=%d" % x)
	check(ray(layer, 40, 73, 95).is_empty(), "Mitad transparente de cubierta sin colisión")
	# Cuerpo real: cae sobre la cubierta, recorre juntas y choca con su parte inferior.
	var body = CharacterBody2D.new()
	body.collision_layer = 2
	body.collision_mask = 1
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(8, 12)
	body.add_child(shape)
	host.add_child(body)
	body.position = Vector2(12, 32)
	await settle()
	var contact = body.move_and_collide(Vector2(0, 80))
	check(contact != null and absf(body.position.y - 58) < 0.1, "Cuerpo cae y apoya pies en y64")
	for x in range(95):
		body.velocity = Vector2(60, 20)
		body.move_and_slide()
		await physics_frame
	check(body.position.x > 90 and absf(body.position.y - 58) < 0.1, "Cruza siete juntas sin atascarse ni caer")
	body.position = Vector2(40, 100)
	contact = body.move_and_collide(Vector2(0, -50))
	# El solver separa el cuerpo 0,125px del techo; el polígono exacto se comprueba arriba.
	check(contact != null and absf(body.position.y - 78) < 0.2, "Parte inferior real en y72, no y80: centro %s, contacto %s" % [body.position, contact != null])
	host.queue_free()
	await process_frame
	# Escena y controles reales; las referencias no deben convertirse en cuerpos jugables.
	check(change_scene_to_file("res://scenes/terreno_ferruna.tscn") == OK, "Carga escena técnica")
	await scene_changed
	var scene = current_scene
	await settle()
	check(scene.terrain.tile_set == SET, "Escena usa el recurso canónico")
	check(not scene.decor.collision_enabled, "Decoración no bloquea")
	for name in ["Nico", "Guardia", "Automata"]:
		check(scene.actors.get_node(name).scale == Vector2.ONE, "Escala original " + name)
	check(scene.actors.get_node("Nico").offset == Vector2(-16, -48), "Anclaje Nico")
	check(scene.actors.get_node("Guardia").offset == Vector2(-40, -48), "Anclaje guardia")
	check(scene.actors.get_node("Automata").offset == Vector2(-24, -39), "Anclaje autómata")
	for i in range(60): await physics_frame
	check(absf(scene.probe.position.y - 138) < 0.1, "Sonda apoya en suelo y144")
	await key(KEY_C)
	check(scene.overlay, "C alterna colisiones")
	await key(KEY_TAB)
	check(scene.catalog and not scene.terrain.visible, "TAB muestra catálogo sin terreno encima")
	await key(KEY_TAB)
	check(not scene.catalog and scene.terrain.visible, "TAB vuelve a composición")
	await key(KEY_D)
	check(scene.depot and scene.decor.get_child_count() == 26, "D muestra raíles sin duplicar vigas")
	await key(KEY_D)
	check(not scene.depot and scene.decor.get_child_count() == 6, "D restaura mina sin filtrar nodos")
	await key(KEY_R)
	check(scene.probe.position.y < 70, "R reinicia sonda")
	await key(KEY_G)
	check(current_scene.scene_file_path == "res://scenes/galeria.tscn", "G regresa a galería")
	await key(KEY_T)
	check(current_scene.scene_file_path == "res://scenes/terreno_ferruna.tscn", "T abre terreno desde galería")
	print("Terreno Ferruna: %d comprobaciones, %d fallos." % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
