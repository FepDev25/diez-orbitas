extends AnimatedSprite2D


func _ready() -> void:
	sprite_frames = load("res://assets/nico_walk/nico_walk_walk_frames.tres")
	play("walk")
