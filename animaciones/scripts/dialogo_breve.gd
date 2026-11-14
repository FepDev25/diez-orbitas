extends CanvasLayer

signal finished

var lines: Array = []
var index := 0
var player: CharacterBody2D
var panel: Node2D

func start(actor: CharacterBody2D, dialogue: Array) -> void:
	player = actor
	lines = dialogue
	index = 0
	layer = 10
	player.clear_input()
	player.set_physics_process(false)
	player.set_process_unhandled_key_input(false)
	panel = Node2D.new()
	panel.draw.connect(_draw_panel)
	add_child(panel)

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode in [KEY_G, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		return
	if event.keycode != KEY_D and event.keycode != KEY_ENTER: return
	get_viewport().set_input_as_handled()
	_sound("interfaz")
	index += 1
	if index >= lines.size():
		if is_instance_valid(player):
			player.clear_input()
			player.set_physics_process(true)
			player.set_process_unhandled_key_input(true)
		finished.emit()
		queue_free()
	else:
		panel.queue_redraw()

func _draw_panel() -> void:
	if index >= lines.size(): return
	panel.draw_rect(Rect2(4, 119, 312, 56), Color("171e20f2"))
	panel.draw_rect(Rect2(4, 119, 312, 56), Color("d5a353"), false)
	var font = ThemeDB.fallback_font
	var entry: Array = lines[index]
	panel.draw_string(font, Vector2(10, 131), entry[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("f2cd6e"))
	var y := 143
	for line in str(entry[1]).split("\n"):
		panel.draw_string(font, Vector2(10, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("f5ead1"))
		y += 11
	panel.draw_string(font, Vector2(233, 170), "D/Enter: seguir", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("aeb3a1"))

func _sound(kind: String) -> void:
	var audio = get_node_or_null("/root/AudioJuego")
	if audio: audio.play_effect(kind)
