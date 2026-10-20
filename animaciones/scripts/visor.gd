extends Node2D


func _ready() -> void:
	# Solo la raíz recibe controles, también al ejecutar una escena individual.
	set_process_unhandled_key_input(self == get_tree().current_scene)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode not in [KEY_SPACE, KEY_Z]:
		return
	var sprites := get_tree().current_scene.find_children("*", "AnimatedSprite2D")
	for node in sprites:
		var sprite := node as AnimatedSprite2D
		if event.keycode == KEY_SPACE:
			if sprite.is_playing():
				sprite.pause()
			else:
				sprite.play()
		else:
			sprite.scale = Vector2.ONE if sprite.scale.x == 2.0 else Vector2(2, 2)
	get_viewport().set_input_as_handled()


func _draw() -> void:
	if self == get_tree().current_scene:
		draw_string(ThemeDB.fallback_font, Vector2(0, 176),
			"ESPACIO: pausa / seguir    Z: escala 1x / 2x",
			HORIZONTAL_ALIGNMENT_CENTER, 320, 9, Color("d6c39a"))
