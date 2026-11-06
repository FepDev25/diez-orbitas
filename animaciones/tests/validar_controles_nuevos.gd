extends SceneTree

var failures := 0
var checks := 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(text)

func key(code: int, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	await process_frame

func frames(n: int) -> void:
	for i in range(n):
		await physics_frame
		await process_frame

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/ferruna_sala_01.tscn")
	await scene_changed
	var p = current_scene.player
	await frames(5)
	check(ThemeDB.fallback_font.get_string_size("Arriba salto | Abajo agacha | A tiro | S corre | D | R", HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x <= 312, "Ayuda de controles cabe en pantalla")
	var x: float = p.position.x
	await key(KEY_S, true)
	await frames(8)
	check(absf(p.position.x - x) < 0.1, "S sola no mueve")
	await key(KEY_RIGHT, true)
	await frames(8)
	check(is_equal_approx(p.velocity.x, p.RUN_SPEED), "Flecha derecha y S corren")
	await key(KEY_RIGHT, false)
	await key(KEY_S, false)
	await key(KEY_UP, true)
	await frames(3)
	await key(KEY_UP, false)
	check(p.jumps == 1 and p.velocity.y < 0, "Flecha arriba salta")
	await frames(60)
	await key(KEY_DOWN, true)
	await frames(3)
	check(p.crouching and p.dodge_time > 0, "Flecha abajo agacha y protege brevemente")
	await key(KEY_DOWN, false)
	await frames(25)
	await key(KEY_A, true)
	await frames(2)
	await key(KEY_A, false)
	check(p.shot_cooldown > 0, "A dispara")
	await frames(30)
	x = p.position.x
	await key(KEY_W, true)
	await key(KEY_J, true)
	await key(KEY_K, true)
	await key(KEY_L, true)
	await frames(4)
	check(p.jumps == 1 and p.shot_cooldown == 0 and absf(p.position.x - x) < 0.1, "W/J/K/L anteriores no actúan")
	p.position = Vector2(105, 144)
	await frames(3)
	await key(KEY_E, true)
	await key(KEY_E, false)
	check(p.is_physics_processing(), "E ya no inicia diálogo")
	await key(KEY_D, true)
	await key(KEY_D, false)
	check(not p.is_physics_processing(), "D inicia interacción con Dorna")
	await key(KEY_E, true)
	await key(KEY_E, false)
	check(not p.is_physics_processing(), "E no avanza el diálogo")
	for i in range(3):
		await key(KEY_D, true)
		await key(KEY_D, false)
	check(p.is_physics_processing(), "D avanza y termina el diálogo")
	print("Controles nuevos: %d comprobaciones, %d fallos" % [checks, failures])
	quit(0 if failures == 0 else 1)
