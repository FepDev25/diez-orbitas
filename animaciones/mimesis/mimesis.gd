extends Node2D
## El epílogo se desarrolla en la Oficina tras el regreso.
signal finalizado(resultado: Dictionary)

const NICO = preload("res://assets/nico_v2/nico_v2.tres")
const ROSTROS = [preload("res://assets/veyr_rusk/veyr_rusk.tres"), preload("res://assets/mara/mara.tres"), preload("res://assets/bixo/bixo.tres"), preload("res://assets/ena/ena.tres")]
const NAVE = preload("res://assets/cuota37/cuota37.tres")
const FONDOS = {
 "sendero": preload("res://mimesis/sendero_v2.png"),
 "ruinas": preload("res://mimesis/ruinas_v2.png"),
 "santuario": preload("res://mimesis/santuario_v2.png"),
}
const IRIL_IDLE = preload("res://mimesis/iril_idle.png")
const VEYR_IDLE = preload("res://mimesis/veyr_idle.png")
const MEMORIA = preload("res://mimesis/memoria_v1.png")
const OFICINA = preload("res://assets/oficina/oficina_ogrc.png")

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
var fragmentos := [false, false]
var haz_reloj := 0.0
var dialogos: Array[String] = []
var al_cerrar := ""
var actor: AnimatedSprite2D
var enemigo: AnimatedSprite2D
var iril: AnimatedSprite2D
var veyr_frames: SpriteFrames
var centinela_frames: SpriteFrames
var guardian_frames: SpriteFrames
var objetivo_x := 245.0
var final_emitido := false
var interfaz: Node2D
var registro_abierto := false
var enemigo_reloj := 0.0
var patrulla_direccion := -1
var cuerpo: CharacterBody2D
var obstaculo: StaticBody2D
const ALCANCE_DISPARO := 48.0

func _ready() -> void:
 cuerpo = CharacterBody2D.new()
 cuerpo.collision_layer = 2
 cuerpo.collision_mask = 1
 cuerpo.position = Vector2(x, y)
 var forma := CollisionShape2D.new()
 var caja := RectangleShape2D.new()
 caja.size = Vector2(14, 40)
 forma.shape = caja
 forma.position = Vector2(0, -20)
 cuerpo.add_child(forma)
 add_child(cuerpo)
 _crear_suelo()
 actor = AnimatedSprite2D.new()
 actor.sprite_frames = NICO
 actor.centered = false
 actor.offset = Vector2(-16, -48)
 actor.position = Vector2.ZERO
 actor.play("idle")
 cuerpo.add_child(actor)
 enemigo = AnimatedSprite2D.new()
 enemigo.centered = false
 add_child(enemigo)
 var atlas := ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://mimesis/centinelas_v1.png")))
 centinela_frames = _frames_centinela(atlas, 0)
 guardian_frames = _frames_centinela(atlas, 1)
 veyr_frames = _frames_idle(VEYR_IDLE)
 iril = AnimatedSprite2D.new()
 iril.sprite_frames = _frames_idle(IRIL_IDLE)
 iril.centered = false
 iril.offset = Vector2(-16, -48)
 iril.position = Vector2(230, 144)
 iril.visible = false
 add_child(iril)
 iril.play("idle")
 interfaz = preload("res://mimesis/interfaz.gd").new()
 add_child(interfaz)
 _enemigo(centinela_frames, Vector2(-24, -48))
 _dialogo(["ENA: La señal viene de la Oficina...", "VOZ: ...No confíes en nadie. Ni en mí.", "NICO: Bien. Otro contrato tranquilizador.", "Encuentra al Archivista en el santuario."], "")

func _frames_idle(atlas: Texture2D) -> SpriteFrames:
 var frames := SpriteFrames.new()
 frames.add_animation("idle")
 frames.set_animation_speed("idle", 6.0)
 for i in 4:
  var region := AtlasTexture.new()
  region.atlas = atlas
  region.region = Rect2(i * 32, 0, 32, 48)
  frames.add_frame("idle", region)
 return frames

func _frames_centinela(atlas: Texture2D, row: int) -> SpriteFrames:
 var frames := SpriteFrames.new()
 for nombre in ["idle", "walk", "move", "anticipation", "attack", "recovery"]:
  frames.add_animation(nombre)
  frames.set_animation_speed(nombre, 6.0)
  var indices: Array = [5, 6, 7, 8] if nombre in ["walk", "move"] else [2] if nombre == "anticipation" else [3] if nombre == "attack" else [4] if nombre == "recovery" else [0, 1]
  for i in indices:
   var region := AtlasTexture.new()
   region.atlas = atlas
   region.region = Rect2(i * 48, row * 48, 48, 48)
   frames.add_frame(nombre, region)
 return frames

func _crear_suelo() -> void:
 var suelo := StaticBody2D.new()
 var colision := CollisionShape2D.new()
 var forma := RectangleShape2D.new()
 forma.size = Vector2(640, 16)
 colision.shape = forma
 suelo.position = Vector2(160, 152)
 suelo.add_child(colision)
 add_child(suelo)
 obstaculo = StaticBody2D.new()
 colision = CollisionShape2D.new()
 forma = RectangleShape2D.new()
 forma.size = Vector2(24, 16)
 colision.shape = forma
 obstaculo.position = Vector2(104, 136)
 obstaculo.add_child(colision)
 add_child(obstaculo)

func _enemigo(recurso: SpriteFrames, offset: Vector2) -> void:
 objetivo_x = 245.0
 enemigo_reloj = 0.0
 patrulla_direccion = -1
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
 if fase == "fin" and (event.keycode == KEY_D or event.keycode == KEY_ENTER):
  if not final_emitido:
   final_emitido = true
   finalizado.emit({"contract_complete": true, "veyr_detained": true, "evidence_published": true, "rusk_rescued": true})
  return
 if not dialogos.is_empty():
  if event.keycode == KEY_D or event.keycode == KEY_ENTER:
   dialogos.pop_front()
   if dialogos.is_empty():
    _cerrar_dialogo()
   queue_redraw()
  return
 if event.keycode == KEY_UP and cuerpo.is_on_floor() and fase not in ["epilogo", "fin"]:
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
  "regreso":
   fase = "regreso"
   enemigo.visible = false
   iril.visible = false
   _dialogo(["ENA: Registro recibido. Hay una ruta segura para volver.", "NICO: De acuerdo. La Cuota 37 aún tiene gasolina, creo."], "epilogo")
  "epilogo":
   fase = "fin"
  "embarque":
   fase = "embarque"
  "fin":
   fase = "fin"
 al_cerrar = "" if dialogos.is_empty() else al_cerrar

func _disparar() -> void:
 if fase not in ["sendero", "ruinas", "jefe"] or disparo > 0:
  return
 disparo = 0.35
 if enemigo.visible and abs(x - objetivo_x) < ALCANCE_DISPARO and abs(y - 144) < 38 and sign(objetivo_x - x) == direccion:
  if fase == "jefe":
   # El lector es indispensable antes de poder terminar la segunda fase.
   if reloj >= 1.15 and reloj < 2.8 and (jefe_vida > 3 or lector):
    jefe_vida -= 1
    if jefe_vida == 3:
     _dialogo(["VEYR: ¿De verdad dispararías a tus amigos?", "BIXO (imitación): Abandona el lector; interfiere con el motor.", "NICO: Bixo jamás dejaría un aparato sin desmontar.", "Acércate, apunta hacia Veyr y pulsa D durante su recuperación."], "")
    elif jefe_vida <= 0:
     enemigo.visible = false
     fase = "ir_il"
     iril.visible = true
     _dialogo(["VEYR: No puedes detener lo que ya he cambiado.", "NICO: A ti sí. Quedas detenido.", "IRIL: El registro sigue intacto. Hay que divulgarlo."], "")
  elif enemigo_reloj >= 2.5:
   enemigo_vida -= 1
   if enemigo_vida <= 0:
    enemigo.visible = false
 queue_redraw()

func _interactuar() -> void:
 if fase == "jefe" and jefe_vida <= 3 and not lector and abs(x - objetivo_x) < 70 and abs(y - 144) < 38 and sign(objetivo_x - x) == direccion and reloj >= 1.15 and reloj < 2.8:
  lector = true
  enemigo.sprite_frames = veyr_frames
  enemigo.offset = Vector2(-16, -48)
  enemigo.play("idle")
  _dialogo(["LECTOR: Identidad incompatible. Veyr, suplantación confirmada.", "NICO: Una cara distinta, el mismo patrón. Ahora te veo."], "")
 elif fase == "reflejos":
  for i in 2:
   var px: float = [70.0, 235.0][i]
   if absf(x - px) < 24 and absf(y - 144.0) < 24:
    if not fragmentos[i]:
     fragmentos[i] = true
     _dialogo(["ECO: Un mismo identificador figura bajo varios rostros." if i == 0 else "ECO: El custodio conserva el registro en el santuario."], "")
    return
 elif fase == "ir_il" and x > 175:
  fase = "registro"
  _dialogo(["IRIL: Soy Iril, no un fugitivo. El expediente era una trampa.", "IRIL: Veyr manipuló los contratos de Caldor, Lía y el mío.", "IRIL: Rusk sigue vivo, retenido en una instalación de la agencia.", "IRIL: Activa el archivo a la izquierda. Ena podrá divulgarlo."], "")
 elif fase == "registro" and abs(x - 76.0) < 28:
  pruebas = true
  registro_abierto = true
  _dialogo(["REGISTRO: Pruebas transmitidas a Ena.", "ENA: Ya son públicas. Tenemos la ubicación de Rusk.", "NICO: Entonces vamos a sacarlo."], "regreso")
 elif fase == "embarque" and x >= 235:
  cuerpo.visible = false
  _dialogo(["NICO: Otro contrato. Al menos la nave aún es nuestra."], "fin")

func _physics_process(delta: float) -> void:
 if not dialogos.is_empty() or fase in ["epilogo", "regreso", "fin"]:
  queue_redraw()
  interfaz.queue_redraw()
  return
 reloj += delta
 invulnerable = maxf(0, invulnerable - delta)
 disparo = maxf(0, disparo - delta)
 var movimiento := Input.get_axis("ui_left", "ui_right")
 if movimiento != 0:
  direccion = int(sign(movimiento))
  actor.flip_h = direccion < 0
 vy += 500 * delta
 cuerpo.position = Vector2(x, y)
 cuerpo.velocity = Vector2(movimiento * (112.0 if Input.is_key_pressed(KEY_S) else 64.0), vy)
 cuerpo.move_and_slide()
 x = cuerpo.position.x
 y = cuerpo.position.y
 if cuerpo.is_on_floor() and vy > 0:
  vy = 0
 obstaculo.set_collision_layer_value(1, fase in ["sendero", "ruinas"])
 if fase == "jefe":
  x = clampf(x, 12, 308)
  if reloj >= 2.8:
   reloj = 0
  # Ataque anunciado, seguido de barrido cercano y recuperación.
  if reloj >= 0.8 and reloj < 1.15 and abs(x - objetivo_x) < 60 and y > 118 and invulnerable <= 0:
   salud -= 1
   invulnerable = 1.2
   if salud <= 0:
    salud = 3
    jefe_vida = 6
    lector = false
    x = 35
    enemigo.sprite_frames = ROSTROS[0]
    enemigo.offset = Vector2(-16, -48)
    enemigo.play("idle")
    _dialogo(["NICO: Otra vez. El lector sigue funcionando."], "")
  if jefe_vida <= 3 and not lector:
   var indice := 1 + int(Time.get_ticks_msec() / 1200) % 3
   if enemigo.sprite_frames != ROSTROS[indice]:
    enemigo.sprite_frames = ROSTROS[indice]
    enemigo.offset = Vector2(-16, -40 if indice == 2 else -48)
    enemigo.play("idle")
 elif fase in ["sendero", "ruinas"]:
  x = clampf(x, 12, 308)
  if enemigo.visible:
   enemigo_reloj = fmod(enemigo_reloj + delta, 3.4)
   var anim_enemigo := "walk" if fase == "sendero" else "move"
   if enemigo_reloj < 1.4:
    objetivo_x += patrulla_direccion * 18.0 * delta
    if objetivo_x < 205 or objetivo_x > 270:
     patrulla_direccion *= -1
    enemigo.flip_h = patrulla_direccion < 0
   elif enemigo_reloj < 2.1:
    anim_enemigo = "anticipation"
    enemigo.flip_h = x < objetivo_x
   elif enemigo_reloj < 2.5:
    anim_enemigo = "attack"
    var al_frente := (x - objetivo_x) * (-1 if enemigo.flip_h else 1)
    if al_frente > 0 and al_frente < 54 and y > 118 and invulnerable <= 0:
     salud -= 1
     invulnerable = 1.2
     if salud <= 0:
      salud = 3
      x = 35
   else:
    anim_enemigo = "recovery"
   enemigo.position.x = objetivo_x
   if enemigo.animation != anim_enemigo:
    enemigo.play(anim_enemigo)
  if x >= 300 and not enemigo.visible:
   x = 20
   enemigo_vida = 2
   if fase == "sendero":
    fase = "ruinas"
    _enemigo(guardian_frames, Vector2(-24, -48))
   else:
    fase = "reflejos"
    haz_reloj = 0.0
    _dialogo(["NICO: Dos ecos de memoria bloquean el santuario.", "Activa ambos con D. El haz anuncia su descarga: espera o salta."], "")
 elif fase == "reflejos":
  x = clampf(x, 12, 308 if fragmentos.all(func(v): return v) else 290)
  haz_reloj = fmod(haz_reloj + delta, 4.0)
  if haz_reloj >= 1.3 and haz_reloj < 1.9 and x > 130 and x < 190 and y > 118 and invulnerable <= 0:
   salud -= 1
   invulnerable = 1.2
   if salud <= 0:
    salud = 3
    x = 35
    y = 144
    vy = 0
    _dialogo(["NICO: Otra vez. Los ecos activados siguen intactos."], "")
  if x >= 300 and fragmentos.all(func(v): return v):
   x = 20
   fase = "antes_jefe"
   _enemigo(ROSTROS[0], Vector2(-16, -48))
   _dialogo(["IRIL: El director viene detrás de ti. Quiere borrar el registro.", "RUSK: Buen trabajo, Nico. Ahora apártate del Archivista.", "NICO: Caldor y Lía también estaban en tus expedientes.", "VEYR: No debieron sobrevivir. Y tú tampoco."], "combate")
 var anim := "jump" if not cuerpo.is_on_floor() else ("walk" if movimiento != 0 else "idle")
 if actor.sprite_frames.has_animation(anim) and actor.animation != anim:
  actor.play(anim)
 queue_redraw()
 if is_instance_valid(interfaz):
  interfaz.queue_redraw()

func _draw() -> void:
 var zona := fase if fase in ["sendero", "ruinas"] else "ruinas" if fase == "reflejos" else "santuario"
 if fase in ["epilogo", "embarque"]:
  draw_texture_rect_region(OFICINA, Rect2(0, 0, 320, 180), Rect2(0, 0, 320, 180))
 else:
  draw_texture(FONDOS[zona], Vector2.ZERO)
 if fase in ["antes_jefe", "jefe", "ir_il", "registro"]:
  draw_texture(MEMORIA, Vector2(120, 104))
 if fase in ["sendero", "ruinas"]:
  draw_rect(Rect2(92, 128, 24, 16), Color("415e68"))
  draw_rect(Rect2(92, 128, 24, 16), Color("a1bfaf"), false)
 if fase == "embarque":
  draw_texture(NAVE.get_frame_texture("cruise", 0), Vector2(230, 112))
 if fase in ["ir_il", "registro"]:
  draw_rect(Rect2(64, 113, 24, 31), Color("679b9b"))
  draw_rect(Rect2(68, 116, 16, 14), Color("b8dfce") if not registro_abierto else Color("f6d382"))
 if fase == "reflejos":
  # Espejos erosionados de fondo; no alteran colisiones.
  for px in [70.0, 235.0]:
   draw_colored_polygon(PackedVector2Array([Vector2(px - 18, 103), Vector2(px - 14, 61), Vector2(px, 48), Vector2(px + 15, 61), Vector2(px + 18, 103)]), Color("345d68"))
   draw_line(Vector2(px - 14, 99), Vector2(px - 10, 65), Color("7faeaa"))
   draw_line(Vector2(px + 3, 54), Vector2(px + 12, 64), Color("b3d6c6"))
  for i in 2:
   var px: float = [70.0, 235.0][i]
   draw_rect(Rect2(px - 8, 110, 16, 34), Color("294a53"))
   draw_rect(Rect2(px - 6, 112, 12, 15), Color("9fd2bd") if fragmentos[i] else Color("d0a766"))
   draw_string(ThemeDB.fallback_font, Vector2(px - 3, 105), "D", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
  if not fragmentos.all(func(v): return v): draw_rect(Rect2(301, 90, 5, 54), Color("d0a766"))
  var haz_color := Color("e65e54") if haz_reloj >= 1.3 and haz_reloj < 1.9 else Color("e2bf6e") if haz_reloj >= 0.8 and haz_reloj < 1.3 else Color("567c7d")
  draw_rect(Rect2(130, 140, 60, 4), haz_color)
 if fase == "jefe":
  if reloj < 0.8:
   draw_line(Vector2(objetivo_x - 60, 142), Vector2(objetivo_x + 60, 142), Color("f3c476"), 2)
  elif reloj < 1.15:
   draw_rect(Rect2(objetivo_x - 60, 118, 120, 26), Color(1.0, 0.3, 0.2, 0.35))
 if fase in ["sendero", "ruinas"] and enemigo.visible:
  var extremo := objetivo_x + (-54 if enemigo.flip_h else 54)
  if enemigo_reloj >= 1.4 and enemigo_reloj < 2.1:
   draw_line(Vector2(objetivo_x, 142), Vector2(extremo, 142), Color("f3c476"), 2)
  elif enemigo_reloj >= 2.1 and enemigo_reloj < 2.5:
   draw_rect(Rect2(minf(objetivo_x, extremo), 118, 54, 26), Color(1.0, 0.3, 0.2, 0.35))
 if disparo > 0:
  draw_line(Vector2(x+direccion*10,y-25), Vector2(x+direccion*ALCANCE_DISPARO,y-25), Color("fae9a0"), 2)

func draw_overlay(canvas: Node2D) -> void:
 var font := ThemeDB.fallback_font
 var titulo := "MÍMESIS / " + ("SENDERO" if fase == "sendero" else "RUINAS" if fase == "ruinas" else "REFLEJOS" if fase == "reflejos" else "OFICINA" if fase in ["epilogo", "embarque"] else "SANTUARIO")
 canvas.draw_string(font, Vector2(6,12), titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
 if fase == "jefe":
  var estado := "PELIGRO: SALTA" if reloj >= 0.8 and reloj < 1.15 else "DISPARA" if reloj >= 1.15 else "PREPARA ATAQUE"
  if jefe_vida <= 3 and not lector:
   estado = "RECUPERACIÓN: D AL MIRARLO" if reloj >= 1.15 else "ESQUIVA Y USA EL LECTOR"
  canvas.draw_string(font, Vector2(6,25), "VEYR %d | %s" % [jefe_vida, estado], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("f3d59d"))
 elif fase == "reflejos":
  var count := int(fragmentos[0]) + int(fragmentos[1])
  var prompt := "SALTA EL HAZ" if haz_reloj >= 0.8 and haz_reloj < 1.9 else "D EN AMBOS ECOS"
  canvas.draw_string(font, Vector2(6,25), "ECOS %d/2 | %s" % [count, prompt], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("f3d59d"))
 elif fase == "embarque":
  canvas.draw_string(font, Vector2(6,25), "Acércate a la nave y pulsa D", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
 elif fase == "registro":
  canvas.draw_string(font, Vector2(6,25), "Activa el registro a la izquierda con D", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
 elif fase == "ir_il":
  canvas.draw_string(font, Vector2(6,25), "Acércate a Iril y pulsa D", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
 elif fase in ["sendero", "ruinas"]:
  var aviso := "Avanza →"
  if enemigo.visible:
   aviso = "RECUPERACIÓN: DISPARA" if enemigo_reloj >= 2.5 else "ATAQUE: SALTA" if enemigo_reloj >= 2.1 else "PREPARA ATAQUE" if enemigo_reloj >= 1.4 else "ENEMIGO PROTEGIDO"
  canvas.draw_string(font, Vector2(6,25), aviso, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("f3d59d"))
 if fase == "fin":
  canvas.draw_string(font, Vector2(40,80), "PRUEBAS TRANSMITIDAS", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
  canvas.draw_string(font, Vector2(70,160), "D / Enter para continuar", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
 else:
  canvas.draw_string(font, Vector2(6,174), "VIDA %d   ← → mover  ↑ salto  A disparo  D usar" % salud, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
 if not dialogos.is_empty():
  canvas.draw_rect(Rect2(3, 106, 314, 53), Color("101828"))
  canvas.draw_rect(Rect2(3, 106, 314, 53), Color("98b9bb"), false, 1)
  var lineas := dialogos[0].split(" ")
  var linea := ""
  var fila := 0
  for palabra in lineas:
   if (linea + palabra).length() > 48:
    canvas.draw_string(font, Vector2(9, 120+fila*12), linea, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
    fila += 1
    linea = ""
   linea += palabra + " "
  canvas.draw_string(font, Vector2(9, 120+fila*12), linea, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
  canvas.draw_string(font, Vector2(262,154), "D / Enter", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("a9d9d2"))
