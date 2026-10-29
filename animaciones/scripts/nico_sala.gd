# Control provisional exclusivo de la primera sala; sin ataque, esquiva ni salud.
extends CharacterBody2D

const WALK_SPEED = 64.0
const RUN_SPEED = 112.0
const GRAVITY = 500.0
const JUMP_SPEED = 200.0
const COYOTE_TIME = 0.10
const BUFFER_TIME = 0.12
var pressed_keys: Dictionary = {}
var coyote := 0.0
var jump_buffer := 0.0
var landing := 0.0
var active := true
var jumps := 0
@onready var sprite: AnimatedSprite2D = $Sprite


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo: return
	if event.keycode not in [KEY_A, KEY_D, KEY_LEFT, KEY_RIGHT, KEY_SHIFT, KEY_SPACE]: return
	pressed_keys[event.keycode] = event.pressed
	if event.keycode == KEY_SPACE and event.pressed and active: jump_buffer = BUFFER_TIME
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT: clear_input()


func clear_input() -> void:
	pressed_keys.clear()
	jump_buffer = 0.0


func reset_at(pos: Vector2) -> void:
	position = pos
	velocity = Vector2.ZERO
	coyote = 0.0
	landing = 0.0
	active = true
	jumps = 0
	clear_input()


func _physics_process(delta: float) -> void:
	var was_on_floor = is_on_floor()
	if was_on_floor: coyote = COYOTE_TIME
	else: coyote = maxf(0.0, coyote - delta)
	jump_buffer = maxf(0.0, jump_buffer - delta)
	landing = maxf(0.0, landing - delta)
	var direction = int(pressed_keys.get(KEY_D, false) or pressed_keys.get(KEY_RIGHT, false)) - int(pressed_keys.get(KEY_A, false) or pressed_keys.get(KEY_LEFT, false))
	var running: bool = pressed_keys.get(KEY_SHIFT, false)
	velocity.x = direction * (RUN_SPEED if running else WALK_SPEED) if active else 0.0
	velocity.y = minf(velocity.y + GRAVITY * delta, 300.0)
	if active and jump_buffer > 0 and coyote > 0:
		velocity.y = -JUMP_SPEED
		jump_buffer = 0.0
		coyote = 0.0
		jumps += 1
	move_and_slide()
	if not was_on_floor and is_on_floor(): landing = 0.06
	if direction != 0 and active: sprite.flip_h = direction < 0
	if not is_on_floor() or landing > 0:
		if sprite.animation != &"jump": sprite.animation = &"jump"
		sprite.pause()
		sprite.frame = 3 if is_on_floor() else 0 if velocity.y < -90 else 1 if velocity.y < 0 else 2
	else:
		var action = "idle" if absf(velocity.x) < 0.1 else "run" if running else "walk"
		if sprite.animation != action or not sprite.is_playing(): sprite.play(action)
	# Física continua; solo el dibujo se compensa a píxel entero.
	sprite.position = position.round() - position
