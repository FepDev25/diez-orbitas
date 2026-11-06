extends Node2D

const SHIP = preload("res://assets/cuota37/cuota37.tres")
const ASTEROIDS = preload("res://assets/espacio/restos_orbitales.png")
const SPACE_BG = preload("res://assets/espacio/orbita_ferruna.png")
const OBSTACLE_SPEED := 145.0
var state: Dictionary = {}
var returning := false
var ship: AnimatedSprite2D
var keys: Dictionary = {}
var time := 0.0
var health := 3
var invulnerable := 0.0
var obstacles: Array[Vector2] = []
var transitioning := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if get_tree().has_meta("viaje_estado"):
		state = get_tree().get_meta("viaje_estado")
		get_tree().remove_meta("viaje_estado")
	returning = state.get("contract_complete", false)
	ship = AnimatedSprite2D.new()
	ship.sprite_frames = SHIP
	ship.centered = false
	# Al espejar la celda, el casco queda en x=0..48 en vez de x=16..64.
	ship.offset = Vector2(-24, -16) if returning else Vector2(-40, -16)
	ship.flip_h = returning
	ship.position = Vector2(248 if returning else 72, 90)
	ship.play("cruise")
	add_child(ship)
	reset_trip()

func reset_trip() -> void:
	time = 0
	health = 3
	invulnerable = 0
	ship.position = Vector2(248 if returning else 72, 90)
	keys.clear()
	obstacles = [Vector2(400, 58), Vector2(620, 102), Vector2(840, 135), Vector2(1060, 72), Vector2(1280, 120), Vector2(1500, 58), Vector2(1720, 110)]
	if returning:
		for i in range(obstacles.size()):
			obstacles[i].x = 320.0 - obstacles[i].x

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo: return
	if event.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		keys[event.keycode] = event.pressed
	elif event.keycode == KEY_R and event.pressed:
		reset_trip()
	get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT: keys.clear()

func _physics_process(delta: float) -> void:
	if transitioning: return
	time += delta
	invulnerable = maxf(0, invulnerable - delta)
	var direction := Vector2(int(keys.get(KEY_RIGHT, false)) - int(keys.get(KEY_LEFT, false)), int(keys.get(KEY_DOWN, false)) - int(keys.get(KEY_UP, false)))
	ship.position += direction.normalized() * 90 * delta
	ship.position = ship.position.clamp(Vector2(32, 40), Vector2(288, 150))
	for i in range(obstacles.size()):
		obstacles[i].x += OBSTACLE_SPEED * delta * (1.0 if returning else -1.0)
		if invulnerable <= 0 and absf(obstacles[i].x - ship.position.x) < 22 and absf(obstacles[i].y - ship.position.y) < 15:
			health -= 1
			invulnerable = 1.0
			if health <= 0:
				reset_trip()
				break
	ship.modulate = Color(1, 1, 1, 0.4) if invulnerable > 0 and int(invulnerable * 10) % 2 == 0 else Color.WHITE
	if time >= 14:
		transitioning = true
		if returning:
			get_tree().set_meta("hangar_estado", state)
			get_tree().set_meta("hangar_regreso", true)
			get_tree().call_deferred("change_scene_to_file", "res://scenes/hangar_transicion.tscn")
		else:
			get_tree().set_meta("aterrizaje_estado", state)
			get_tree().call_deferred("change_scene_to_file", "res://scenes/aterrizaje_ferruna.tscn")
	queue_redraw()

func _draw() -> void:
	var scroll = clampf(280.0 - time * 20.0 if returning else time * 20.0, 0.0, 280.0)
	draw_texture(SPACE_BG, Vector2(-roundf(scroll), 0))
	for i in range(45):
		var x = fposmod(float(i * 79) + time * (5 + i % 3 * 5) * (1.0 if returning else -1.0), 320)
		var y = float(26 + (i * 47) % 145)
		# Las estrellas cercanas nunca se dibujan encima del disco planetario.
		if Vector2(x, y).distance_to(Vector2(540 - scroll, 88)) < 55: continue
		draw_rect(Rect2(roundf(x), y, 1 + i % 2, 1), Color("91aab0"))
	for i in range(obstacles.size()):
		var obstacle = obstacles[i].round()
		draw_texture_rect_region(ASTEROIDS, Rect2(obstacle - Vector2(12, 12), Vector2(24, 24)), Rect2((i % 4) * 24, 0, 24, 24))
	draw_rect(Rect2(0, 0, 320, 22), Color("171e20ee"))
	var label = "REGRESO A LA OFICINA" if returning else "RUMBO A FERRUNA"
	draw_string(ThemeDB.fallback_font, Vector2(5, 9), "%s | CASCO %d/3" % [label, health], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("f2cd6e"))
	var radio = "BIXO: Flechas para esquivar. Sin rozar."
	if time >= 9:
		radio = "BIXO: Mi llave inglesa... creo."
	elif time >= 5:
		radio = "NICO: ¿Qué fue ese ruido?"
	if returning and time >= 9:
		radio = "BIXO: No le digas eso delante de ella."
	elif returning and time >= 5:
		radio = "NICO: La nave huele a piedra quemada."
	draw_string(ThemeDB.fallback_font, Vector2(5, 18), radio, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d5dfd5"))
	draw_string(ThemeDB.fallback_font, Vector2(5, 176), "R: reiniciar viaje", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d5dfd5"))
