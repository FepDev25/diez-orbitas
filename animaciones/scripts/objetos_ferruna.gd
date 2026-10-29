extends "res://scripts/visor.gd"

# Catálogo visual a escala de revisión, no geometría ni colisiones de gameplay.
@export_range(0, 4) var pagina: int = 0
@export var titulo: String = "Ferruna - Objetos"

const ITEMS = [
	[["nucleo", 30, 66, 2], ["cargamento", 112, 62, 2], ["caja", 248, 66, 2]],
	[["compuerta_inactivo", 50, 32, 2], ["compuerta_activo", 176, 32, 2]],
	[["panel_inactivo", 26, 70, 2], ["panel_activo", 100, 70, 2],
	 ["acceso_inactivo", 174, 70, 2], ["acceso_activo", 248, 70, 2]],
	[["ascensor", 7, 78, 2], ["lampara", 153, 70, 2],
	 ["senal", 211, 74, 2], ["indicador", 270, 82, 2]],
	[["tuberia", 14, 56, 2], ["tuberia_codo", 151, 56, 2], ["tuberia_t", 247, 56, 2],
	 ["tuberia", 100, 124, 1], ["tuberia_t", 148, 124, 1], ["tuberia", 164, 124, 1], ["tuberia_codo", 212, 124, 1]],
]
const LABELS = [
	[["Nucleo", 9, 52, 74], ["Cargamento", 105, 52, 110], ["Caja", 235, 52, 70]],
	[["Cerrada", 50, 26, 96], ["Abierta", 176, 26, 96]],
	[["Panel apag.", 7, 59, 70], ["Panel activo", 81, 59, 70],
	 ["Acceso apag.", 155, 59, 70], ["Acceso activo", 229, 59, 70]],
	[["Plataforma", 12, 64, 120], ["Lampara", 140, 59, 58],
	 ["Senal", 200, 59, 52], ["Indicador", 254, 59, 62]],
	[["Tramo", 14, 47, 96], ["Codo", 135, 47, 64], ["Union T", 230, 47, 64],
	 ["Ejemplo de empalme (1x)", 80, 114, 160]],
]


func _ready() -> void:
	super._ready()
	for item in ITEMS[pagina]:
		var sprite := Sprite2D.new()
		sprite.name = "Ferruna_" + item[0]
		sprite.texture = load("res://assets/ferruna_objetos/ferruna_%s.png" % item[0])
		sprite.centered = false
		sprite.position = Vector2(item[1], item[2])
		sprite.scale = Vector2.ONE * item[3]
		add_child(sprite)


func help_text() -> String:
	return "Disenos visuales sin medidas finales"


func _draw() -> void:
	super._draw()
	var font := ThemeDB.fallback_font
	for entry in LABELS[pagina]:
		draw_string(font, Vector2(entry[1], entry[2]), entry[0], HORIZONTAL_ALIGNMENT_CENTER,
			entry[3], 9, Color("f1dfb1"))
