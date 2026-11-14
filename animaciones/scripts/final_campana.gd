extends Node2D

const SHIP = preload("res://assets/cuota37/cuota37_static.png")

func _draw() -> void:
 draw_rect(Rect2(0, 0, 320, 180), Color("101820"))
 draw_texture_rect(SHIP, Rect2(136, 68, 48, 32), false)
 var font = ThemeDB.fallback_font
 draw_string(font, Vector2(70, 47), "DIEZ ÓRBITAS", HORIZONTAL_ALIGNMENT_CENTER, 180, 16, Color("f2cd6e"))
 draw_string(font, Vector2(40, 59), "FIN DE LA CAMPAÑA", HORIZONTAL_ALIGNMENT_CENTER, 240, 8, Color("aeb3a1"))
 draw_string(font, Vector2(40, 125), "La Cuota 37 tiene otro destino.", HORIZONTAL_ALIGNMENT_CENTER, 240, 9, Color("f5ead1"))
 draw_string(font, Vector2(40, 158), "D / Enter: volver al menú", HORIZONTAL_ALIGNMENT_CENTER, 240, 8, Color("aeb3a1"))

func _unhandled_key_input(event: InputEvent) -> void:
 if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_D, KEY_ENTER]:
  get_tree().change_scene_to_file("res://scenes/entrada.tscn")
