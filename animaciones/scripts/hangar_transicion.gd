extends Node2D

const OFFICE = preload("res://assets/oficina/oficina_ogrc.png")
const SHIP = preload("res://assets/cuota37/cuota37.tres")
const STATIC_SHIP = preload("res://assets/cuota37/cuota37_static.png")
const BIXO = preload("res://assets/bixo/bixo.tres")
const DURATION := 5.0
const RESTING := Vector2(242, 107) # 690 en Oficina, con cámara limitada a x=608.
var state: Dictionary = {}
var returning := false
var elapsed := 0.0
var ship: AnimatedSprite2D
var stationary: Sprite2D
var fade: ColorRect
var transitioning := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if get_tree().has_meta("hangar_estado"):
		state = get_tree().get_meta("hangar_estado")
		get_tree().remove_meta("hangar_estado")
	returning = get_tree().get_meta("hangar_regreso", false)
	if get_tree().has_meta("hangar_regreso"): get_tree().remove_meta("hangar_regreso")
	var bixo := AnimatedSprite2D.new()
	bixo.sprite_frames = BIXO
	bixo.centered = false
	bixo.offset = Vector2(-16, -40)
	# Bixo se aparta de los motores durante las maniobras.
	bixo.position = Vector2(48, 144)
	add_child(bixo)
	bixo.play("idle")
	ship = AnimatedSprite2D.new()
	ship.sprite_frames = SHIP
	ship.centered = false
	ship.offset = Vector2(-40, -16)
	ship.scale = Vector2(3, 3)
	ship.position = Vector2(-130, -45) if returning else RESTING
	add_child(ship)
	ship.play("cruise")
	stationary = Sprite2D.new()
	stationary.texture = STATIC_SHIP
	stationary.centered = false
	stationary.offset = Vector2(-24, -16)
	stationary.scale = Vector2(3, 3)
	stationary.position = RESTING
	stationary.visible = not returning
	add_child(stationary)
	ship.visible = returning
	var overlay := CanvasLayer.new()
	overlay.layer = 10
	add_child(overlay)
	fade = ColorRect.new()
	fade.size = Vector2(320, 180)
	fade.color = Color(0, 0, 0, 1)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(fade)

func _physics_process(delta: float) -> void:
	if transitioning: return
	elapsed += delta
	if returning:
		if elapsed < 3.5:
			var t = clampf(elapsed / 3.5, 0.0, 1.0)
			var eased = 1.0 - pow(1.0 - t, 2.0)
			ship.position = Vector2(lerpf(-130, RESTING.x, eased), lerpf(-45, RESTING.y, eased)).round()
		else:
			ship.position = RESTING
			ship.visible = false
			ship.pause()
			stationary.visible = true
	else:
		if elapsed >= 0.8:
			stationary.visible = false
			ship.visible = true
			var t = clampf((elapsed - 0.8) / 3.6, 0.0, 1.0)
			var eased = t * t
			ship.position = Vector2(lerpf(RESTING.x, 490, eased), lerpf(RESTING.y, -90, eased)).round()
	var fade_in = 1.0 - clampf(elapsed / 0.4, 0.0, 1.0)
	var fade_out = clampf((elapsed - 4.4) / 0.6, 0.0, 1.0)
	fade.color.a = maxf(fade_in, fade_out)
	if elapsed >= DURATION:
		transitioning = true
		if returning:
			get_tree().set_meta("oficina_retorno", state)
			get_tree().set_meta("oficina_fade_in", true)
			get_tree().call_deferred("change_scene_to_file", "res://scenes/oficina.tscn")
		else:
			if int(state.get("campaign_contract", 1)) == 1:
				get_tree().set_meta("viaje_estado", state)
				get_tree().call_deferred("change_scene_to_file", "res://scenes/viaje_ferruna.tscn")
			else:
				get_tree().set_meta("campana_estado", state)
				get_tree().set_meta("campana_etapa", "viaje")
				get_tree().call_deferred("change_scene_to_file", "res://scenes/campana_anfitrion.tscn")
	queue_redraw()

func _draw() -> void:
	draw_texture(OFFICE, Vector2(-448, 0))
	# Polvo breve en la plataforma, sin alterar el arte de la nave.
	var active_dust = (returning and elapsed > 2.8 and elapsed < 4.0) or (not returning and elapsed > 0.8 and elapsed < 1.9)
	if active_dust:
		for i in range(6):
			var dx = (16 + fposmod(elapsed * 15 + i * 6, 38)) * (-1 if i % 2 == 0 else 1)
			var y = 141 - fposmod(elapsed * (9 + i) + i * 3, 12)
			draw_rect(Rect2(roundf(RESTING.x + dx), roundf(y), 3, 2), Color("d6c69d"))
	draw_rect(Rect2(0, 0, 320, 20), Color("171e20e8"))
	var title = "HANGAR / REGRESO A LA OFICINA" if returning else "HANGAR / DESPEGUE"
	draw_string(ThemeDB.fallback_font, Vector2(5, 13), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("f2cd6e"))
