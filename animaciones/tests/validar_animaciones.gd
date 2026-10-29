extends SceneTree

var failures: Array[String] = []
const EXPECTED = {
	"idle": [4, 6.0, true], "walk": [8, 10.0, true], "run": [8, 14.0, true],
	"jump": [4, 8.0, false], "attack": [5, 12.0, false],
	"dodge": [6, 12.0, false], "hurt": [2, 10.0, false],
}
const GUARD_EXPECTED = {
	"idle": [4, 6.0, true], "walk": [8, 8.0, true],
	"anticipation": [3, 8.0, false], "attack": [4, 12.0, false],
	"recovery": [3, 10.0, false], "hurt": [2, 10.0, false], "defeat": [5, 8.0, false],
}
const AUTOMATA_EXPECTED = {
	"idle": [4, 6.0, true], "move": [4, 10.0, true],
	"anticipation": [3, 8.0, false], "attack": [5, 12.0, false],
	"recovery": [3, 10.0, false], "hurt": [2, 10.0, false], "deactivate": [5, 8.0, false],
}
const BRAKK_EXPECTED = {
	"idle": [4, 6.0, true], "talk": [4, 6.0, true], "capture": [4, 6.0, false],
}
const DRILL_EXPECTED = {
	"idle": [4, 6.0, true], "running": [4, 8.0, true],
	"anticipation": [4, 8.0, false], "charge": [4, 12.0, false],
	"recovery": [4, 8.0, false], "exposed": [4, 6.0, true], "deactivate": [5, 6.0, false],
}
const NPC_EXPECTED = {"idle": [4, 6.0, true], "gesture": [5, 8.0, false]}
const NPC_ACTORS = ["dorna", "mara", "bixo", "ena", "veyr_rusk"]
const CUOTA_EXPECTED = {"cruise": [4, 8.0, true], "boost": [6, 10.0, false]}
const OBJECT_PAGES = [
	["nucleo", "cargamento", "caja"],
	["compuerta_inactivo", "compuerta_activo"],
	["panel_inactivo", "panel_activo", "acceso_inactivo", "acceso_activo"],
	["ascensor", "lampara", "senal", "indicador"],
	["tuberia", "tuberia_codo", "tuberia_t", "tuberia", "tuberia_t", "tuberia", "tuberia_codo"],
]
const OBJECT_SIZE = {
	"nucleo": Vector2(16, 24), "cargamento": Vector2(48, 28), "caja": Vector2(24, 24),
	"compuerta_inactivo": Vector2(48, 64), "compuerta_activo": Vector2(48, 64),
	"panel_inactivo": Vector2(16, 24), "panel_activo": Vector2(16, 24),
	"acceso_inactivo": Vector2(16, 24), "acceso_activo": Vector2(16, 24),
	"ascensor": Vector2(64, 20), "lampara": Vector2(16, 24), "senal": Vector2(16, 20),
	"indicador": Vector2(12, 12), "tuberia": Vector2(48, 16),
	"tuberia_codo": Vector2(16, 16), "tuberia_t": Vector2(16, 16),
}
const PAGES = [
	["idle", "walk"], ["run", "jump"], ["attack", "dodge"], ["hurt"],
	["idle", "walk"], ["anticipation", "attack"], ["recovery", "hurt"], ["defeat"],
	["idle", "move"], ["anticipation", "attack"], ["recovery", "hurt"], ["deactivate"],
	["idle", "talk"], ["capture"], ["idle"], ["running"], ["anticipation"],
	["charge"], ["recovery"], ["exposed"], ["deactivate"],
	["idle", "gesture"], ["idle", "gesture"], ["idle", "gesture"],
	["idle", "gesture"], ["idle", "gesture"],
	["cruise", "boost"],
	[], [], [], [], [],
]


func _initialize() -> void:
	_run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)


func key(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventKey.new()
	event.keycode = code
	event.pressed = false
	Input.parse_input_event(event)
	await process_frame


func load_scene(path: String) -> void:
	var error := change_scene_to_file("res://scenes/%s.tscn" % path)
	check(error == OK, "No carga escena: " + path)
	if error == OK:
		await scene_changed


func inspect(label: String, names: Array, actor: String = "nico") -> void:
	var sprites := current_scene.find_children("*", "AnimatedSprite2D", true, false)
	check(sprites.size() == names.size(), "Número de sprites: " + label)
	var expected: Dictionary = EXPECTED
	var size := Vector2(32, 48)
	var anchor := Vector2(-16, -48)
	var resource := "res://assets/nico_v2/nico_v2.tres"
	if actor == "guardia":
		expected = GUARD_EXPECTED
		size = Vector2(80, 48)
		anchor = Vector2(-40, -48)
		resource = "res://assets/guardia/guardia.tres"
	elif actor == "automata":
		expected = AUTOMATA_EXPECTED
		size = Vector2(48, 40)
		anchor = Vector2(-24, -39)
		resource = "res://assets/automata/automata.tres"
	elif actor == "brakk":
		expected = BRAKK_EXPECTED
		size = Vector2(28, 32)
		anchor = Vector2(-14, -32)
		resource = "res://assets/brakk/brakk.tres"
	elif actor == "perforadora":
		expected = DRILL_EXPECTED
		size = Vector2(96, 64)
		anchor = Vector2(-48, -63)
		resource = "res://assets/perforadora/perforadora.tres"
	elif actor in NPC_ACTORS:
		expected = NPC_EXPECTED
		size = Vector2(28, 32) if actor == "dorna" else (Vector2(32, 40) if actor == "bixo" else Vector2(32, 48))
		anchor = Vector2(-size.x / 2, -size.y)
		resource = "res://assets/%s/%s.tres" % [actor, actor]
	elif actor == "cuota37":
		expected = CUOTA_EXPECTED
		size = Vector2(64, 32)
		anchor = Vector2(-40, -16)
		resource = "res://assets/cuota37/cuota37.tres"
	var samples: Array[Dictionary] = []
	for i in range(sprites.size()):
		var sprite := sprites[i] as AnimatedSprite2D
		var name := String(sprite.animation)
		check(name == names[i], "Animación equivocada: " + label)
		var spec: Array = expected[name]
		var count: int = spec[0]
		var fps: float = spec[1]
		var loop: bool = spec[2]
		check(sprite.is_playing(), "No reproduce: " + label)
		check(sprite.offset == anchor and not sprite.centered, "Anclaje: " + label)
		if actor == "cuota37":
			check(sprite.position == Vector2(160, 104), "Centro de nave: " + label)
			check(not sprite.get_parent().mostrar_suelo, "Suelo en vista espacial: " + label)
		check(sprite.sprite_frames.resource_path == resource, "Recurso/personaje: " + label)
		check(sprite.sprite_frames.get_frame_count(name) == count, "Frames: " + label)
		check(sprite.sprite_frames.get_animation_speed(name) == fps, "FPS: " + label)
		var expected_loop := SpriteFrames.LOOP_LINEAR if loop else SpriteFrames.LOOP_NONE
		check(sprite.sprite_frames.get_animation_loop_mode(name) == expected_loop, "Modo de bucle: " + label)
		for frame in range(count):
			var texture := sprite.sprite_frames.get_frame_texture(name, frame) as AtlasTexture
			check(texture != null and texture.get_size() == size, "Tamaño de frame: " + label)
			check(texture.region == Rect2(frame * size.x, 0, size.x, size.y), "Región atlas: " + label)
		var sample := {"seen": {}, "loops": 0, "finishes": 0, "changes": 0}
		sample.seen[sprite.frame] = true
		sprite.frame_changed.connect(func():
			sample.seen[sprite.frame] = true
			sample.changes += 1
		)
		sprite.animation_looped.connect(func(): sample.loops += 1)
		sprite.animation_finished.connect(func(): sample.finishes += 1)
		samples.append(sample)
	await create_timer(1.1).timeout
	for i in range(sprites.size()):
		var sprite := sprites[i] as AnimatedSprite2D
		var spec: Array = expected[String(sprite.animation)]
		check(samples[i].seen.size() == spec[0], "No recorre todos los frames: " + label)
		check(samples[i].loops > 0 if spec[2] else samples[i].finishes > 0, "No completa ciclo/acción: " + label)
	var positions: Array[Vector2] = []
	for sprite in sprites:
		positions.append(sprite.global_position)
	await key(KEY_Z)
	for i in range(sprites.size()):
		check(sprites[i].scale == (Vector2(2, 2) if actor == "perforadora" else Vector2.ONE), "Alternar escala: " + label)
		check(sprites[i].global_position == positions[i], "Anclaje desplazado al escalar: " + label)
	await key(KEY_Z)
	await key(KEY_SPACE)
	var paused: Array = []
	for i in range(sprites.size()):
		paused.append([sprites[i].frame, sprites[i].frame_progress, samples[i].changes])
	await create_timer(0.45).timeout
	for i in range(sprites.size()):
		check(sprites[i].scale == (Vector2.ONE if actor == "perforadora" else Vector2(2, 2)), "Escala inicial: " + label)
		check(sprites[i].frame == paused[i][0], "Frame en pausa: " + label)
		check(is_equal_approx(sprites[i].frame_progress, paused[i][1]), "Progreso en pausa: " + label)
		check(samples[i].changes == paused[i][2], "Repetición avanzó en pausa: " + label)
	await key(KEY_R)
	for sprite in sprites:
		check(sprite.frame == 0 and not sprite.is_playing(), "Repetir estando en pausa: " + label)
	var changes: Array[int] = []
	for sample in samples:
		changes.append(sample.changes)
	await key(KEY_SPACE)
	await create_timer(0.65).timeout
	for i in range(sprites.size()):
		check(samples[i].changes > changes[i], "No reanuda: " + label)
	print("Validado: ", label)


func inspect_objects(label: String, index: int) -> void:
	var sprites := current_scene.find_children("*", "Sprite2D", true, false)
	var expected: Array = OBJECT_PAGES[index]
	check(sprites.size() == expected.size(), "Número de objetos: " + label)
	for i in range(mini(sprites.size(), expected.size())):
		var sprite := sprites[i] as Sprite2D
		var object_name: String = expected[i]
		var path := "res://assets/ferruna_objetos/ferruna_%s.png" % object_name
		check(sprite.texture != null, "Textura ausente: " + label)
		if sprite.texture == null:
			continue
		check(sprite.texture.resource_path == path, "Textura incorrecta: " + label)
		check(sprite.texture.get_size() == OBJECT_SIZE[object_name], "Dimensión del PNG: " + label)
		check(not sprite.centered, "Alineación del visor: " + label)
	check(current_scene.find_children("*", "CollisionObject2D", true, false).is_empty(), "No debe haber colisiones: " + label)
	print("Validado: ", label)


func _run() -> void:
	await load_scene("galeria")
	for page in range(PAGES.size()):
		if page > 0:
			await key(KEY_RIGHT)
		check(current_scene.page == page, "Página de galería equivocada")
		if page >= 27:
			inspect_objects("galeria/objetos_%d" % (page - 26), page - 27)
			continue
		var actor := "nico"
		if page >= 26:
			actor = "cuota37"
		elif page >= 21:
			actor = NPC_ACTORS[page - 21]
		elif page >= 14:
			actor = "perforadora"
		elif page >= 12:
			actor = "brakk"
		elif page >= 8:
			actor = "automata"
		elif page >= 4:
			actor = "guardia"
		await inspect("galeria/%d" % page, PAGES[page], actor)
	await key(KEY_RIGHT)
	check(current_scene.page == 0, "La galería no vuelve al principio")
	await key(KEY_LEFT)
	check(current_scene.page == PAGES.size() - 1, "La galería no retrocede al final")
	for name in EXPECTED:
		await load_scene("nico_" + name)
		await inspect("nico_" + name, [name])
	for name in GUARD_EXPECTED:
		await load_scene("guardia_" + name)
		await inspect("guardia_" + name, [name], "guardia")
	for name in AUTOMATA_EXPECTED:
		await load_scene("automata_" + name)
		await inspect("automata_" + name, [name], "automata")
	for name in BRAKK_EXPECTED:
		await load_scene("brakk_" + name)
		await inspect("brakk_" + name, [name], "brakk")
	for name in DRILL_EXPECTED:
		await load_scene("perforadora_" + name)
		await inspect("perforadora_" + name, [name], "perforadora")
	for actor in NPC_ACTORS:
		for name in NPC_EXPECTED:
			await load_scene(actor + "_" + name)
			await inspect(actor + "_" + name, [name], actor)
	for name in CUOTA_EXPECTED:
		await load_scene("cuota37_" + name)
		await inspect("cuota37_" + name, [name], "cuota37")
	for index in range(OBJECT_PAGES.size()):
		await load_scene("objetos_ferruna_%d" % (index + 1))
		inspect_objects("objetos_ferruna_%d" % (index + 1), index)
	if failures.is_empty():
		print("PASS: 43 animaciones, 188 frames, 16 diseños de objetos y 32 páginas de revisión.")
	quit(0 if failures.is_empty() else 1)
