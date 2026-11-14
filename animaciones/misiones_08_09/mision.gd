extends Node2D

signal mission_completed(result: Dictionary)

@export_enum("Tierra Silente", "Última Brasa") var mundo := 0
const NICO = preload("res://scenes/nico_sala.tscn")
var nico: CharacterBody2D
var dialogo := ""
var dialogo_restante: Array[String] = []
var fase := 0
var enemigos := [true, true]
var piezas := [true, true]
var capturado := false
var terminado := false
var reloj := 0.0
var viento := 0.0
var last_shot := Vector2.ZERO
var last_end := Vector2.ZERO
var flash := 0.0
var hud: Label
var texto: Label
var obstaculo: StaticBody2D

func _ready() -> void:
	var suelo := StaticBody2D.new()
	var forma := CollisionShape2D.new()
	var caja := RectangleShape2D.new()
	caja.size = Vector2(960, 24)
	forma.shape = caja
	forma.position = Vector2(480, 172)
	suelo.add_child(forma)
	add_child(suelo)
	obstaculo = StaticBody2D.new()
	var bloque := CollisionShape2D.new()
	var bloque_forma := RectangleShape2D.new()
	bloque_forma.size = Vector2(16, 32)
	bloque.shape = bloque_forma
	bloque.position = Vector2(310, 144)
	obstaculo.add_child(bloque)
	add_child(obstaculo)
	nico = NICO.instantiate()
	nico.position = Vector2(36, 160)
	add_child(nico)
	var camara := Camera2D.new()
	camara.position = Vector2(0, -70)
	camara.limit_left = 0
	camara.limit_top = 0
	camara.limit_right = 960
	camara.limit_bottom = 180
	nico.add_child(camara)
	var capa := CanvasLayer.new()
	add_child(capa)
	hud = Label.new()
	hud.position = Vector2(5, 3)
	hud.add_theme_font_size_override("font_size", 9)
	capa.add_child(hud)
	texto = Label.new()
	texto.position = Vector2(6, 118)
	texto.size = Vector2(308, 58)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.add_theme_font_size_override("font_size", 10)
	capa.add_child(texto)
	mostrar(["TIERRA SILENTE: Vorrek roba agua a los refugios." if mundo == 0 else "ÚLTIMA BRASA: Krann roba aire y alimentos.", "Flechas mover/saltar; A dispara; S corre; D habla; R reinicia."])

func mostrar(lineas: Array[String]) -> void:
	dialogo_restante = lineas.duplicate()
	siguiente_dialogo()

func siguiente_dialogo() -> void:
	if dialogo_restante.is_empty():
		dialogo = ""
		nico.active = true
	else:
		dialogo = dialogo_restante.pop_front()
		nico.active = false
		nico.clear_input()
	texto.text = dialogo + ("  [D]" if dialogo != "" else "")

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_R:
		get_tree().reload_current_scene()
	elif event.keycode == KEY_D:
		if dialogo != "":
			siguiente_dialogo()
		else:
			interactuar()
		get_viewport().set_input_as_handled()

func interactuar() -> void:
	var x: float = nico.position.x
	if absf(x - 100) < 30:
		if mundo == 0:
			mostrar(["Ada: Esta foto es de antes de la conquista. Vorrek robó nuestros filtros.", "Ada: ¿De qué Tierra vienes? Nico: De la que aún cobra impuestos por los cráteres."])
		else:
			mostrar(["Tera: Krann intercepta el aire y la comida de nuestras caravanas.", "Tera: Un depósito de aire vale más que una corona. Nico: Mi banco discreparía."])
	elif absf(x - 310) < 35 and fase == 0:
		fase = 1
		obstaculo.queue_free()
		mostrar(["Retiras los escombros marcados; el paso queda abierto." if mundo == 0 else "Retiras la barrera del depósito de emergencia."])
	elif x > 800 and not piezas.has(true) and not capturado:
		capturado = true
		mostrar(["Vorrek queda detenido. Devuelve los filtros al refugio." if mundo == 0 else "Krann se rinde: será entregado a la justicia local.", "Recupera los suministros con D junto al cargamento."])
	elif x > 800 and capturado and not terminado:
		terminado = true
		var resultado := {"mission": 8 if mundo == 0 else 9, "complete": true, "criminal_captured": true, "supplies_restored": true, "mimesis_chart": mundo == 1}
		mostrar(["Filtros restituidos. La Tierra de Nico sigue libre, pese a sus deudas." if mundo == 0 else "Tera entrega una carta estelar hacia Mímesis, hallada en una nave abandonada.", "Contrato resuelto. Salida disponible para integración."])
		mission_completed.emit(resultado)

func fire_shot(direction: int) -> void:
	var inicio := nico.global_position + Vector2(direction * 12, -25)
	var alcance: float = nico.shot_length
	last_shot = inicio
	last_end = inicio + Vector2(direction * alcance, 0)
	flash = 0.1
	for i in 2:
		var ex: float = 445.0 + i * 130.0
		if enemigos[i] and absf(inicio.y - 139.0) < 20 and (ex - inicio.x) * direction > 0 and absf(ex - inicio.x) <= alcance:
			enemigos[i] = false
			last_end.x = ex
			return
	if reloj_phase() == 2 and not enemigos.has(true):
		for i in 2:
			var px: float = 820.0 + i * 42.0
			if piezas[i] and absf(inicio.y - 135.0) < 22 and (px - inicio.x) * direction > 0 and absf(px - inicio.x) <= alcance:
				piezas[i] = false
				last_end.x = px
				break

func reloj_phase() -> int:
	return int(fmod(reloj, 5.0)) / 2 if fmod(reloj, 5.0) < 4.0 else 2

func _physics_process(delta: float) -> void:
	if dialogo == "":
		reloj += delta
		if mundo == 1 and fmod(reloj, 6.0) < 1.5 and nico.is_on_floor():
			nico.position.x -= 20.0 * delta
		for i in 2:
			if enemigos[i] and absf(nico.position.x - (445.0 + i * 130.0)) < 18:
				nico.receive_hit()
		if not piezas.has(false) or piezas.has(true):
			if nico.position.x > 760 and not enemigos.has(true) and reloj_phase() == 1:
				nico.receive_hit()
	nico.position.x = clampf(nico.position.x, 8, 948)
	flash = maxf(0, flash - delta)
	var jefe := "derrotado" if not piezas.has(true) else ("VULNERABLE" if reloj_phase() == 2 else ("ATAQUE" if reloj_phase() == 1 else "prepara"))
	hud.text = "%s   VIDA %d\n%s" % ["TIERRA SILENTE" if mundo == 0 else "ÚLTIMA BRASA", nico.health, "R: reintentar" if nico.health <= 0 else "D: interactuar  |  Jefe: " + jefe]
	queue_redraw()

func _draw() -> void:
	var cielo := Color("414d59") if mundo == 0 else Color("754e45")
	var fondo := Color("29353e") if mundo == 0 else Color("49383a")
	draw_rect(Rect2(0, 0, 960, 180), cielo)
	for i in 24:
		var altura := 30 + (i * 31 % 78)
		draw_rect(Rect2(i * 42, 160 - altura, 30, altura), fondo)
		if mundo == 0:
			draw_rect(Rect2(i * 42 + 8, 160 - altura + 8, 3, 10), Color("81939a"))
		else:
			draw_line(Vector2(i * 42, 160 - altura), Vector2(i * 42 + 30, 160), Color("b57c60"), 2)
	draw_rect(Rect2(0, 160, 960, 20), Color("403e3e") if mundo == 0 else Color("76564c"))
	draw_rect(Rect2(90, 126, 20, 34), Color("7ea9ab"))
	draw_string(ThemeDB.fallback_font, Vector2(85, 122), "ADA" if mundo == 0 else "TERA", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
	if fase == 0:
		draw_rect(Rect2(302, 128, 16, 32), Color("d49e57"))
		draw_string(ThemeDB.fallback_font, Vector2(292, 122), "D", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
	for i in 2:
		if enemigos[i]:
			var x := 445.0 + i * 130
			draw_rect(Rect2(x - 10, 130, 20, 25), Color("a85c54"))
			draw_rect(Rect2(x - 4, 135, 8, 3), Color("f6d385"))
	draw_rect(Rect2(805, 120, 72, 40), Color("645962") if mundo == 0 else Color("59483d"))
	for i in 2:
		if piezas[i]:
			draw_rect(Rect2(816 + i * 42, 130, 9, 10), Color("f5ca71") if reloj_phase() == 2 and not enemigos.has(true) else Color("6b9ab7"))
	if flash > 0:
		draw_line(last_shot, last_end, Color("fff09c"), 2)
