extends "res://scripts/visor.gd"

@export var titulo: String = "Nico V2"
@onready var sprite: AnimatedSprite2D = $Nico


func _ready() -> void:
	super._ready()
	sprite.frame_changed.connect(queue_redraw)


func _draw() -> void:
	super._draw()
	if not is_instance_valid(sprite):
		return
	var font := ThemeDB.fallback_font
	var frames := sprite.sprite_frames
	var count := frames.get_frame_count(sprite.animation)
	var fps := frames.get_animation_speed(sprite.animation)
	var color := Color("f1dfb1")
	draw_string(font, Vector2(96, 20), titulo, HORIZONTAL_ALIGNMENT_CENTER, 128, 12, color)
	draw_string(font, Vector2(96, 34), "%d frames / %d FPS" % [count, int(fps)],
		HORIZONTAL_ALIGNMENT_CENTER, 128, 10, Color("b8c7b6"))
	draw_line(Vector2(104, 145), Vector2(216, 145), Color("999c8e"), 1)
	draw_string(font, Vector2(96, 160), "Frame %d / %d" % [sprite.frame + 1, count],
		HORIZONTAL_ALIGNMENT_CENTER, 128, 10, color)
