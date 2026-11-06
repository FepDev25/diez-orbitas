extends "res://scripts/visor.gd"

const PAGES = [
	[preload("res://scenes/nico_idle.tscn"), preload("res://scenes/nico_walk.tscn")],
	[preload("res://scenes/nico_run.tscn"), preload("res://scenes/nico_jump.tscn")],
	[preload("res://scenes/nico_attack.tscn"), preload("res://scenes/nico_dodge.tscn")],
	[preload("res://scenes/nico_hurt.tscn")],
	[preload("res://scenes/guardia_idle.tscn"), preload("res://scenes/guardia_walk.tscn")],
	[preload("res://scenes/guardia_anticipation.tscn"), preload("res://scenes/guardia_attack.tscn")],
	[preload("res://scenes/guardia_recovery.tscn"), preload("res://scenes/guardia_hurt.tscn")],
	[preload("res://scenes/guardia_defeat.tscn")],
	[preload("res://scenes/automata_idle.tscn"), preload("res://scenes/automata_move.tscn")],
	[preload("res://scenes/automata_anticipation.tscn"), preload("res://scenes/automata_attack.tscn")],
	[preload("res://scenes/automata_recovery.tscn"), preload("res://scenes/automata_hurt.tscn")],
	[preload("res://scenes/automata_deactivate.tscn")],
	[preload("res://scenes/brakk_idle.tscn"), preload("res://scenes/brakk_talk.tscn")],
	[preload("res://scenes/brakk_capture.tscn")],
	[preload("res://scenes/perforadora_idle.tscn")],
	[preload("res://scenes/perforadora_running.tscn")],
	[preload("res://scenes/perforadora_anticipation.tscn")],
	[preload("res://scenes/perforadora_charge.tscn")],
	[preload("res://scenes/perforadora_recovery.tscn")],
	[preload("res://scenes/perforadora_exposed.tscn")],
	[preload("res://scenes/perforadora_deactivate.tscn")],
	[preload("res://scenes/dorna_idle.tscn"), preload("res://scenes/dorna_gesture.tscn")],
	[preload("res://scenes/mara_idle.tscn"), preload("res://scenes/mara_gesture.tscn")],
	[preload("res://scenes/bixo_idle.tscn"), preload("res://scenes/bixo_gesture.tscn")],
	[preload("res://scenes/ena_idle.tscn"), preload("res://scenes/ena_gesture.tscn")],
	[preload("res://scenes/veyr_rusk_idle.tscn"), preload("res://scenes/veyr_rusk_gesture.tscn")],
	[preload("res://scenes/cuota37_cruise.tscn"), preload("res://scenes/cuota37_boost.tscn")],
	[preload("res://scenes/objetos_ferruna_1.tscn")],
	[preload("res://scenes/objetos_ferruna_2.tscn")],
	[preload("res://scenes/objetos_ferruna_3.tscn")],
	[preload("res://scenes/objetos_ferruna_4.tscn")],
	[preload("res://scenes/objetos_ferruna_5.tscn")],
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
		if event.keycode == KEY_H:
			get_viewport().set_input_as_handled()
			get_tree().change_scene_to_file("res://scenes/oficina.tscn")
			return
		if event.keycode == KEY_L:
			get_viewport().set_input_as_handled()
			get_tree().change_scene_to_file("res://scenes/ferruna_sala_01.tscn")
			return
		if event.keycode == KEY_T:
			get_viewport().set_input_as_handled()
			get_tree().change_scene_to_file("res://scenes/terreno_ferruna.tscn")
			return
		if event.keycode in [KEY_LEFT, KEY_RIGHT]:
			show_page(page + (1 if event.keycode == KEY_RIGHT else -1))
			get_viewport().set_input_as_handled()
			return
	super._unhandled_key_input(event)


func help_text() -> String:
	if page >= 27:
		return "<-/-> pagina | T terreno | L sala | H Oficina"
	return "<-/-> pagina | ESP pausa Z escala R repetir | H Oficina"


func _draw() -> void:
	super._draw()
	var actor: String = "Animaciones"
	if get_child_count() > 0:
		actor = str(get_child(0).titulo).get_slice(" - ", 0)
	draw_string(ThemeDB.fallback_font, Vector2(0, 8), "%s - %d / %d" % [actor, page + 1, PAGES.size()],
		HORIZONTAL_ALIGNMENT_CENTER, 320, 8, Color("b8c7b6"))
