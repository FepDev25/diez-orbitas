extends Node2D

const FRAMES = preload("res://assets/automata/automata.tres")
const DISPLAY_SCALE := 1.25
var player: CharacterBody2D
var sprite: AnimatedSprite2D
var state := "patrol"
var timer := 0.0
var health := 3
var facing := -1
var patrol_direction := -1
var attack_hit := false

func _ready() -> void:
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = FRAMES
	sprite.centered = false
	sprite.offset = Vector2(-24, -39)
	# Escala solo visual, manteniendo fijo el anclaje real de las orugas.
	sprite.scale = Vector2.ONE * DISPLAY_SCALE
	add_child(sprite)
	set_state("patrol")

func reset_automata() -> void:
	position = Vector2(440, 144)
	health = 3
	facing = -1
	patrol_direction = -1
	set_state("patrol")

func set_state(next: String) -> void:
	state = next
	match state:
		"patrol": timer = 0.0
		"anticipation": timer = 0.55
		"attack":
			timer = 0.42
			attack_hit = false
		"recovery": timer = 1.25
		"hurt": timer = 0.25
		"deactivate": timer = 0.0
	sprite.play("move" if state == "patrol" else state)

func receive_shot() -> bool:
	# El núcleo solo queda descubierto después del ataque de pinza.
	if state != "recovery": return false
	health -= 1
	set_state("deactivate" if health <= 0 else "hurt")
	return true

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player): return
	timer = maxf(0.0, timer - delta)
	if state == "patrol":
		if player.active and absf(player.position.x - position.x) < 140 and absf(player.position.y - position.y) < 45:
			facing = -1 if player.position.x < position.x else 1
			if absf(player.position.x - position.x) < 43:
				set_state("anticipation")
			else:
				position.x = clampf(position.x + facing * 38.0 * delta, 388, 492)
		else:
			position.x += patrol_direction * 14.0 * delta
			if position.x <= 404 or position.x >= 476:
				position.x = clampf(position.x, 404, 476)
				patrol_direction *= -1
			facing = patrol_direction
	elif state == "anticipation" and timer <= 0:
		set_state("attack")
	elif state == "attack":
		position.x = clampf(position.x + facing * 36.0 * delta, 388, 492)
		var dx = (player.position.x - position.x) * facing
		if not attack_hit and timer <= 0.28 and timer >= 0.14 and dx >= 0 and dx <= 34 and absf(player.position.y - position.y) < 24:
			attack_hit = true
			player.receive_hit()
		if timer <= 0: set_state("recovery")
	elif state in ["hurt", "recovery"] and timer <= 0:
		set_state("patrol")
	sprite.flip_h = facing < 0
	sprite.position = position.round() - position
	queue_redraw()

func _draw() -> void:
	if state == "deactivate": return
	var open := state == "recovery"
	draw_rect(Rect2(-13, -52, 26, 4), Color("162a2a"))
	draw_rect(Rect2(-12, -51, 24, 2), Color("f2cd6e") if open else Color("719a9b"))
