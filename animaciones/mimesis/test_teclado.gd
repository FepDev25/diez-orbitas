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
  await andar(KEY_RIGHT, func(): return juego.x >= 140, 5.0)
  var limite := 20
  while juego.enemigo.visible and limite > 0:
   await pulsar(KEY_A)
   await create_timer(0.35).timeout
   limite -= 1
  if juego.enemigo.visible:
   errores += 1
  await andar(KEY_RIGHT, func(): return juego.fase != zona, 6.0)
 await hablar()
 if juego.fase != "jefe":
  errores += 1
 if DisplayServer.get_name() != "headless":
  await captura("santuario")
 await andar(KEY_RIGHT, func(): return juego.x >= 165, 5.0)
 var limite := 80
 while juego.fase == "jefe" and limite > 0:
  if not juego.dialogos.is_empty():
   await hablar()
  elif juego.jefe_vida <= 3 and not juego.lector:
   await pulsar(KEY_D)
  else:
   await pulsar(KEY_A)
   await create_timer(0.3).timeout
  limite -= 1
 if juego.fase != "ir_il":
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
 print("Partida con teclado: fase=%s, errores=%d" % [juego.fase, errores])
 quit(1 if errores else 0)
