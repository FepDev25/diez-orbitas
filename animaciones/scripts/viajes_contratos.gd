extends Node2D

## Escena aislada: configurar antes de añadir al árbol; el anfitrión decide la transición.
signal viaje_terminado(contrato: int, resultado: Dictionary)

const SHIP = preload("res://assets/cuota37/cuota37.tres")
const ASTEROIDS = preload("res://assets/espacio/restos_orbitales.png")
const PLANETS = preload("res://assets/viajes_contratos/planetas.png")
const ENCOUNTERS = preload("res://assets/viajes_contratos/encuentros.png")
const DURACION := 14.0
const MUNDOS := {2: "HELÍADE", 3: "NOCTURNA", 4: "CINERIA", 5: "NEOTERA", 6: "BREVÍA", 7: "DOMINIO ÁUREO", 8: "TIERRA SILENTE", 9: "ÚLTIMA BRASA", 10: "MÍMESIS"}
const COLORES := {2: "d5ac72", 3: "8d779f", 4: "a96a58", 5: "70c8ce", 6: "b6cf9c", 7: "beaa6c", 8: "7e9a9d", 9: "ba795f", 10: "a4b1ca"}
const RADIO := {
	2: ["ENA: Una señal musical altera la navegación.", "NICO: La sirena no acepta peticiones."],
	3: ["MERCANTE: ¡SOS! Nos persiguen piratas.", "MERCANTE: Gracias. Podemos continuar."],
	4: ["ENA: Nave sin identificación. ¡Emboscada!", "ENA: La ruta se filtró desde la Oficina."],
	5: ["BANCO: Iniciando embargo de La Cuota 37.", "NICO: Qué detalle. La nave no opina igual."],
	6: ["BIXO: En Brevía una vida dura hasta diez años.", "BIXO: Tu deuda es más vieja que sus civilizaciones."],
	7: ["OFICINA: Prioridad máxima. No pregunte la fuente.", "NICO: Eso no inspira ninguna confianza."],
	8: ["RADIOS: ¡Auxilio! ... ¡Aquí también, auxilio!", "NICO: Abriré paso entre la chatarra."],
	9: ["ENA: Campo de asteroides. Hay una señal débil.", "RADIO: ...auxilio... ¿alguien recibe...?"],
	10: ["ENA (CANAL OCULTO): Nico, no confíes en...", "VOZ COPIADA: ...continúa. Te estamos esperando."]
}

@export_range(2, 10) var contrato := 2
var ship: AnimatedSprite2D
var keys: Dictionary = {}
var time := 0.0
var health := 3
var invulnerable := 0.0
var obstacles: Array[Vector2] = []
var pirates: Array[Vector2] = []
var shots: Array[Vector2] = []
var enemy_shots: Array[Vector2] = []
var enemy_cooldown := 0.0
var cooldown := 0.0
var decision := "" # vacío = elección pendiente; ayudar / seguir
var incidente_atendido := false
var incidente_resultado := "sin_respuesta"
var done := false

func _ready() -> void:
	assert(MUNDOS.has(contrato), "Viaje disponible solo para contratos 2–10")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ship = AnimatedSprite2D.new()
	ship.sprite_frames = SHIP
	ship.centered = false
	ship.offset = Vector2(-40, -16)
	ship.play("cruise")
	add_child(ship)
	reset_trip()

func reset_trip() -> void:
	time = 0.0
	health = 3
	invulnerable = 0.0
	cooldown = 0.0
	enemy_cooldown = 1.5
	done = false
	decision = "" if contrato == 3 else "ninguna"
	incidente_atendido = false
	incidente_resultado = "sin_respuesta"
	ship.position = Vector2(72, 90)
	ship.modulate = Color.WHITE
	keys.clear()
	shots.clear()
	enemy_shots.clear()
	pirates.clear()
	obstacles.clear()
	if contrato in [2, 4, 8, 9, 10]:
		obstacles = [Vector2(400, 58), Vector2(620, 102), Vector2(840, 135), Vector2(1060, 72), Vector2(1280, 120), Vector2(1500, 58), Vector2(1720, 110)]

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo:
		return
	if event.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		keys[event.keycode] = event.pressed
	elif event.pressed and event.keycode == KEY_R:
		reset_trip()
	elif event.pressed and event.keycode == KEY_D and contrato in [5, 6, 7] and not done:
		if not incidente_atendido:
			incidente_atendido = true
			incidente_resultado = {5: "control_manual", 6: "aviso_enviado", 7: "senal_registrada"}[contrato]
	elif event.pressed and contrato == 3 and decision == "":
		if event.keycode == KEY_A:
			decision = "ayudar"
			pirates = [Vector2(270, 60), Vector2(290, 90), Vector2(270, 120)]
		elif event.keycode == KEY_D:
			decision = "seguir"
	elif event.pressed and event.keycode == KEY_A and decision == "ayudar" and cooldown <= 0 and not done:
		shots.append(ship.position + Vector2(24, 0))
		cooldown = 0.25
	get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		keys.clear()

func _physics_process(delta: float) -> void:
	if done:
		return
	# El SOS espera una elección explícita; no se pierde tiempo mientras se lee.
	if contrato == 3 and decision == "":
		queue_redraw()
		return
	time += delta
	invulnerable = maxf(0, invulnerable - delta)
	cooldown = maxf(0, cooldown - delta)
	var direction := Vector2(int(keys.get(KEY_RIGHT, false)) - int(keys.get(KEY_LEFT, false)), int(keys.get(KEY_DOWN, false)) - int(keys.get(KEY_UP, false)))
	var speed := 110.0 if contrato == 5 and incidente_atendido else 90.0
	ship.position += direction.normalized() * speed * delta
	if contrato == 2:
		# Pulsos legibles de deriva; no invierte ni bloquea los controles.
		ship.position.y += sin(time * 1.6) * 30.0 * delta
	ship.position = ship.position.clamp(Vector2(32, 40), Vector2(288, 150))
	for i in range(obstacles.size()):
		obstacles[i].x -= 145.0 * delta
		if invulnerable <= 0 and absf(obstacles[i].x - ship.position.x) < 22 and absf(obstacles[i].y - ship.position.y) < 15:
			health -= 1
			invulnerable = 1.0
			if health <= 0:
				reset_trip()
				return
	for i in range(shots.size() - 1, -1, -1):
		shots[i].x += 220.0 * delta
		var hit := false
		for j in range(pirates.size() - 1, -1, -1):
			if shots[i].distance_to(pirates[j]) < 12:
				pirates.remove_at(j)
				hit = true
				break
		if hit or shots[i].x > 320:
			shots.remove_at(i)
	if not pirates.is_empty():
		enemy_cooldown -= delta
		if enemy_cooldown <= 0:
			enemy_shots.append(pirates[0] + Vector2(-10, 0))
			enemy_cooldown = 1.5
	for i in range(enemy_shots.size() - 1, -1, -1):
		enemy_shots[i].x -= 100.0 * delta
		if invulnerable <= 0 and absf(enemy_shots[i].x - ship.position.x) < 20 and absf(enemy_shots[i].y - ship.position.y) < 12:
			health -= 1
			invulnerable = 1.0
			enemy_shots.remove_at(i)
			if health <= 0:
				reset_trip()
				return
		elif enemy_shots[i].x < 0:
			enemy_shots.remove_at(i)
	ship.modulate = Color(1, 1, 1, 0.4) if invulnerable > 0 and int(invulnerable * 10) % 2 == 0 else Color.WHITE
	# Auxiliar exige despejar a los piratas, aunque termine el reloj normal.
	if time >= DURACION and (decision != "ayudar" or pirates.is_empty()):
		done = true
		viaje_terminado.emit(contrato, {"sos": decision, "casco": health, "incidente_atendido": incidente_atendido, "incidente_resultado": incidente_resultado})
	queue_redraw()

func _draw() -> void:
	var tint := Color(COLORES[contrato])
	draw_rect(Rect2(0, 0, 320, 180), Color("101927"))
	# Nebulosa por bandas pixeladas, con planeta específico de cada destino.
	for i in range(7):
		var band_y := 26 + i * 20
		var band_x := roundf(fposmod(260.0 - time * (2.0 + i * 0.3) + i * 47, 430.0)) - 110
		var haze := Color(tint.r * 0.25, tint.g * 0.25, tint.b * 0.25, 0.22)
		for j in range(5):
			draw_rect(Rect2(band_x + j * 19, band_y + absi(j - 2) * 2, 23, 2 + (2 - absi(j - 2)) * 2), haze)
	var index := contrato - 2
	draw_texture_rect_region(PLANETS, Rect2(220, 46, 96, 96), Rect2((index % 3) * 96, (index / 3) * 96, 96, 96))
	for i in range(45):
		var x := fposmod(float(i * 79) - time * float(5 + i % 3 * 5), 320.0)
		var y := float(27 + (i * 47) % 137)
		draw_rect(Rect2(roundf(x), y, 1 + i % 2, 1), tint)
	for i in range(obstacles.size()):
		var pos := obstacles[i].round()
		if contrato in [4, 10]:
			var cell := 2 if contrato == 4 else 1
			draw_texture_rect_region(ENCOUNTERS, Rect2(pos - Vector2(16, 12), Vector2(32, 24)), Rect2(cell * 32, 0, 32, 24))
		elif contrato == 8:
			draw_texture_rect_region(ENCOUNTERS, Rect2(pos - Vector2(16, 12), Vector2(32, 24)), Rect2(96, 0, 32, 24))
		else:
			draw_texture_rect_region(ASTEROIDS, Rect2(pos - Vector2(12, 12), Vector2(24, 24)), Rect2((i % 4) * 24, 0, 24, 24))
	for pirate in pirates:
		draw_texture_rect_region(ENCOUNTERS, Rect2(pirate.round() - Vector2(16, 12), Vector2(32, 24)), Rect2(0, 0, 32, 24))
	if contrato == 2:
		# Dos anillos discretos representan la señal; no tapan obstáculos.
		var wave := fposmod(time * 18.0, 30.0)
		draw_arc(Vector2(315, 85), 12 + wave, 2.45, 3.8, 12, Color("c18ec8"), 1)
		draw_arc(Vector2(315, 85), 27 + wave, 2.45, 3.8, 12, Color("916caa"), 1)
	for shot in shots:
		draw_rect(Rect2(shot, Vector2(5, 2)), Color("f2cd6e"))
	for shot in enemy_shots:
		draw_rect(Rect2(shot, Vector2(4, 2)), Color("f17d72"))
	draw_rect(Rect2(0, 0, 320, 22), Color("171e20ee"))
	draw_string(ThemeDB.fallback_font, Vector2(5, 9), "RUMBO A %s | CASCO %d/3" % [MUNDOS[contrato], health], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("f2cd6e"))
	var radio: String = RADIO[contrato][1 if time >= 7 else 0]
	if incidente_atendido and contrato == 5:
		radio = "NICO: Control manual. La nave responde más rápido."
	elif incidente_atendido and contrato == 6:
		radio = "BIXO: Aviso de llegada enviado a Brevía."
	elif incidente_atendido and contrato == 7:
		radio = "ENA: Señal registrada. El origen sigue oculto."
	elif contrato == 6 and time >= 4 and time < 7:
		radio = "NICO: ¿Y cuánto tiempo lleva ahí mi deuda?"
	elif contrato == 3 and decision == "seguir":
		radio = "NICO: Seguimos la ruta. Suerte, mercante."
	elif contrato == 3 and decision == "ayudar" and not pirates.is_empty():
		radio = "NICO: Apartad las naves del mercante."
	draw_string(ThemeDB.fallback_font, Vector2(5, 18), radio, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d5dfd5"))
	var help := "FLECHAS: mover | R: reiniciar"
	if contrato in [5, 6, 7] and not incidente_atendido:
		var option: String = {5: "D: control manual (+velocidad)", 6: "D: enviar aviso de llegada", 7: "D: registrar señal"}[contrato]
		help = option + " | R: reiniciar"
	if contrato == 3 and decision == "":
		help = "SOS: A ayudar | D seguir viaje"
	elif contrato == 3 and decision == "ayudar" and not pirates.is_empty():
		help = "FLECHAS: mover | A: disparar | R: reiniciar"
	draw_string(ThemeDB.fallback_font, Vector2(5, 176), help, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("d5dfd5"))
