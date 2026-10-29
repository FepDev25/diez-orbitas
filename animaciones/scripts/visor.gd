extends Node2D

var previews_paused: bool = false


func _ready() -> void:
	# Solo la raíz recibe controles, también al ejecutar una escena individual.
	set_process_unhandled_key_input(self == get_tree().current_scene)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode not in [KEY_SPACE, KEY_Z, KEY_R]:
		return
	if event.keycode == KEY_SPACE:
		previews_paused = not previews_paused
		for preview in get_tree().get_nodes_in_group("animation_previews"):
			if not preview.is_queued_for_deletion():
				preview.set_preview_paused(previews_paused)
	elif event.keycode == KEY_R:
		for preview in get_tree().get_nodes_in_group("animation_previews"):
			if not preview.is_queued_for_deletion():
				preview.restart_preview()
	else:
		for node in get_tree().current_scene.find_children("*", "AnimatedSprite2D", true, false):
			var sprite := node as AnimatedSprite2D
			sprite.scale = Vector2.ONE if sprite.scale.x == 2.0 else Vector2(2, 2)
			sprite.get_parent().queue_redraw()
	get_viewport().set_input_as_handled()


func help_text() -> String:
	return "ESPACIO pausa / seguir    Z 1x / 2x    R repetir"


func _draw() -> void:
	if self == get_tree().current_scene:
		draw_string(ThemeDB.fallback_font, Vector2(0, 176),
			help_text(),
			HORIZONTAL_ALIGNMENT_CENTER, 320, 9, Color("d6c39a"))
