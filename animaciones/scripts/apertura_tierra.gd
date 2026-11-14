extends Node2D

## Escena independiente: el integrador puede sustituir el destino en el inspector.
@export_file("*.tscn") var destino: String = "res://scenes/oficina.tscn"

const NICO = preload("res://assets/nico_v2/nico_v2.tres")
const CALLE = preload("res://assets/apertura_tierra/calle_tierra.png")
const LINEAS = [
	["ANUNCIO", "¡El trimestre económico más\nprometedor en 200 años!"],
	["NICO", "Y ya van tres tiendas cerradas\nesta semana. Todo un récord."],
	["BANCO", "Su deuda familiar ha sido transferida\na sus descendientes aún inexistentes."],
	["NICO", "Ni siquiera existen y ya les\nestán cobrando intereses."],
	["OFERTA OGRC", "Cazarrecompensas. Contrato disponible.\nAdelanto inmediato al firmar."],
	["NICO", "¿Adelanto inmediato?\nBien. ¿Dónde firmo?"],
	["NICO", "Firmado. Que mis descendientes\nme perdonen cuando existan."]
]

var paso := 0
var saliendo := false
var persiana := 0.0
var error_salida := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var nico := AnimatedSprite2D.new()
	nico.name = "Nico"
	nico.sprite_frames = NICO
	nico.centered = false
	nico.offset = Vector2(-16, -48)
	nico.position = Vector2(138, 132)
	add_child(nico)
	nico.play("idle")

func _process(delta: float) -> void:
	if paso >= 1:
		persiana = minf(persiana + delta * 30.0, 60.0)
	queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_D or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
		get_viewport().set_input_as_handled()
		avanzar()

func avanzar() -> void:
	if saliendo:
		return
	if paso < LINEAS.size() - 1:
		paso += 1
		return
	if not ResourceLoader.exists(destino, "PackedScene"):
		error_salida = true
		return
	saliendo = true
	var resultado := get_tree().change_scene_to_file(destino)
	if resultado != OK:
		saliendo = false
		error_salida = true

func _draw() -> void:
	draw_texture(CALLE, Vector2.ZERO)
	# Persiana independiente para que el cierre se vea durante el diálogo.
	_text("TIENDA", Vector2(38, 56), 9, Color("fff0c8"))
	draw_rect(Rect2(16, 66, 86, persiana), Color("7f8383"))
	for y in range(0, int(persiana), 6):
		draw_line(Vector2(16, 66 + y), Vector2(101, 66 + y), Color("505c62"))
	# Los textos permanecen editables y traducibles fuera del fondo.
	_text("ECONOMÍA EN ALZA", Vector2(190, 43), 9, Color("a7e0d0"))
	_text("+ 200 AÑOS", Vector2(202, 58), 10, Color("f4d795"))
	_text("BANCO / OGRC", Vector2(216, 94), 8, Color("d6e9dd"))
	_text("FIRME AQUÍ", Vector2(221, 106), 8, Color("f4d795"))
	# Diálogo situado encima de la escena, con altura fija a resolución interna.
	draw_rect(Rect2(5, 137, 310, 39), Color("111b29"))
	draw_rect(Rect2(5, 137, 310, 39), Color("c2ae8b"), false, 1)
	_text(LINEAS[paso][0], Vector2(11, 147), 9, Color("edc778"))
	var lineas: PackedStringArray = LINEAS[paso][1].split("\n")
	for i in lineas.size():
		_text(lineas[i], Vector2(11, 158 + i * 10), 9, Color("f0eee2"))
	_text("D / ENTER >", Vector2(247, 173), 8, Color("edc778"))
	if error_salida:
		draw_rect(Rect2(33, 112, 254, 17), Color("622d36"))
		_text("Destino no disponible. Revise la escena.", Vector2(39, 124), 8, Color.WHITE)

func _text(texto: String, pos: Vector2, tamano: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano, color)
