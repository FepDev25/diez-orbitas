# Control y combate experimental de la primera sala.
extends CharacterBody2D

const WALK_SPEED = 64.0
const RUN_SPEED = 112.0
const CROUCH_SPEED = 48.0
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
var health := 3
var invulnerable := 0.0
var attack_time := 0.0
var dodge_time := 0.0
var shot_cooldown := 0.0
var dodge_cooldown := 0.0
var shot_flash := 0.0
var shot_length := 150.0
var crouching := false
@onready var sprite: AnimatedSprite2D = $Sprite


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo: return
	if event.keycode not in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_A, KEY_S]: return
	pressed_keys[event.keycode] = event.pressed
	if event.keycode == KEY_UP and event.pressed and active and not pressed_keys.get(KEY_DOWN, false): jump_buffer = BUFFER_TIME
	if event.pressed and active and event.keycode == KEY_A: shoot()
	if event.pressed and active and event.keycode == KEY_DOWN: dodge()
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT: clear_input()


func clear_input() -> void:
	pressed_keys.clear()
	jump_buffer = 0.0
	crouching = false


func reset_at(pos: Vector2) -> void:
	position = pos
	velocity = Vector2.ZERO
	coyote = 0.0
	landing = 0.0
	active = true
	jumps = 0
	health = 3
	invulnerable = 0.0
	attack_time = 0.0
	dodge_time = 0.0
	shot_cooldown = 0.0
	dodge_cooldown = 0.0
	shot_flash = 0.0
	shot_length = 150.0
	sprite.modulate = Color.WHITE
	clear_input()


func shoot() -> void:
	if shot_cooldown > 0 or dodge_time > 0 or pressed_keys.get(KEY_DOWN, false): return
	shot_cooldown = 0.42
	_sound("disparo")
	attack_time = 0.30
	shot_flash = 0.10
	var direction := -1 if sprite.flip_h else 1
	# El disparo es instantáneo, pero terreno y compuertas sí lo bloquean.
	var origin := global_position + Vector2(direction * 12, -25)
	var query := PhysicsRayQueryParameters2D.create(origin, origin + Vector2(direction * 150, 0), 1)
	query.hit_from_inside = true
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	shot_length = minf(150.0, origin.distance_to(hit.position)) if not hit.is_empty() else 150.0
	get_parent().fire_shot(direction)


func dodge() -> void:
	if dodge_cooldown > 0 or not is_on_floor(): return
	dodge_time = 0.32
	dodge_cooldown = 0.65
	attack_time = 0.0
	jump_buffer = 0.0


func receive_hit() -> bool:
	if not active or invulnerable > 0 or dodge_time > 0: return false
	health -= 1
	_sound("impacto")
	invulnerable = 1.0
	attack_time = 0.0
	if health <= 0:
		active = false
		clear_input()
	return true


func _physics_process(delta: float) -> void:
	invulnerable = maxf(0.0, invulnerable - delta)
	attack_time = maxf(0.0, attack_time - delta)
	dodge_time = maxf(0.0, dodge_time - delta)
	shot_cooldown = maxf(0.0, shot_cooldown - delta)
	dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
	shot_flash = maxf(0.0, shot_flash - delta)
	var was_on_floor = is_on_floor()
	if was_on_floor: coyote = COYOTE_TIME
	else: coyote = maxf(0.0, coyote - delta)
	jump_buffer = maxf(0.0, jump_buffer - delta)
	landing = maxf(0.0, landing - delta)
	var direction = int(pressed_keys.get(KEY_RIGHT, false)) - int(pressed_keys.get(KEY_LEFT, false))
	var running: bool = pressed_keys.get(KEY_S, false)
	crouching = active and was_on_floor and pressed_keys.get(KEY_DOWN, false)
	velocity.x = direction * (CROUCH_SPEED if crouching else RUN_SPEED if running else WALK_SPEED) if active else 0.0
	velocity.y = minf(velocity.y + GRAVITY * delta, 300.0)
	if active and not crouching and jump_buffer > 0 and coyote > 0:
		velocity.y = -JUMP_SPEED
		jump_buffer = 0.0
		coyote = 0.0
		jumps += 1
	move_and_slide()
	if not was_on_floor and is_on_floor(): landing = 0.06
	if direction != 0 and active: sprite.flip_h = direction < 0
	if crouching:
		if sprite.animation != &"dodge": sprite.animation = &"dodge"
		sprite.pause()
		sprite.frame = 2
	elif attack_time > 0:
		if sprite.animation != &"attack": sprite.play("attack")
	elif invulnerable > 0.75 or not active:
		if sprite.animation != &"hurt": sprite.play("hurt")
	elif not is_on_floor() or landing > 0:
		if sprite.animation != &"jump": sprite.animation = &"jump"
		sprite.pause()
		sprite.frame = 3 if is_on_floor() else 0 if velocity.y < -90 else 1 if velocity.y < 0 else 2
	else:
		var action = "idle" if absf(velocity.x) < 0.1 else "run" if running else "walk"
		if sprite.animation != action or not sprite.is_playing(): sprite.play(action)
	# Física continua; solo el dibujo se compensa a píxel entero.
	sprite.position = position.round() - position
	sprite.modulate = Color(1, 1, 1, 0.45) if invulnerable > 0 and int(invulnerable * 10) % 2 == 0 else Color.WHITE

func _sound(kind: String) -> void:
	var audio = get_node_or_null("/root/AudioJuego")
	if audio: audio.play_effect(kind)
