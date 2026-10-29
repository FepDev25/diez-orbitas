# Fondos aprobados; desplazamiento cuantizado recibido del visor o de la sala.
extends Node2D

const PARTS = ["Atmosfera", "Caverna", "Industria", "Cristales", "Marco"]
const TEXTURES = [
	[preload("res://assets/ferruna_fondos/mineral_atmosfera.png"),
	preload("res://assets/ferruna_fondos/mineral_caverna.png"),
	preload("res://assets/ferruna_fondos/mineral_industria.png"),
	preload("res://assets/ferruna_fondos/mineral_cristales.png"),
	preload("res://assets/ferruna_fondos/mineral_marco.png")],
	[preload("res://assets/ferruna_fondos/industrial_atmosfera.png"),
	preload("res://assets/ferruna_fondos/industrial_caverna.png"),
	preload("res://assets/ferruna_fondos/industrial_industria.png"),
	preload("res://assets/ferruna_fondos/industrial_cristales.png"),
	preload("res://assets/ferruna_fondos/industrial_marco.png")],
]
var planes: Array[Parallax2D] = []
var depot := false
var frame_enabled := true
var view_offset := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for index in range(5):
		var plane = Parallax2D.new()
		plane.name = PARTS[index]
		# El caller proporciona el desplazamiento (demo o cámara de la sala).
		# Redondeamos antes de la repetición nativa para mantener píxeles enteros.
		plane.ignore_camera_scroll = true
		plane.scroll_scale = Vector2.ONE
		plane.repeat_size = Vector2(640, 0)
		plane.repeat_times = 2
		plane.z_index = [-50, -40, -30, -20, 5][index]
		var sprite = Sprite2D.new()
		sprite.name = "Imagen"
		sprite.centered = false
		plane.add_child(sprite)
		add_child(plane)
		planes.append(plane)
	set_variant(false)


func set_variant(is_depot: bool) -> void:
	depot = is_depot
	for index in range(5):
		planes[index].get_node("Imagen").texture = TEXTURES[1 if depot else 0][index]
	apply_offset(view_offset)
	set_frame_enabled(frame_enabled)


func factors() -> Array:
	# El cristal mineral acompaña a la roca; la lámpara industrial a su soporte.
	return [0.0, 0.125, 0.25, 0.25 if depot else 0.125, 0.5]


func apply_offset(value: float) -> void:
	view_offset = value
	var speeds = factors()
	for index in range(planes.size()):
		planes[index].scroll_offset = Vector2(-posmod(roundi(value * speeds[index]), 640), 0)


func set_frame_enabled(enabled: bool) -> void:
	frame_enabled = enabled
	if not planes.is_empty(): planes[4].visible = enabled
