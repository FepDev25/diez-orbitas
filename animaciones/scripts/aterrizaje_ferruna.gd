extends Node2D

const BACKDROP = preload("res://assets/espacio/aterrizaje_ferruna.png")
const SHIP = preload("res://assets/cuota37/cuota37.tres")
const LANDED_TEXTURE = preload("res://assets/cuota37/cuota37_static.png")
const DURATION := 5.0
var state: Dictionary = {}
var ship: AnimatedSprite2D
var landed_ship: Sprite2D
var elapsed := 0.0
var transitioning := false
var fade: ColorRect

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if get_tree().has_meta("aterrizaje_estado"):
		state = get_tree().get_meta("aterrizaje_estado")
		get_tree().remove_meta("aterrizaje_estado")
	ship = AnimatedSprite2D.new()
	ship.sprite_frames = SHIP
	ship.centered = false
	ship.offset = Vector2(-40, -16)
	ship.position = Vector2(-25, 44)
	ship.play("cruise")
	add_child(ship)
	landed_ship = Sprite2D.new()
	landed_ship.texture = LANDED_TEXTURE
	landed_ship.centered = false
	landed_ship.offset = Vector2(-24, -16)
	landed_ship.position = Vector2(145, 124)
	landed_ship.visible = false
	add_child(landed_ship)
	var overlay := CanvasLayer.new()
	overlay.layer = 10
	add_child(overlay)
	fade = ColorRect.new()
	fade.size = Vector2(320, 180)
	fade.color = Color(0, 0, 0, 0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(fade)

func _physics_process(delta: float) -> void:
	if transitioning: return
	elapsed += delta
	# La llegada conserva la misma escala 1× del sprite arcade aprobado.
	if elapsed < 2.4:
		var t = clampf(elapsed / 2.4, 0.0, 1.0)
		var eased = 1.0 - pow(1.0 - t, 2.0)
		ship.position = Vector2(lerpf(-25, 145, eased), lerpf(44, 103, eased)).round()
	elif elapsed < 3.5:
		var t = clampf((elapsed - 2.4) / 1.1, 0.0, 1.0)
		ship.position = Vector2(145, roundf(lerpf(103, 124, t)))
	else:
		ship.position = Vector2(145, 124)
		ship.pause()
		ship.visible = false
		landed_ship.visible = true
	fade.color.a = clampf((elapsed - 4.2) / 0.8, 0.0, 1.0)
	if elapsed >= DURATION:
		transitioning = true
		get_tree().set_meta("ferruna_desde_viaje", state)
		get_tree().set_meta("ferruna_fade_in", true)
		get_tree().call_deferred("change_scene_to_file", "res://scenes/ferruna_sala_01.tscn")
	queue_redraw()

func _draw() -> void:
	draw_texture(BACKDROP, Vector2.ZERO)
	if elapsed > 2.8 and elapsed < 4.0:
		var t = elapsed - 2.8
		for i in range(6):
			var dx = (16 + t * 20 + i * 4) * (-1 if i % 2 == 0 else 1)
			var y = 133.0 - fposmod(t * (12 + i * 2) + i * 4, 12.0)
			draw_rect(Rect2(roundf(145 + dx), roundf(y), 3, 2), Color("d6bf91"))
	draw_rect(Rect2(0, 0, 320, 20), Color("171e20df"))
	draw_string(ThemeDB.fallback_font, Vector2(5, 13), "FERRUNA  /  ACCESO A LA MINA", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("f2cd6e"))
