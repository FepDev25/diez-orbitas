extends "res://scripts/visor.gd"

@export var titulo: String = "Nico V2"
@export var sprite_path: NodePath = ^"Nico"
@export var mostrar_suelo: bool = true
@onready var sprite: AnimatedSprite2D = get_node(sprite_path)
var preview_paused: bool = false
var repeat_delay: float = -1.0


func _ready() -> void:
	super._ready()
	add_to_group("animation_previews")
	sprite.frame_changed.connect(queue_redraw)
	sprite.animation_finished.connect(_on_finished)


func _on_finished() -> void:
	# Repetición del visor, no del recurso de gameplay.
	repeat_delay = 0.35


func _process(delta: float) -> void:
	if repeat_delay < 0.0 or preview_paused:
		return
	repeat_delay -= delta
	if repeat_delay <= 0.0:
		restart_preview()


func set_preview_paused(value: bool) -> void:
	preview_paused = value
	if value:
		sprite.pause()
	elif repeat_delay < 0.0:
		sprite.play()


func restart_preview() -> void:
	repeat_delay = -1.0
	sprite.stop()
	sprite.play()
	if preview_paused:
		sprite.pause()


func _draw() -> void:
	super._draw()
	if not is_instance_valid(sprite):
		return
	var font := ThemeDB.fallback_font
	var frames := sprite.sprite_frames
	var count := frames.get_frame_count(sprite.animation)
	var fps := frames.get_animation_speed(sprite.animation)
	var color := Color("f1dfb1")
	# A 2× la perforadora ocupa casi todo el alto: ocultar estos rótulos evita solaparlos.
	var texture := frames.get_frame_texture(sprite.animation, sprite.frame)
	var hide_heading := texture != null and texture.get_height() >= 64 and sprite.scale.y >= 2.0
	if not hide_heading:
		draw_string(font, Vector2(96, 20), titulo, HORIZONTAL_ALIGNMENT_CENTER, 128, 12, color)
		draw_string(font, Vector2(96, 34), "%d frames / %d FPS" % [count, int(fps)],
			HORIZONTAL_ALIGNMENT_CENTER, 128, 10, Color("b8c7b6"))
	if mostrar_suelo:
		draw_line(Vector2(104, 145), Vector2(216, 145), Color("999c8e"), 1)
	draw_string(font, Vector2(96, 160), "Frame %d / %d" % [sprite.frame + 1, count],
		HORIZONTAL_ALIGNMENT_CENTER, 128, 10, color)
