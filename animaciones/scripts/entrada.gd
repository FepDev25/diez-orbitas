extends Node2D

var start_button: Button

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	start_button = _button("Comenzar", 101)
	start_button.pressed.connect(_start)
	var gallery = _button("Galeria de arte", 125)
	gallery.pressed.connect(_gallery)
	var exit = _button("Salir", 149)
	exit.pressed.connect(func() -> void: get_tree().quit())
	start_button.focus_neighbor_bottom = start_button.get_path_to(gallery)
	start_button.focus_neighbor_top = start_button.get_path_to(exit)
	gallery.focus_neighbor_top = gallery.get_path_to(start_button)
	gallery.focus_neighbor_bottom = gallery.get_path_to(exit)
	exit.focus_neighbor_top = exit.get_path_to(gallery)
	exit.focus_neighbor_bottom = exit.get_path_to(start_button)
	start_button.grab_focus()

func _button(label: String, y: int) -> Button:
	var button := Button.new()
	button.text = label
	button.position = Vector2(95, y)
	button.size = Vector2(130, 20)
	button.add_theme_font_size_override("font_size", 10)
	button.add_theme_color_override("font_color", Color("e0d5b3"))
	button.add_theme_color_override("font_focus_color", Color("fff2c1"))
	for mode in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("3c5552") if mode in ["hover", "focus"] else Color("223539")
		box.border_color = Color("d8b66e") if mode in ["hover", "focus"] else Color("64786a")
		box.set_border_width_all(1)
		box.content_margin_left = 3
		box.content_margin_right = 3
		box.content_margin_top = 2
		box.content_margin_bottom = 2
		button.add_theme_stylebox_override(mode, box)
	add_child(button)
	button.size = Vector2(130, 20)
	return button

func _start() -> void:
	_sound("interfaz")
	get_tree().change_scene_to_file("res://scenes/apertura_tierra.tscn")

func _gallery() -> void:
	_sound("interfaz")
	get_tree().change_scene_to_file("res://scenes/galeria.tscn")

func _draw() -> void:
	draw_rect(Rect2(0, 0, 320, 180), Color("101e28"))
	for i in range(60):
		var x = float((i * 71 + 17) % 320)
		var y = float(10 + (i * 43) % 160)
		draw_rect(Rect2(x, y, 1, 1), Color("5d7f80"))
	draw_rect(Rect2(24, 19, 272, 68), Color("243b40"))
	draw_rect(Rect2(24, 19, 272, 68), Color("c4a973"), false)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(0, 46), "DIEZ ORBITAS", HORIZONTAL_ALIGNMENT_CENTER, 320, 22, Color("f1d28d"))
	draw_string(font, Vector2(0, 64), "CONTRATO 01: FERRUNA", HORIZONTAL_ALIGNMENT_CENTER, 320, 10, Color("c6d4b7"))
	draw_string(font, Vector2(0, 78), "M: SILENCIO / ACTIVAR SONIDO", HORIZONTAL_ALIGNMENT_CENTER, 320, 8, Color("94aaa0"))

func _sound(kind: String) -> void:
	var audio = get_node_or_null("/root/AudioJuego")
	if audio: audio.play_effect(kind)
