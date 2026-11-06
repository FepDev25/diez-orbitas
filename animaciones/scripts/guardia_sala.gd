extends Node2D

const FRAMES = preload("res://assets/guardia/guardia.tres")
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
	sprite.offset = Vector2(-40, -48)
	add_child(sprite)
	set_state("patrol")


func reset_guard() -> void:
	position = Vector2(620, 144)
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
			timer = 0.34
			attack_hit = false
		"recovery": timer = 1.15
		"hurt": timer = 0.25
		"defeat": timer = 0.0
	var animation = "walk" if state == "patrol" else state
	sprite.play(animation)


func receive_shot() -> bool:
	# La lanza cubre al guardia hasta después de la estocada.
	if state != "recovery": return false
	health -= 1
	set_state("defeat" if health <= 0 else "hurt")
	return true


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player): return
	timer = maxf(0.0, timer - delta)
	if state == "patrol":
		if player.active and absf(player.position.x - position.x) < 130 and absf(player.position.y - position.y) < 45:
			facing = -1 if player.position.x < position.x else 1
			if absf(player.position.x - position.x) < 48:
				set_state("anticipation")
			else:
				position.x = clampf(position.x + facing * 30.0 * delta, 552, 656)
		else:
			position.x += patrol_direction * 18.0 * delta
			if position.x <= 568 or position.x >= 640:
				position.x = clampf(position.x, 568, 640)
				patrol_direction *= -1
			facing = patrol_direction
	elif state == "anticipation" and timer <= 0:
		set_state("attack")
	elif state == "attack":
		position.x = clampf(position.x + facing * 20.0 * delta, 552, 656)
		var dx = (player.position.x - position.x) * facing
		if not attack_hit and timer <= 0.24 and timer >= 0.12 and dx >= 0 and dx <= 38 and absf(player.position.y - position.y) < 28:
			attack_hit = true
			player.receive_hit()
		if timer <= 0: set_state("recovery")
	elif state in ["hurt", "recovery"] and timer <= 0:
		set_state("patrol")
	# El arte original mira a la derecha; el margen de lanza no es una hitbox.
	sprite.flip_h = facing < 0
	sprite.position = position.round() - position
	queue_redraw()

func _draw() -> void:
	if state == "defeat": return
	var open := state == "recovery"
	draw_rect(Rect2(-13, -51, 26, 4), Color("162a2a"))
	draw_rect(Rect2(-12, -50, 24, 2), Color("f2cd6e") if open else Color("719a9b"))
