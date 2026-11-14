extends Node2D
## La interfaz se dibuja después de los sprites para no tapar los diálogos.
func _draw() -> void:
 get_parent().draw_overlay(self)
