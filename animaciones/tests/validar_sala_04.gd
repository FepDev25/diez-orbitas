extends SceneTree

var failures: Array[String] = []
var checks := 0
var room: Node2D
const FIGHT = preload("res://tests/ayudante_jefe.gd")

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		push_error(message)

func key(code: int, pressed: bool) -> void:
	code = preload("res://tests/controles_prueba.gd").actual(code)
	var event = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	await process_frame

func tap(code: int) -> void:
	await key(code, true)
	await key(code, false)

func frames(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func wait_state(target: String, limit: int = 500) -> bool:
	for i in range(limit):
		if room.boss.state == target: return true
		await frames(1)
	check(false, "No alcanza estado %s: %s" % [target, room.boss.state])
	return false

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/ferruna_sala_04.tscn")
	await scene_changed
	room = current_scene
	await frames(5)
	check(room.get_node("Terreno") is TileMapLayer and room.background.depot, "Arena editable con fondo industrial")
	check(room.player.is_on_floor() and room.boss.sprite.offset == Vector2(-48, -63), "Entrada y anclaje aprobado")
	check(room.boss.health == 5 and room.boss.state == "idle", "Jefe inicial")
	await tap(KEY_K)
	check(room.boss.health == 5, "Disparo protegido no causa daño")
	await wait_state("anticipation")
	check(room.boss.attack_kind == "charge" and room.boss.facing == -1, "Primera embestida anunciada hacia Nico")
	var start = room.boss.position.x
	await wait_state("charge")
	await frames(15)
	check(room.boss.position.x < start and room.boss.position.x >= room.boss.MIN_X, "Embestida desplaza la perforadora dentro de límites")
	await wait_state("exposed")
	var x: float = room.boss.position.x
	check(not room.boss.receive_shot(Vector2(x - 50, 119), 1), "Núcleo no recibe disparos desde delante")
	check(not room.boss.receive_shot(Vector2(x + 60, 100), -1), "Disparo fuera de altura falla")
	check(not room.boss.receive_shot(Vector2(x + 60, 119), 1), "Disparo en dirección opuesta falla")
	check(not room.boss.receive_shot(Vector2(x + 200, 119), -1), "Disparo fuera de alcance falla")
	check(room.boss.receive_shot(Vector2(x + 60, 119), -1) and room.boss.health == 4, "Impacto desde atrás daña el núcleo expuesto")
	check(room.boss.receive_shot(Vector2(x + 60, 119), -1) and room.boss.health == 3, "Segundo impacto cabe en ventana")
	check(not room.boss.receive_shot(Vector2(x + 60, 119), -1) and room.boss.health == 3, "Blindaje bloquea tercer impacto hasta próximo ciclo")
	await wait_state("anticipation")
	check(room.boss.attack_kind == "drill", "Segundo patrón anunciado: taladro frontal")
	# Posición preparada para comprobar daño y ventana; no es partida completa.
	room.player.position = Vector2(room.boss.position.x - 40, 144)
	room.boss.facing = -1
	room.player.invulnerable = 0
	var before: int = room.player.health
	await wait_state("drill")
	await frames(25)
	check(room.player.health == before - 1, "Taladro frontal causa un único daño")
	await frames(15)
	check(room.player.health == before - 1, "No repite daño en la misma acción")
	await tap(KEY_R)
	await frames(4)
	check(room.boss.health == 5 and room.player.health == 3 and room.boss.state == "idle", "R reinicia combate")
	# Acercamiento en suelo: el cuerpo bloquea sin usar el margen del atlas.
	room.boss.timer = 10.0
	room.player.position = Vector2(150, 144)
	await key(KEY_D, true)
	await frames(45)
	await key(KEY_D, false)
	check(room.player.position.x < room.boss.position.x - 29, "Chasis impide atravesar caminando")
	await tap(KEY_R)
	await frames(4)
	# Combate completo con teclado: esperar la embestida, rodear y disparar.
	var fighter = FIGHT.new(self, room)
	await fighter.fight()
	check(room.boss.health == 0 and room.boss.state == "deactivate", "Partida con teclado desactiva al jefe desde atrás: vida %s estado %s Nico %s jefe %s orientación %s" % [room.boss.health, room.boss.state, room.player.position, room.boss.position, room.player.sprite.flip_h])
	check(room.player.health > 0 and room.player.active, "Nico sobrevive al combate completo")
	await frames(50)
	check(room.boss.sprite.frame == 4 and not room.boss.sprite.is_playing(), "Desactivación visual termina y permanece")
	check(current_scene == room and not room.transitioning, "Victoria de prueba no completa contrato ni captura")
	await tap(KEY_R)
	await frames(4)
	check(room.boss.health == 5 and room.player.health == 3, "R permite reintento tras victoria")
	# Contacto de embestida y derrota probados con colocación controlada.
	room.player.position = Vector2(160, 144)
	room.boss.position = Vector2(190, 144)
	room.boss.facing = -1
	room.boss.set_state("charge")
	await frames(3)
	check(room.player.health == 2 and room.boss.attack_hit, "Embestida golpea al jugador en su trayectoria")
	await frames(10)
	check(room.player.health == 2, "Una embestida no aplica daño repetido")
	room.player.invulnerable = 0
	room.player.receive_hit()
	room.player.invulnerable = 0
	room.player.receive_hit()
	await frames(2)
	check(room.player.health == 0 and not room.player.active, "Derrota de Nico detiene controles")
	await tap(KEY_R)
	await frames(4)
	check(room.boss.health == 5 and room.player.health == 3 and room.player.active, "R permite reintento tras derrota")
	# Transiciones con posiciones de inspección; la ruta S3 tiene test separado.
	room.player.health = 2
	room.boss.health = 2
	room.carried_state = {"automata_health": 0, "automata_position": Vector2(440, 144)}
	room.player.position.x = 16
	await key(KEY_A, true)
	for i in range(100):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_03.tscn": break
		await frames(1)
	await key(KEY_A, false)
	check(is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_03.tscn", "Salida izquierda vuelve a S3")
	var s3 = current_scene
	await frames(3)
	check(s3.player.health == 2 and s3.automata.health == 0 and s3.player.position.x > 590, "Regreso conserva salud y autómata")
	await key(KEY_D, true)
	for i in range(100):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_04.tscn": break
		await frames(1)
	await key(KEY_D, false)
	check(is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_04.tscn", "Salida del depósito conecta con S4")
	await frames(3)
	room = current_scene
	check(room.player.health == 2 and room.boss.health == 2, "Estado parcial del jefe y salud sobreviven transición")
	room.boss.restore_defeated()
	room.player.position.x = 16
	await key(KEY_A, true)
	for i in range(100):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_03.tscn": break
		await frames(1)
	await key(KEY_A, false)
	await key(KEY_D, true)
	for i in range(100):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/ferruna_sala_04.tscn": break
		await frames(1)
	await key(KEY_D, false)
	room = current_scene
	await frames(3)
	check(room.boss.health == 0 and room.boss.state == "deactivate" and room.boss.sprite.frame == 4, "Jefe desactivado permanece resuelto tras volver a S4")
	print("Sala 04: %d comprobaciones, %d fallos" % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
