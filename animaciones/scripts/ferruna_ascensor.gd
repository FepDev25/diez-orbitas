extends AnimatableBody2D

const LOWER = 320.0
const UPPER = 144.0
const SPEED = 48.0
var target_y := LOWER

func _ready() -> void:
	# La plataforma se mueve antes que Nico en cada tick físico.
	process_physics_priority = -1
	sync_to_physics = false

func _physics_process(delta: float) -> void:
	position.y = move_toward(position.y, target_y, SPEED * delta)

func is_moving() -> bool:
	return not is_equal_approx(position.y, target_y)

func reset_lift() -> void:
	position.y = LOWER
	target_y = LOWER
