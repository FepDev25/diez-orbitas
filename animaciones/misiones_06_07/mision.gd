extends Node2D
## Prototipo autónomo: sin autoload, persistencia ni modificación del banco.
signal mission_completed(result: Dictionary)
@export_enum("Brevía", "Dominio Áureo") var mission := 0
const FRAMES = preload("res://assets/nico_v2/nico_v2.tres")
const LENGTH := 960.0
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
var enemy_health := 2
var enemy_dead := false
var talk: Array[String] = []
var result: Dictionary = {}
var sprite: AnimatedSprite2D
var camera: Camera2D
var hud: Label
var dialog: Label

func _ready() -> void:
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
	layer.add_child(hud)
	dialog = Label.new()
	dialog.position = Vector2(5, 150)
	dialog.size = Vector2(310, 28)
	dialog.add_theme_font_size_override("font_size", 8)
	dialog.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layer.add_child(dialog)
	if mission == 0:
		say(["BREVÍA · Sela: Tengo nueve años. Fui aprendiz durante mi juventud.", "Sela: Miro robó raciones y alteró herencias. Devuelve los expedientes."])
	else:
		say(["DOMINIO ÁUREO · Orden: captura a Lía Orsen. No preguntes la fuente.", "Radio clandestina: Las cámaras alertan a la guardia. Los archivos cuentan otra historia."])
	update_view()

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
	if event.keycode == KEY_UP and y >= 148.0:
		vy = -200.0
	if event.keycode == KEY_A:
		shoot()

func interact() -> void:
	if not talk.is_empty():
		talk.pop_front()
		update_view()
		return
	if phase == 2 and x > 800:
		finish_mission()
	elif phase == 0 and x < 95:
		if mission == 0: say(["Sela: Un año robado no es una cifra; es una familia sin raciones."])
		else: say(["Radio: Aquí todos somos libres de repetir al Líder.", "Nico: La palabra libre está haciendo demasiado trabajo."])

func shoot() -> void:
	if shot_delay > 0.0: return
	shot_delay = 0.42
	flash = 0.12
	if phase == 0 and not enemy_dead and absf(x - 540) < 145 and signf(540 - x) == facing:
		enemy_health -= 1
		if enemy_health <= 0: enemy_dead = true
	if phase == 1 and absf(x - boss_x) < 145 and signf(boss_x - x) == facing and boss_clock >= 2.0:
		boss_health -= 1
		boss_clock = 0.0
		if boss_health <= 0:
			phase = 2
			if mission == 0: say(["Miro: ¡Los registros son míos!", "Nico: Robaste herencias y raciones. Miro, quedas detenido.", "D junto al archivo para devolver los expedientes."])
			else: say(["Lía: El expediente es falso. Copié pruebas, no destruí archivos.", "Lía: Tres cortes; un identificador, varias personas. Debo salir de aquí.", "D junto a Lía para proteger su huida."])

func finish_mission() -> void:
	phase = 3
	if mission == 0:
		result = {"mission": 6, "completed": true, "miro_captured": true, "records_returned": true}
		say(["Sela: Los expedientes vuelven al archivo. Las familias recuperarán sus raciones.", "Nico: Mi deuda ha vivido más que vuestras generaciones. No debería ser normal.", "Contrato resuelto. R reinicia."])
	else:
		result = {"mission": 7, "completed": true, "lia_escaped": true, "evidence_copied": true, "delivery_refused": true}
		say(["Nico: No voy a entregarte. Sal por el conducto.", "Ena: La orden vino de Rusk, fuera del circuito ordinario.", "Rusk: Si no la entregas, cancelaré tu licencia y embargaré la nave.", "Contrato rechazado; Lía escapa con las copias. R reinicia."])
	mission_completed.emit(result.duplicate(true))

func _physics_process(delta: float) -> void:
	clock += delta
	immunity = maxf(0.0, immunity - delta)
	shot_delay = maxf(0.0, shot_delay - delta)
	flash = maxf(0.0, flash - delta)
	if talk.is_empty() and phase != 3:
		var move := int(Input.is_key_pressed(KEY_RIGHT)) - int(Input.is_key_pressed(KEY_LEFT))
		if move != 0: facing = move
		var next_x := clampf(x + move * (112.0 if Input.is_key_pressed(KEY_S) else 64.0) * delta, 8.0, LENGTH - 8.0)
		# Puertas temporizadas de Brevía: bloquean solo durante parte del ciclo.
		if mission == 0 and phase == 0:
			for gate in [300.0, 410.0]:
				if fmod(clock + gate / 100.0, 4.0) < 1.8 and (x - gate) * (next_x - gate) <= 0.0:
					next_x = x
		x = next_x
		vy += 500.0 * delta
		y = minf(148.0, y + vy * delta)
		if y >= 148.0: vy = 0.0
		if mission == 1 and x > 285 and x < 410 and fmod(clock, 4.0) < 2.0:
			alarm = true
		if phase == 0 and not enemy_dead and absf(x - 540) < 19 and (mission == 0 or alarm):
			damage()
		if phase == 0 and x >= 740:
			phase = 1
			boss_clock = 0.0
			if mission == 0: say(["Miro huye entre los paneles. Su custodio bloquea el archivo.", "Esquiva el pulso; dispara cuando el indicador esté dorado."])
			else: say(["Hadrik: La voz del Líder es la única permitida.", "Esquiva su ráfaga; dispara cuando baje el escudo dorado."])
		if phase == 1:
			boss_clock += delta
			if boss_clock >= 1.0 and boss_clock < 1.35 and absf(x - boss_x) < 100 and y > 125: damage()
			if boss_clock >= 3.5: boss_clock = 0.0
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
		say(["Nico: Necesito otra oportunidad. Punto de control restaurado."])

func update_view() -> void:
	if not is_instance_valid(sprite): return
	sprite.position = Vector2(round(x), round(y))
	sprite.flip_h = facing < 0
	var moving := Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_RIGHT)
	var animation := "jump" if y < 148 else ("walk" if moving and talk.is_empty() else "idle")
	if sprite.animation != animation: sprite.play(animation)
	camera.position = Vector2(clampf(round(x), 160, LENGTH - 160), 90)
	var objective := "D: hablar · llegar al archivo" if phase == 0 else ("jefe: %d · dorado = vulnerable" % boss_health if phase == 1 else "D: resolver junto al archivo" if phase == 2 else "misión resuelta")
	hud.text = "%s  ♥%d\n←→ mover  ↑ salto  S correr  A disparar  D hablar  R reiniciar\n%s" % ["BREVÍA" if mission == 0 else "DOMINIO ÁUREO", health, objective]
	dialog.text = (talk[0] + "  [D]") if not talk.is_empty() else ("Alarma activada" if alarm and phase == 0 else "")

func _draw() -> void:
	var bg := Color("28354a") if mission == 0 else Color("292c33")
	var accent := Color("e9ae62") if mission == 0 else Color("d8b85f")
	draw_rect(Rect2(0, 0, LENGTH, 180), bg)
	for i in range(0, 16):
		var bx := i * 64.0
		draw_rect(Rect2(bx + 8, 35 + (i % 3) * 12, 43, 113), Color("3a4856") if mission == 0 else Color("45434a"))
		if mission == 0:
			draw_circle(Vector2(bx + 28, 65), 13, accent)
			draw_line(Vector2(bx + 28, 65), Vector2(bx + 28, 55), bg, 2)
			draw_line(Vector2(bx + 28, 65), Vector2(bx + 35, 68), bg, 2)
		else:
			draw_rect(Rect2(bx + 18, 48, 20, 35), accent)
			draw_line(Vector2(bx + 21, 58), Vector2(bx + 35, 58), bg, 2)
	draw_rect(Rect2(0, 148, LENGTH, 32), Color("695449") if mission == 0 else Color("55525a"))
	if mission == 0 and phase == 0:
		for gate in [300.0, 410.0]:
			var closed := fmod(clock + gate / 100.0, 4.0) < 1.8
			draw_rect(Rect2(gate - 3, 88 if closed else 132, 6, 60 if closed else 16), accent)
	if mission == 1:
		draw_rect(Rect2(340, 70, 16, 8), accent)
		if fmod(clock, 4.0) < 2.0: draw_colored_polygon(PackedVector2Array([Vector2(348,78), Vector2(285,148), Vector2(410,148)]), Color(1, 0.6, 0.2, 0.18))
	if not enemy_dead and phase == 0:
		draw_rect(Rect2(532, 119, 16, 29), Color("c75f52") if mission == 0 or alarm else Color("777777"))
	if phase == 1:
		draw_rect(Rect2(boss_x - 14, 110, 28, 38), Color("a85048"))
		draw_rect(Rect2(boss_x - 15, 104, 30, 3), accent if boss_clock >= 2.0 else Color("61b5db"))
		if boss_clock >= 1.0 and boss_clock < 1.35: draw_rect(Rect2(boss_x - 100, 132, 100, 6), Color("f16b52"))
	if phase >= 2:
		draw_rect(Rect2(865, 116, 20, 32), accent)
	if flash > 0: draw_line(Vector2(x + facing * 10, y - 25), Vector2(x + facing * 130, y - 25), Color("fff6b2"), 2)
