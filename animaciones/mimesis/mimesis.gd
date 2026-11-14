extends Node2D
## Escena autocontenida: emitir finalizado al terminar el epílogo.
signal finalizado(resultado: Dictionary)

const NICO = preload("res://assets/nico_v2/nico_v2.tres")
const ROSTROS = [preload("res://assets/veyr_rusk/veyr_rusk.tres"), preload("res://assets/mara/mara.tres"), preload("res://assets/bixo/bixo.tres"), preload("res://assets/ena/ena.tres")]
const GUARDIA = preload("res://assets/guardia/guardia.tres")
const AUTOMATA = preload("res://assets/automata/automata.tres")
const NAVE = preload("res://assets/cuota37/cuota37.tres")

var fase := "sendero"
var x := 35.0
var y := 144.0
var vy := 0.0
var direccion := 1
var salud := 3
var enemigo_vida := 2
var jefe_vida := 6
var reloj := 0.0
var invulnerable := 0.0
var disparo := 0.0
var lector := false
var pruebas := false
var dialogos: Array[String] = []
var al_cerrar := ""
var actor: AnimatedSprite2D
var enemigo: AnimatedSprite2D
var objetivo_x := 245.0
var final_emitido := false

func _ready() -> void:
 actor = AnimatedSprite2D.new()
 actor.sprite_frames = NICO
 actor.centered = false
 actor.offset = Vector2(-16, -48)
 actor.position = Vector2(x, y)
 actor.play("idle")
 add_child(actor)
 enemigo = AnimatedSprite2D.new()
 enemigo.centered = false
 add_child(enemigo)
 _enemigo(GUARDIA, Vector2(-40, -48))
 _dialogo(["ENA: La señal viene de la Oficina...", "VOZ: ...No confíes en nadie. Ni en mí.", "NICO: Bien. Otro contrato tranquilizador.", "Encuentra al Archivista en el santuario."], "")

func _enemigo(recurso: SpriteFrames, offset: Vector2) -> void:
 enemigo.sprite_frames = recurso
 enemigo.offset = offset
 enemigo.position = Vector2(objetivo_x, 144)
 enemigo.visible = true
 enemigo.play("idle")

func _dialogo(lineas: Array[String], despues: String) -> void:
 dialogos = lineas
 al_cerrar = despues
 queue_redraw()

func _input(event: InputEvent) -> void:
 if not event is InputEventKey or not event.pressed or event.echo:
  return
 if event.keycode == KEY_R:
  get_viewport().set_input_as_handled()
  get_tree().reload_current_scene()
  return
 if not dialogos.is_empty():
  if event.keycode == KEY_D or event.keycode == KEY_ENTER:
   dialogos.pop_front()
   if dialogos.is_empty():
    _cerrar_dialogo()
   queue_redraw()
  return
 if event.keycode == KEY_UP and y >= 143.9 and fase not in ["epilogo", "fin"]:
  vy = -195.0
 if event.keycode == KEY_A:
  _disparar()
 if event.keycode == KEY_D:
  _interactuar()

func _cerrar_dialogo() -> void:
 match al_cerrar:
  "combate":
   fase = "jefe"
   reloj = 0.0
  "pruebas":
   fase = "pruebas"
  "epilogo":
   fase = "epilogo"
   enemigo.visible = false
   x = 45
   actor.position = Vector2(x, 144)
   _dialogo(["ENA: Las pruebas ya son públicas. Rusk ha sido rescatado.", "RUSK: Recuperaré la Oficina. Gracias, Nico.", "MARA: Tu licencia. Demuestra que eres tú.", "NICO: ¿Cuántas cuotas me quedan?", "BIXO: Según el banco, faltan cuotas por nacer.", "MARA: Respuesta correcta. Recompensa extraordinaria aprobada.", "BANCO: Regularización intergeneracional aplicada.", "BANCO: Su deuda se ha reducido un 0,03 %.", "ENA: Hay otro contrato. Ya tengo las coordenadas.", "BIXO: ¿Qué repararé primero?", "NICO: Vámonos antes de que recalculen."], "fin")
  "fin":
   fase = "fin"
   if not final_emitido:
    final_emitido = true
    finalizado.emit({"contract_complete": true, "veyr_detained": true, "evidence_published": true, "rusk_rescued": true})
 al_cerrar = "" if dialogos.is_empty() else al_cerrar

func _disparar() -> void:
 if fase not in ["sendero", "ruinas", "jefe"] or disparo > 0:
  return
 disparo = 0.35
 if enemigo.visible and abs(x - objetivo_x) < 125 and sign(objetivo_x - x) == direccion:
  if fase == "jefe":
   # El lector es indispensable antes de poder terminar la segunda fase.
   if reloj >= 1.5 and reloj < 2.8 and (jefe_vida > 3 or lector):
    jefe_vida -= 1
    if jefe_vida == 3:
     _dialogo(["VEYR: ¿De verdad dispararías a tus amigos?", "BIXO (imitación): Abandona el lector; interfiere con el motor.", "NICO: Bixo jamás dejaría un aparato sin desmontar.", "Usa D cerca de Veyr para activar el lector de Neotera."], "")
    elif jefe_vida <= 0:
     enemigo.visible = false
     fase = "ir_il"
     _dialogo(["VEYR: No puedes detener lo que ya he cambiado.", "NICO: A ti sí. Quedas detenido.", "IRIL: El registro sigue intacto. Hay que divulgarlo."], "")
  else:
   enemigo_vida -= 1
   if enemigo_vida <= 0:
    enemigo.visible = false
 queue_redraw()

func _interactuar() -> void:
 if fase == "jefe" and jefe_vida <= 3 and not lector and abs(x - objetivo_x) < 100:
  lector = true
  _dialogo(["LECTOR: Identidad incompatible. Veyr, suplantación confirmada.", "NICO: Una cara distinta, el mismo patrón. Ahora te veo."], "")
 elif fase == "ir_il" and x > 175:
  pruebas = true
  _dialogo(["IRIL: Soy Iril, no un fugitivo. El expediente era una trampa.", "IRIL: Veyr manipuló los contratos de Caldor, Lía y el mío.", "IRIL: Rusk sigue vivo, retenido en una instalación de la agencia.", "NICO: Difunde el registro. Después sacaremos a Rusk."], "epilogo")

func _process(delta: float) -> void:
 if not dialogos.is_empty() or fase in ["epilogo", "fin"]:
  queue_redraw()
  return
 reloj += delta
 invulnerable = maxf(0, invulnerable - delta)
 disparo = maxf(0, disparo - delta)
 var movimiento := Input.get_axis("ui_left", "ui_right")
 if movimiento != 0:
  direccion = int(sign(movimiento))
  x += movimiento * (112.0 if Input.is_key_pressed(KEY_S) else 64.0) * delta
  actor.flip_h = direccion < 0
 vy += 500 * delta
 y = minf(144, y + vy * delta)
 if y >= 144:
  vy = 0
 if fase == "jefe":
  x = clampf(x, 12, 308)
  if reloj >= 2.8:
   reloj = 0
  # Ataque anunciado, seguido de barrido cercano y recuperación.
  if reloj >= 0.8 and reloj < 1.5 and abs(x - objetivo_x) < 52 and y > 118 and invulnerable <= 0:
   salud -= 1
   invulnerable = 1.2
   if salud <= 0:
    salud = 3
    jefe_vida = 6
    lector = false
    x = 35
    _dialogo(["NICO: Otra vez. El lector sigue funcionando."], "")
  if jefe_vida <= 3:
   var indice := 1 + int(Time.get_ticks_msec() / 1200) % 3
   if enemigo.sprite_frames != ROSTROS[indice]:
    enemigo.sprite_frames = ROSTROS[indice]
    enemigo.offset = Vector2(-16, -40 if indice == 2 else -48)
    enemigo.play("idle")
 elif fase in ["sendero", "ruinas"]:
  x = clampf(x, 12, 308)
  if enemigo.visible and abs(x - objetivo_x) < 24 and y > 118 and invulnerable <= 0:
   salud -= 1
   invulnerable = 1.2
   if salud <= 0:
    salud = 3
    x = 35
  if x >= 300 and not enemigo.visible:
   x = 20
   enemigo_vida = 2
   if fase == "sendero":
    fase = "ruinas"
    _enemigo(AUTOMATA, Vector2(-24, -39))
   else:
    fase = "antes_jefe"
    _enemigo(ROSTROS[0], Vector2(-16, -48))
    _dialogo(["IRIL: El director viene detrás de ti. Quiere borrar el registro.", "RUSK: Buen trabajo, Nico. Ahora apártate del Archivista.", "NICO: Caldor y Lía también estaban en tus expedientes.", "VEYR: No debieron sobrevivir. Y tú tampoco."], "combate")
 actor.position = Vector2(x, y)
 var anim := "jump" if y < 143 else ("walk" if movimiento != 0 else "idle")
 if actor.sprite_frames.has_animation(anim) and actor.animation != anim:
  actor.play(anim)
 queue_redraw()

func _draw() -> void:
 var fondo := Color("172436") if fase == "sendero" else Color("20213a")
 if fase in ["jefe", "antes_jefe", "ir_il", "pruebas"]:
  fondo = Color("211c35")
 if fase in ["epilogo", "fin"]:
  fondo = Color("263344")
 draw_rect(Rect2(0, 0, 320, 180), fondo)
 # Rocas espejadas y ruinas: geometría editable en este script, no arte final.
 for i in range(9):
  var bx := i * 43 - 10
  draw_colored_polygon(PackedVector2Array([Vector2(bx,144), Vector2(bx+12, 48+(i%3)*15), Vector2(bx+25,144)]), Color("37465a"))
  draw_line(Vector2(bx+12, 50+(i%3)*15), Vector2(bx+17, 120), Color("6f9aa5"), 1)
 draw_rect(Rect2(0,144,320,36), Color("303c4b"))
 draw_line(Vector2(0,144), Vector2(320,144), Color("9ac5c4"), 2)
 if fase == "ir_il":
  draw_rect(Rect2(222, 109, 16, 35), Color("9cd2c9"))
  draw_rect(Rect2(225, 101, 10, 10), Color("d1e5cd"))
 if disparo > 0:
  draw_line(Vector2(x+direccion*10,y-25), Vector2(x+direccion*100,y-25), Color("fae9a0"), 2)
 var font := ThemeDB.fallback_font
 var titulo := "MÍMESIS / " + ("SENDERO" if fase == "sendero" else "RUINAS" if fase == "ruinas" else "OFICINA" if fase in ["epilogo", "fin"] else "SANTUARIO")
 draw_string(font, Vector2(6,12), titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
 if fase == "jefe":
  var estado := "PELIGRO: SALTA" if reloj >= 0.8 and reloj < 1.5 else "DISPARA" if reloj >= 1.5 else "PREPARA ATAQUE"
  draw_string(font, Vector2(6,25), "VEYR %d | %s" % [jefe_vida, estado], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("f3d59d"))
 elif fase == "ir_il":
  draw_string(font, Vector2(6,25), "Acércate a Iril y pulsa D", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
 elif fase in ["sendero", "ruinas"]:
  draw_string(font, Vector2(6,25), "Derrota al guardián y avanza →", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
 if fase == "fin":
  draw_string(font, Vector2(40,80), "LA CUOTA 37 / CONTINUARÁ", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
  draw_texture(NAVE.get_frame_texture("cruise", 0), Vector2(205, 112))
 else:
  draw_string(font, Vector2(6,174), "VIDA %d   ← → mover  ↑ salto  A disparo  D usar" % salud, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
 if not dialogos.is_empty():
  draw_rect(Rect2(3, 106, 314, 53), Color("101828"))
  draw_rect(Rect2(3, 106, 314, 53), Color("98b9bb"), false, 1)
  var lineas := dialogos[0].split(" ")
  var linea := ""
  var fila := 0
  for palabra in lineas:
   if (linea + palabra).length() > 48:
    draw_string(font, Vector2(9, 120+fila*12), linea, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
    fila += 1
    linea = ""
   linea += palabra + " "
  draw_string(font, Vector2(9, 120+fila*12), linea, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
  draw_string(font, Vector2(262,154), "D / Enter", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("a9d9d2"))
