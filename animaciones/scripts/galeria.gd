extends "res://scripts/visor.gd"

const PAGES = [
	[preload("res://scenes/nico_idle.tscn"), preload("res://scenes/nico_walk.tscn")],
	[preload("res://scenes/nico_run.tscn"), preload("res://scenes/nico_jump.tscn")],
	[preload("res://scenes/nico_attack.tscn"), preload("res://scenes/nico_dodge.tscn")],
	[preload("res://scenes/nico_hurt.tscn")],
]
var page: int = 0


func _ready() -> void:
	super._ready()
	show_page(0)


func show_page(index: int) -> void:
	page = posmod(index, PAGES.size())
	previews_paused = false
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var scenes: Array = PAGES[page]
	for slot in range(scenes.size()):
		var preview = scenes[slot].instantiate()
		preview.position.x = 0 if scenes.size() == 1 else -80 + slot * 160
		add_child(preview)
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_LEFT, KEY_RIGHT]:
			show_page(page + (1 if event.keycode == KEY_RIGHT else -1))
			get_viewport().set_input_as_handled()
			return
	super._unhandled_key_input(event)


func help_text() -> String:
	return "<-/-> pagina | ESPACIO pausa | Z escala | R repetir"


func _draw() -> void:
	super._draw()
	draw_string(ThemeDB.fallback_font, Vector2(0, 8), "Nico V2 - %d / %d" % [page + 1, PAGES.size()],
		HORIZONTAL_ALIGNMENT_CENTER, 320, 8, Color("b8c7b6"))
