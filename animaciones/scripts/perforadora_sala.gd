# Jefe experimental de S4; solo sus ataques causan daño.
extends Node2D

const FRAMES = preload("res://assets/perforadora/perforadora.tres")
const MAX_HEALTH = 5
const MIN_X = 100.0
const MAX_X = 220.0
const CHARGE_SPEED = 112.0
var player: CharacterBody2D
var sprite: AnimatedSprite2D
var chassis: AnimatableBody2D
var state := "idle"
var attack_kind := "charge"
var next_attack := "charge"
var timer := 0.0
var health := MAX_HEALTH
var facing := -1
var attack_hit := false
var hit_flash := 0.0
var hits_this_window := 0
const HITS_PER_WINDOW := 2

func _ready() -> void:
	# El margen del atlas no es una hitbox: solo el bloque central es sólido.
	# La altura permite saltar por encima con el salto existente de Nico.
	chassis = AnimatableBody2D.new()
	chassis.name = "Chasis"
	chassis.sync_to_physics = false
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(48, 24)
	shape.shape = rectangle
	shape.position = Vector2(0, -12)
	chassis.add_child(shape)
	add_child(chassis)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = FRAMES
	sprite.centered = false
	sprite.offset = Vector2(-48, -63)
	add_child(sprite)
	reset_boss()

func reset_boss() -> void:
	position = Vector2(220, 144)
	health = MAX_HEALTH
	hit_flash = 0.0
	sprite.modulate = Color.WHITE
	facing = -1
	next_attack = "charge"
	set_state("idle")

func set_state(next: String) -> void:
	state = next
	match state:
		"idle": timer = 0.8
		"anticipation": timer = 0.9
		"charge":
			timer = 1.4
			attack_hit = false
		"drill":
			timer = 0.8
			attack_hit = false
		"recovery": timer = 0.65
		"exposed":
			timer = 2.8
			hits_this_window = 0
		"deactivate": timer = 0.0
	var animation = "running" if state == "drill" else state
	sprite.play(animation)

func core_position() -> Vector2:
	# El núcleo está detrás del taladro en el sprite aprobado.
	return position + Vector2(-32 * facing, -25)

func receive_shot(origin: Vector2, direction: int) -> bool:
	if state != "exposed" or hits_this_window >= HITS_PER_WINDOW: return false
	var core = core_position()
	var distance = (core.x - origin.x) * direction
	# Se dispara desde el lado del núcleo, no a través del chasis.
	if (origin.x - position.x) * facing >= -32 or distance < 0 or distance > 150 or absf(origin.y - core.y) > 10:
		return false
	health -= 1
	hits_this_window += 1
	hit_flash = 0.15
	sprite.modulate = Color(1.0, 0.55, 0.35)
	if health <= 0: set_state("deactivate")
	return true

func restore_defeated() -> void:
	health = 0
	set_state("deactivate")
	sprite.stop()
	sprite.frame = sprite.sprite_frames.get_frame_count("deactivate") - 1

func _physics_process(delta: float) -> void:
	hit_flash = maxf(0.0, hit_flash - delta)
	if hit_flash <= 0.0: sprite.modulate = Color.WHITE
	if not is_instance_valid(player) or not player.active or state == "deactivate": return
	timer = maxf(0.0, timer - delta)
	match state:
		"idle":
			if timer <= 0:
				facing = -1 if player.position.x < position.x else 1
				attack_kind = next_attack
				set_state("anticipation")
		"anticipation":
			if timer <= 0: set_state(attack_kind)
		"charge":
			position.x = clampf(position.x + facing * CHARGE_SPEED * delta, MIN_X, MAX_X)
			if not attack_hit and absf(player.position.x - position.x) < 40 and absf(player.position.y - position.y) < 27:
				attack_hit = true
				player.receive_hit()
			if timer <= 0 or position.x <= MIN_X or position.x >= MAX_X: set_state("recovery")
		"drill":
			var dx = (player.position.x - position.x) * facing
			if not attack_hit and timer <= 0.6 and dx >= 22 and dx <= 61 and absf(player.position.y - position.y) < 27:
				attack_hit = true
				player.receive_hit()
			if timer <= 0: set_state("recovery")
		"recovery":
			if timer <= 0: set_state("exposed")
		"exposed":
			if timer <= 0:
				next_attack = "drill" if attack_kind == "charge" else "charge"
				set_state("idle")
	sprite.flip_h = facing < 0
	sprite.position = position.round() - position
