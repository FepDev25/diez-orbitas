extends SceneTree
## Recorrido real: solo se leen estados; todas las acciones son eventos de teclado.
var juego: Node2D
var errores := 0
func evento(tecla: Key, pulsada: bool) -> void:
 var e := InputEventKey.new()
 e.keycode = tecla
 e.physical_keycode = tecla
 e.pressed = pulsada
 Input.parse_input_event(e)
func pulsar(tecla: Key) -> void:
 evento(tecla, true)
 await create_timer(0.05).timeout
 evento(tecla, false)
 await create_timer(0.05).timeout
func hablar() -> void:
 var limite := 40
 while not juego.dialogos.is_empty() and limite > 0:
  await pulsar(KEY_D)
  limite -= 1
 if limite == 0:
  errores += 1
func captura(nombre: String) -> void:
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/opencode/mimesis_" + nombre + ".png")
func andar(tecla: Key, condicion: Callable, tiempo_max: float) -> void:
 evento(tecla, true)
 var hasta := Time.get_ticks_msec() + int(tiempo_max * 1000)
 while not condicion.call() and Time.get_ticks_msec() < hasta:
  await create_timer(0.05).timeout
 evento(tecla, false)
 if not condicion.call():
  errores += 1
func _initialize() -> void:
 call_deferred("ejecutar")
func ejecutar() -> void:
 juego = load("res://mimesis/mimesis.tscn").instantiate()
 root.add_child(juego)
 await process_frame
 if DisplayServer.get_name() != "headless":
  await captura("inicio")
 await hablar()
 for zona in ["sendero", "ruinas"]:
  if juego.fase != zona:
   errores += 1
  # El bloque es sólido: saltar desde su lado izquierdo, sin teletransportes.
  await andar(KEY_RIGHT, func(): return juego.x >= 72, 5.0)
  evento(KEY_RIGHT, true)
  await pulsar(KEY_UP)
  var limite_salto := Time.get_ticks_msec() + 4000
  while juego.x < 125 and Time.get_ticks_msec() < limite_salto:
   await create_timer(0.05).timeout
  evento(KEY_RIGHT, false)
  if juego.x < 125:
   errores += 1
  await andar(KEY_RIGHT, func(): return juego.x >= juego.objetivo_x - 43, 5.0)
  var limite := 180
  var salto_ciclo := false
  var capturado := false
  while juego.enemigo.visible and limite > 0:
   if DisplayServer.get_name() != "headless" and not capturado and juego.enemigo_reloj >= 1.4:
    await captura(zona + "_anticipacion")
    capturado = true
   if juego.enemigo_reloj < 1.3:
    salto_ciclo = false
   if juego.enemigo_reloj > 1.75 and juego.enemigo_reloj < 1.95 and not salto_ciclo:
    await pulsar(KEY_UP)
    salto_ciclo = true
   if juego.enemigo_reloj >= 2.5:
    await pulsar(KEY_A)
   await create_timer(0.05).timeout
   limite -= 1
  if juego.enemigo.visible:
   print("Enemigo no derrotado: ", zona, " x=", juego.x, " objetivo=", juego.objetivo_x, " vida=", juego.enemigo_vida)
   errores += 1
  await andar(KEY_RIGHT, func(): return juego.fase != zona, 6.0)
 await hablar()
 if juego.fase != "reflejos": errores += 1
 if DisplayServer.get_name() != "headless": await captura("reflejos")
 await andar(KEY_RIGHT, func(): return juego.x >= 65, 4.0)
 await pulsar(KEY_D)
 if not juego.fragmentos[0]: errores += 1
 await hablar()
 await andar(KEY_RIGHT, func(): return juego.x >= 110, 4.0)
 var espera_haz := 0
 while (juego.haz_reloj < 2.0 or juego.haz_reloj > 2.2) and espera_haz < 180:
  await create_timer(0.03).timeout
  espera_haz += 1
 if espera_haz == 180: errores += 1
 await andar(KEY_RIGHT, func(): return juego.x >= 230, 5.0)
 await pulsar(KEY_D)
 if not juego.fragmentos[1]: errores += 1
 await hablar()
 await andar(KEY_RIGHT, func(): return juego.fase != "reflejos", 4.0)
 await hablar()
 if juego.fase != "jefe":
  errores += 1
 if DisplayServer.get_name() != "headless":
  await captura("santuario")
 await andar(KEY_RIGHT, func(): return juego.x >= 180, 7.0)
 var espera_jefe := 0
 while (juego.reloj < 1.15 or juego.reloj > 1.5) and espera_jefe < 180:
  await create_timer(0.03).timeout
  espera_jefe += 1
 if espera_jefe == 180: errores += 1
 await andar(KEY_RIGHT, func(): return juego.x >= 203, 2.0)
 var limite := 300
 var salto_ciclo := false
 var anterior := -1
 while juego.fase == "jefe" and limite > 0:
  if juego.salud != anterior:
   anterior = juego.salud
   print("Jefe salud=", juego.salud, " vida=", juego.jefe_vida, " x=", juego.x, " y=", juego.y, " reloj=", juego.reloj)
  if not juego.dialogos.is_empty():
   await hablar()
  elif juego.jefe_vida <= 3 and not juego.lector:
   if juego.reloj < 0.5: salto_ciclo = false
   if juego.reloj >= 0.55 and juego.reloj < 0.7 and not salto_ciclo:
    await pulsar(KEY_UP)
    salto_ciclo = true
   if juego.reloj >= 1.15: await pulsar(KEY_D)
   await create_timer(0.03).timeout
  else:
   if juego.reloj < 0.5:
    salto_ciclo = false
   if juego.reloj >= 0.55 and juego.reloj < 0.7 and not salto_ciclo:
    await pulsar(KEY_UP)
    salto_ciclo = true
   if juego.reloj >= 1.15:
    await pulsar(KEY_A)
   await create_timer(0.05).timeout
  limite -= 1
 if juego.fase != "ir_il":
  print("Jefe no derrotado: x=", juego.x, " y=", juego.y, " vida=", juego.jefe_vida, " salud=", juego.salud, " lector=", juego.lector)
  errores += 1
 await hablar()
 await andar(KEY_RIGHT, func(): return juego.x > 180, 3.0)
 if DisplayServer.get_name() != "headless":
  await captura("iril")
 await pulsar(KEY_D)
 await hablar()
 await andar(KEY_LEFT, func(): return juego.x < 100, 5.0)
 await pulsar(KEY_D)
 await hablar()
 if juego.fase != "fin" or not juego.pruebas:
  errores += 1
 if juego.final_emitido:
  errores += 1
 if DisplayServer.get_name() != "headless":
  await captura("fin")
 await pulsar(KEY_D)
 if not juego.final_emitido:
  errores += 1
 var audio = root.get_node_or_null("AudioJuego")
 if audio:
  audio.set_muted(true)
  audio.music.stop()
  await create_timer(0.3).timeout
 print("Partida con teclado: fase=%s, errores=%d" % [juego.fase, errores])
 quit(1 if errores else 0)
