extends SceneTree

var failures: Array[String] = []
var checks := 0


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		push_error(message)


func key(code: int) -> void:
	for pressed in [true, false]:
		var event = InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame


func run() -> void:
	check(change_scene_to_file("res://scenes/terreno_ferruna.tscn") == OK, "Escena compartida")
	await scene_changed
	var scene = current_scene
	var bg = scene.background
	check(bg.planes.size() == 5, "Cinco planos")
	check(bg.find_children("*", "CollisionObject2D", true, false).is_empty(), "Fondos sin física")
	check(bg.planes[4].z_index > scene.terrain.z_index and bg.planes[4].z_index < scene.hud.z_index, "Marco entre terreno y HUD")
	var terrain_cells = scene.terrain.get_used_cells()
	var collision_resource = scene.terrain.tile_set
	for depot in [false, true]:
		bg.set_variant(depot)
		var variant = "industrial" if depot else "mineral"
		check(bg.factors() == [0.0, 0.125, 0.25, 0.25 if depot else 0.125, 0.5], "Factores y anclaje luces " + variant)
		for index in range(5):
			var plane = bg.planes[index]
			var sprite = plane.get_node("Imagen")
			check(plane is Parallax2D and plane.repeat_size == Vector2(640, 0), "Repetición nativa " + variant)
			check(plane.repeat_times == 2 and plane.ignore_camera_scroll, "Cobertura sin cámara jugable")
			check(sprite.texture.get_size() == Vector2(640, 180) and sprite.scale == Vector2.ONE, "Píxel nativo " + variant)
			check(variant in sprite.texture.resource_path, "Textura de variante correcta")
			if index < 4: check(plane.z_index < scene.terrain.z_index, "Fondo detrás del terreno")
			var image = sprite.texture.get_image()
			for y in range(180):
				check(image.get_pixel(0, y) == image.get_pixel(639, y), "Empalme " + variant)
			if index == 4:
				for y in range(24, 168):
					for x in range(640):
						if image.get_pixel(x, y).a != 0:
							check(false, "Marco invade franja jugable")
				check(true, "Marco libre en y24..167")
		# Cruce de la unión y vuelta completa común de todas las velocidades.
		for offset in [-5120.0, -8.0, 0.0, 8.0, 96.0, 2552.0, 5112.0, 5120.0, 10240.0]:
			bg.apply_offset(offset)
			await process_frame
			for index in range(5):
				var plane = bg.planes[index]
				var expected = -posmod(roundi(offset * bg.factors()[index]), 640)
				check(plane.scroll_offset == Vector2(expected, 0), "Offset entero y periódico")
				check(is_zero_approx(fposmod(plane.position.x - expected, 640.0)), "Parallax2D aplica el offset real")
			check(bg.planes[3].position == bg.planes[2 if depot else 1].position, "Luz no se separa de su soporte")
	bg.set_variant(false)
	bg.apply_offset(0)
	# Revisión de todas las acciones disponibles, sin sustituir el controlador de juego.
	for pose in range(7):
		check(scene.pose == pose, "Índice de pose")
		for index in range(3):
			var sprite = scene.actors.get_node(["Nico", "Guardia", "Automata"][index])
			check(sprite.animation == scene.POSES[index][pose], "Acción correcta para contraste")
			for frame in range(sprite.sprite_frames.get_frame_count(sprite.animation)):
				sprite.set_frame_and_progress(frame, 0)
				check(sprite.scale == Vector2.ONE, "Frame conserva escala")
		await key(KEY_N)
	await key(KEY_D)
	check(scene.depot and bg.depot, "D carga B y raíles")
	check(scene.terrain.get_used_cells() == terrain_cells and scene.terrain.tile_set == collision_resource, "Cambio de fondo conserva terreno y recurso físico")
	await key(KEY_F)
	check(not bg.frame_enabled and not bg.planes[4].visible, "F oculta marco")
	await key(KEY_F)
	check(bg.frame_enabled and bg.planes[4].visible, "F restaura marco")
	await key(KEY_B)
	check(not scene.background_enabled and not bg.visible, "B restaura fondo neutro")
	await key(KEY_B)
	check(bg.visible, "B restaura fondo aprobado")
	await key(KEY_P)
	var previous = scene.motion_phase
	await create_timer(0.15).timeout
	check(scene.motion_enabled and scene.motion_phase != previous, "P activa movimiento real")
	await key(KEY_P)
	previous = scene.motion_phase
	await create_timer(0.1).timeout
	check(not scene.motion_enabled and scene.motion_phase == previous, "P congela sin reiniciar")
	await key(KEY_TAB)
	check(scene.catalog and not bg.visible, "Catálogo sin fondos encima")
	await key(KEY_TAB)
	check(bg.visible, "Salida de catálogo recupera fondo")
	await key(KEY_R)
	check(bg.view_offset == 0 and scene.motion_phase == 0, "R reinicia encuadre")
	print("Fondos Ferruna: %d comprobaciones, %d fallos." % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
