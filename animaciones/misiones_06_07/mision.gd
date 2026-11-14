extends Node2D
## Prototipo autónomo: sin autoload, persistencia ni modificación del banco.
signal mission_completed(result: Dictionary)
@export_enum("Brevía", "Dominio Áureo") var mission := 0
const FRAMES = preload("res://assets/nico_v2/nico_v2.tres")
const BREVIAN_ARCHIVE = preload("res://misiones_06_07/archivo_reloj_v1.png")
const DOMINION_SPEAKER = preload("res://misiones_06_07/altavoz_v1.png")
const LENGTH := 960.0
const BOSS_LEFT := 740.0
const BOSS_RIGHT := 830.0
const SHOT_RANGE := 130.0
var x := 24.0
var y := 148.0
var vy := 0.0
var facing := 1
var health := 3
var immunity := 0.0
var clock := 0.0
var shot_delay := 0.0
var flash := 0.0
var phase := 0 # 0 recorrido, 1 jefe, 2 resolución, 3 terminada
var boss_health := 3
var boss_clock := 0.0
var boss_x := 870.0
var alarm := false
var alarma_acceso_abierto := false
var alarma_panel_tiempo := 0.0
var enemy_health := 2
var enemy_dead := false
var talk: Array[String] = []
# Contexto opcional suministrado antes de _ready por el anfitrión.
var travel_context: Dictionary = {}
var result: Dictionary = {}
var sprite: AnimatedSprite2D
var camera: Camera2D
var hud: Label
var dialog: Label
var body: CharacterBody2D
var characters: ImageTexture
var scenery: ImageTexture
var plano_lejano: ImageTexture
var plano_medio: ImageTexture
var enemy_flash := 0.0
var boss_flash := 0.0
var blocked_flash := 0.0
var guard_x := 540.0
var guard2_x := 650.0
var guard2_health := 2
var miro_x := 270.0
var miro_huyendo := false
var miro_esperando := false
var credencial := false
var acceso_archivo := false
var archivo_tiempo := 0.0
var bolts: Array[Vector2] = []
var next_bolt := 0
const PLATFORMS := [Rect2(175, 116, 80, 8), Rect2(450, 114, 68, 8), Rect2(625, 120, 65, 8)]

func _ready() -> void:
	plano_lejano = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://misiones_06_07/plano_lejano_v1.png")))
	plano_medio = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://misiones_06_07/plano_medio_v1.png")))
	characters = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://misiones_06_07/personajes_idle_v1.png")))
	var scenery_name := "plaza_brevia_v1.png" if mission == 0 else "distrito_dominio_v1.png"
	scenery = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://misiones_06_07/" + scenery_name)))
	body = CharacterBody2D.new()
	body.position = Vector2(x, y)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(14, 38)
	collision.shape = shape
	collision.position.y = -19
	body.add_child(collision)
	add_child(body)
	add_platform(Rect2(0, 148, LENGTH, 32), false)
	for platform in PLATFORMS: add_platform(platform, true)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = FRAMES
	sprite.centered = false
	sprite.offset = Vector2(-16, -48)
	add_child(sprite)
	sprite.play("idle")
	camera = Camera2D.new()
	camera.position_smoothing_enabled = false
	add_child(camera)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(5, 3)
	hud.add_theme_font_size_override("font_size", 8)
	hud.add_theme_color_override("font_shadow_color", Color.BLACK)
	hud.add_theme_constant_override("shadow_offset_x", 1)
	hud.add_theme_constant_override("shadow_offset_y", 1)
	layer.add_child(hud)
	dialog = Label.new()
	dialog.position = Vector2(5, 150)
	dialog.size = Vector2(310, 28)
	dialog.add_theme_font_size_override("font_size", 8)
	dialog.add_theme_color_override("font_shadow_color", Color.BLACK)
	dialog.add_theme_constant_override("shadow_offset_x", 1)
	dialog.add_theme_constant_override("shadow_offset_y", 1)
	dialog.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layer.add_child(dialog)
	var intro: Array[String]
	if mission == 0:
		intro = ["BREVÍA · Sela: Tengo nueve años. Fui aprendiz durante mi juventud.", "Sela: Miro huye con una credencial. Acércate y usa D; abre el archivo.", "Sela: Su custodio protege los expedientes; tráelos de vuelta."]
		if travel_context.get("incidente_resultado", "") == "aviso_enviado":
			intro.append("Sela: Recibimos el aviso de Bixo. Ya esperábamos tu llegada.")
	else:
		intro = ["DOMINIO ÁUREO · Orden: captura a Lía Orsen. No preguntes la fuente.", "Radio clandestina: Las cámaras alertan a la guardia y cierran el archivo. D en la consola lo reabre."]
		if travel_context.get("incidente_resultado", "") == "senal_registrada":
			intro.append("Ena: Guardé la señal del viaje. Su origen sigue oculto.")
	say(intro)
	update_view()

func add_platform(rect: Rect2, one_way: bool) -> void:
	var platform := StaticBody2D.new()
	platform.position = rect.position + rect.size / 2
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	collision.one_way_collision = one_way
	platform.add_child(collision)
	add_child(platform)

func say(lines: Array[String]) -> void:
	talk = lines.duplicate()
	update_view()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode == KEY_R:
		get_tree().reload_current_scene()
		return
	if event.keycode == KEY_D:
		interact()
		return
	if not talk.is_empty() or phase == 3: return
	if event.keycode == KEY_UP and (body.is_on_floor() or y >= 147.9):
		vy = -200.0
	if event.keycode == KEY_A:
		shoot()

func interact() -> void:
	if not talk.is_empty():
		talk.pop_front()
		update_view()
		return
	if mission == 0 and phase == 0 and miro_huyendo and not credencial and miro_x < 730 and absf(x - miro_x) < 30 and absf(y - 148.0) < 24:
		credencial = true
		acceso_archivo = true
		say(["Nico: Recuperé su credencial. El acceso al archivo está abierto."])
	elif mission == 0 and phase == 0 and not acceso_archivo and x >= 680 and absf(y - 148.0) < 24:
		if archivo_tiempo <= 0:
			archivo_tiempo = 2.5
			say(["Nico: Sin credencial, abriré el panel. Tarda unos segundos."])
	elif mission == 1 and phase == 0 and alarm and not alarma_acceso_abierto and x >= 680 and absf(y - 148.0) < 24:
		if alarma_panel_tiempo <= 0:
			alarma_panel_tiempo = 2.5
			say(["Nico: La alarma cerró el archivo. La consola abrirá el acceso."])
	elif phase == 2 and absf(x - 875.0) <= 32.0 and absf(y - 148.0) < 24.0:
		finish_mission()
	elif phase == 0 and x < 95:
		if mission == 0: say(["Sela: Un año robado no es una cifra; es una familia sin raciones."])
		else: say(["Radio: Aquí todos somos libres de repetir al Líder.", "Nico: La palabra libre está haciendo demasiado trabajo."])

func shoot() -> void:
	if shot_delay > 0.0: return
	shot_delay = 0.42
	flash = 0.12
	# El trazo sale 25 px sobre los pies; en Dominio debe cruzar la silueta.
	var guard_height_ok := mission != 1 or (y - 25.0 >= 100.0 and y - 25.0 <= 148.0)
	var guard_range := SHOT_RANGE if mission == 1 else 145.0
	if phase == 0 and guard_height_ok and not enemy_dead and absf(x - guard_x) < guard_range and signf(guard_x - x) == facing:
		enemy_health -= 1
		enemy_flash = 0.18
		if enemy_health <= 0: enemy_dead = true
	elif phase == 0 and mission == 1 and guard_height_ok and guard2_health > 0 and absf(x - guard2_x) < guard_range and signf(guard2_x - x) == facing:
		guard2_health -= 1
	var boss_in_line := phase == 1 and x >= BOSS_LEFT and x <= BOSS_RIGHT and boss_x - x <= SHOT_RANGE and facing == 1 and absf(y - 148.0) <= 10.0
	if boss_in_line and boss_clock >= 2.0:
		boss_health -= 1
		boss_flash = 0.18
		boss_clock = 0.0
		next_bolt = 0
		if boss_health <= 0:
			phase = 2
			bolts.clear()
			if mission == 0: say(["Miro: ¡Los registros son míos!", "Nico: Robaste herencias y raciones. Miro, quedas detenido.", "D junto al archivo para devolver los expedientes."])
			else: say(["Lía: El expediente es falso. Copié pruebas, no destruí archivos.", "Lía: Tres cortes; un identificador, varias personas. Debo salir de aquí.", "D junto a Lía para proteger su huida."])
	elif boss_in_line:
		blocked_flash = 0.15

func finish_mission() -> void:
	phase = 3
	if mission == 0:
		result = {"mission": 6, "completed": true, "miro_captured": true, "records_returned": true}
		say(["Sela: Los expedientes vuelven al archivo. Las familias recuperarán sus raciones.", "Nico: Mi deuda ha vivido más que vuestras generaciones. No debería ser normal.", "Contrato resuelto. R reinicia."])
	else:
		result = {"mission": 7, "completed": true, "lia_escaped": true, "evidence_copied": true, "delivery_refused": true}
		say(["Nico: No voy a entregarte. Sal por el conducto.", "Ena: La orden vino de Rusk, fuera del circuito ordinario.", "Rusk: Si no la entregas, cancelaré tu licencia y embargaré la nave.", "Contrato rechazado; Lía escapa con las copias. R reinicia."])
	mission_completed.emit(result.duplicate(true))

func gate_is_closed(gate: float) -> bool:
	return fmod(clock + gate / 100.0, 4.0) < 1.8

func gate_limit(from_x: float, to_x: float, gate: float) -> float:
	if not gate_is_closed(gate): return to_x
	# El cuerpo tiene 14 px de ancho; permite retroceder si la puerta se cierra encima.
	if from_x <= gate - 10.0 and to_x > gate - 10.0: return gate - 10.0
	if from_x >= gate + 10.0 and to_x < gate + 10.0: return gate + 10.0
	return to_x

func camera_detects(camera_x: float) -> bool:
	if fmod(clock, 4.0) >= 2.0: return false
	# El cono dibujado va de (camera_x, 78) hasta ±63 en y=148.
	var bottom := minf(y, 148.0)
	if bottom < 78.0 or y - 38.0 > 148.0: return false
	var half_width := (bottom - 78.0) * 63.0 / 70.0
	return absf(x - camera_x) <= half_width + 7.0

func _physics_process(delta: float) -> void:
	clock += delta
	immunity = maxf(0.0, immunity - delta)
	shot_delay = maxf(0.0, shot_delay - delta)
	flash = maxf(0.0, flash - delta)
	enemy_flash = maxf(0.0, enemy_flash - delta)
	boss_flash = maxf(0.0, boss_flash - delta)
	blocked_flash = maxf(0.0, blocked_flash - delta)
	if talk.is_empty() and phase != 3:
		var move := int(Input.is_key_pressed(KEY_RIGHT)) - int(Input.is_key_pressed(KEY_LEFT))
		if move != 0: facing = move
		var next_x := clampf(x + move * (112.0 if Input.is_key_pressed(KEY_S) else 64.0) * delta, 8.0, LENGTH - 8.0)
		# La arena frontal impide rodear proyectiles que solo salen hacia la izquierda.
		if phase == 1: next_x = clampf(next_x, BOSS_LEFT, BOSS_RIGHT)
		# Puertas temporizadas de Brevía: bloquean solo durante parte del ciclo.
		if mission == 0 and phase == 0:
			for gate in [300.0, 410.0]:
				next_x = gate_limit(x, next_x, gate)
			if not acceso_archivo: next_x = minf(next_x, 728.0)
			if archivo_tiempo > 0:
				archivo_tiempo = maxf(0.0, archivo_tiempo - delta)
				if archivo_tiempo == 0: acceso_archivo = true
		if mission == 1 and phase == 0 and alarm and not alarma_acceso_abierto:
			next_x = minf(next_x, 728.0)
			if alarma_panel_tiempo > 0:
				alarma_panel_tiempo = maxf(0.0, alarma_panel_tiempo - delta)
				if alarma_panel_tiempo == 0: alarma_acceso_abierto = true
		body.position = Vector2(x, y)
		body.velocity = Vector2((next_x - x) / delta, vy + 500.0 * delta)
		body.move_and_slide()
		x = body.position.x
		y = body.position.y
		vy = body.velocity.y
		if mission == 1 and phase == 0 and (camera_detects(348.0) or camera_detects(632.0)):
			alarm = true
		if mission == 0 and phase == 0:
			if x > 150: miro_huyendo = true
			if miro_huyendo:
				var next_miro := minf(770.0, miro_x + 90.0 * delta)
				for gate in [300.0, 410.0]: next_miro = gate_limit(miro_x, next_miro, gate)
				miro_esperando = next_miro <= miro_x and miro_x < 770.0
				miro_x = next_miro
		if phase == 0 and mission == 1 and alarm and not enemy_dead:
			guard_x = move_toward(guard_x, clampf(x, 430.0, 650.0), 27.0 * delta)
		if phase == 0 and mission == 1 and alarm and guard2_health > 0:
			guard2_x = move_toward(guard2_x, clampf(x, 570.0, 720.0), 23.0 * delta)
		if phase == 0 and not enemy_dead and absf(x - guard_x) < 19 and y > 120 and (mission == 0 or alarm):
			damage()
		if phase == 0 and mission == 1 and guard2_health > 0 and alarm and absf(x - guard2_x) < 19 and y > 120:
			damage()
		if phase == 0 and x >= 740:
			phase = 1
			boss_clock = 0.0
			if mission == 0: say(["Miro huye al archivo. Su custodio bloquea el paso.", "Salta el pulso; al aterrizar, dispara cuando la barra sea dorada."])
			else: say(["Hadrik: La voz del Líder es la única permitida.", "Salta la ráfaga. Al aterrizar, dispara cuando baje el escudo y la barra sea dorada."])
		if phase == 1:
			boss_clock += delta
			if boss_clock >= 0.9 + next_bolt * 0.23 and next_bolt < (3 if mission == 1 else 1):
				bolts.append(Vector2(boss_x - 20, 135))
				next_bolt += 1
			if boss_clock >= 3.5:
				boss_clock = 0.0
				next_bolt = 0
		for i in range(bolts.size() - 1, -1, -1):
			bolts[i].x -= 115.0 * delta
			if absf(bolts[i].x - x) < 9 and absf(bolts[i].y - (y - 15)) < 14:
				bolts.remove_at(i)
				damage()
				break # damage() puede vaciar el resto al reiniciar.
			elif bolts[i].x < 0: bolts.remove_at(i)
	update_view()
	queue_redraw()

func damage() -> void:
	if immunity > 0.0: return
	health -= 1
	immunity = 1.2
	if health <= 0:
		health = 3
		x = 24.0 if phase == 0 else 740.0
		y = 148.0
		vy = 0.0
		boss_health = 3
		bolts.clear()
		next_bolt = 0
		say(["Nico: Necesito otra oportunidad. Punto de control restaurado."])

func update_view() -> void:
	if not is_instance_valid(sprite): return
	sprite.position = Vector2(round(x), round(y))
	sprite.flip_h = facing < 0
	sprite.modulate = Color(1, 0.45, 0.45) if immunity > 0.0 and int(immunity * 10) % 2 == 0 else Color.WHITE
	var moving := Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_RIGHT)
	var animation := "attack" if flash > 0 else ("jump" if not body.is_on_floor() and y < 147 else ("run" if moving and Input.is_key_pressed(KEY_S) and talk.is_empty() else "walk" if moving and talk.is_empty() else "idle"))
	if sprite.animation != animation: sprite.play(animation)
	camera.position = Vector2(clampf(round(x), 160, LENGTH - 160), 90)
	var boss_name := "Custodio" if mission == 0 else "Hadrik"
	var objective := "D: hablar · llegar al archivo" if phase == 0 else ("%s: %d · dorado = vulnerable" % [boss_name, boss_health] if phase == 1 else "D: resolver junto al archivo" if phase == 2 else "misión resuelta")
	if mission == 0 and phase == 0 and not acceso_archivo:
		if archivo_tiempo > 0: objective = "ABRIENDO ACCESO: %.1f s" % archivo_tiempo
		elif x >= 680: objective = "D: abrir panel del archivo"
		elif miro_huyendo and absf(x - miro_x) < 45: objective = "D cerca de Miro: credencial"
	if mission == 1 and phase == 0 and alarm and not alarma_acceso_abierto:
		if alarma_panel_tiempo > 0: objective = "ABRIENDO ACCESO: %.1f s" % alarma_panel_tiempo
		elif x >= 650: objective = "ALARMA: D en consola del archivo"
		else: objective = "ALARMA: acceso bloqueado"
	hud.text = "%s  ♥%d\n←→ mover  ↑ salto  S correr  A disparar  D hablar  R reiniciar\n%s" % ["BREVÍA" if mission == 0 else "DOMINIO ÁUREO", health, objective]
	dialog.text = (talk[0] + "  [D]") if not talk.is_empty() else ("Alarma activada" if alarm and phase == 0 else "")

func desplazamiento_fondo() -> Vector2i:
	var izquierda := clampf(x - 160.0, 0.0, 640.0)
	return Vector2i(roundi(izquierda * 0.15), roundi(izquierda * 0.35))

func _draw() -> void:
	var bg := Color("28354a") if mission == 0 else Color("292c33")
	var accent := Color("e9ae62") if mission == 0 else Color("d8b85f")
	if scenery: draw_texture(scenery, Vector2.ZERO)
	var desplazamiento := desplazamiento_fondo()
	for tile in range(-1, 3):
		draw_texture_rect_region(plano_lejano, Rect2(tile * 640 + desplazamiento.x, 0, 640, 100), Rect2(0, mission * 100, 640, 100))
		draw_texture_rect_region(plano_medio, Rect2(tile * 640 + desplazamiento.y, 0, 640, 100), Rect2(0, mission * 100, 640, 100))
	if mission == 0:
		for pos in [130, 565]:
			draw_texture(BREVIAN_ARCHIVE, Vector2(pos, 108))
	else:
		for pos in [130, 565]:
			draw_texture(DOMINION_SPEAKER, Vector2(pos, 108))
	for platform in PLATFORMS:
		draw_rect(platform, accent)
		draw_line(platform.position + Vector2(0, 2), platform.position + Vector2(platform.size.x, 2), bg, 1)
	if mission == 0 and phase == 0:
		if not acceso_archivo:
			draw_rect(Rect2(734, 90, 6, 58), Color("b87966"))
			draw_rect(Rect2(706, 122, 12, 18), Color("263e4a"))
			draw_rect(Rect2(708, 124, 8, 6), Color("e9ae62"))
		for gate in [300.0, 410.0]:
			var closed := gate_is_closed(gate)
			draw_rect(Rect2(gate - 3, 88 if closed else 132, 6, 60 if closed else 16), accent)
	if mission == 1:
		if phase == 0 and alarm and not alarma_acceso_abierto:
			draw_rect(Rect2(734, 90, 6, 58), Color("c77c5b"))
			draw_rect(Rect2(675, 122, 12, 18), Color("263e4a"))
			draw_rect(Rect2(677, 124, 8, 6), Color("e9ae62"))
		for camera_x in [348.0, 632.0]:
			draw_rect(Rect2(camera_x - 8, 70, 16, 8), accent)
			if fmod(clock, 4.0) < 2.0: draw_colored_polygon(PackedVector2Array([Vector2(camera_x,78), Vector2(camera_x - 63,148), Vector2(camera_x + 62,148)]), Color(1, 0.6, 0.2, 0.18))
	if mission == 0:
		draw_character(0, 75)
		if phase == 0:
			draw_character(1, miro_x)
			draw_string(ThemeDB.fallback_font, Vector2(miro_x - 18, 96), "ESPERA" if miro_esperando else "MIRO →", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color("fff1ca"))
	else:
		draw_character(6, 75)
	if not enemy_dead and phase == 0:
		draw_character(2 if mission == 0 else 3, guard_x, enemy_flash > 0)
	if mission == 1 and guard2_health > 0 and phase == 0: draw_character(3, guard2_x)
	if phase == 1:
		# Balizas: límites de la arena, no coberturas ni plataformas.
		for boundary in [BOSS_LEFT, BOSS_RIGHT + 10.0]:
			draw_rect(Rect2(boundary - 1, 139, 3, 9), Color("f3d48e"))
		draw_character(2 if mission == 0 else 4, boss_x, boss_flash > 0)
		if mission == 1 and boss_clock < 2.0:
			var shield_x := boss_x - 18 - 4 * sin(clock * 3.0)
			draw_rect(Rect2(shield_x, 112, 5, 31), Color.WHITE if blocked_flash > 0 else Color("83a8b7"))
		draw_rect(Rect2(boss_x - 15, 104, 30, 3), accent if boss_clock >= 2.0 else Color("61b5db"))
	for bolt in bolts: draw_rect(Rect2(bolt.x - 3, bolt.y - 2, 6, 4), Color("f16b52"))
	if phase >= 2:
		draw_character(1 if mission == 0 else 5, 875)
	if flash > 0:
		var end_x := x + facing * SHOT_RANGE
		if phase == 1 and facing == 1 and absf(y - 148.0) <= 10.0:
			end_x = minf(end_x, boss_x - 18)
		draw_line(Vector2(x + facing * 10, y - 25), Vector2(end_x, y - 25), Color("fff6b2"), 2)

func draw_character(index: int, at_x: float, hit := false) -> void:
	if characters:
		var frame := int(clock * 4) % 4
		draw_texture_rect_region(characters, Rect2(round(at_x) - 16, 100, 32, 48), Rect2((index * 4 + frame) * 32, 0, 32, 48), Color(2, 2, 2) if hit else Color.WHITE)
