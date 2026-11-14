extends SceneTree

var escena: Node2D
var fallos := 0
var total := 0
var resultado: Dictionary = {}

func comprobar(condicion: bool, descripcion: String) -> void:
 total += 1
 if not condicion:
  fallos += 1
  printerr("FALLO: ", descripcion)

func tecla(codigo: Key) -> void:
 var evento := InputEventKey.new()
 evento.keycode = codigo
 evento.pressed = true
 escena._input(evento)

func cerrar() -> void:
 var limite := 50
 while not escena.dialogos.is_empty() and limite > 0:
  tecla(KEY_D)
  limite -= 1
 comprobar(limite > 0, "diálogo termina")

func _initialize() -> void:
 call_deferred("probar")

func probar() -> void:
 escena = load("res://mimesis/mimesis.tscn").instantiate()
 root.add_child(escena)
 escena.finalizado.connect(func(datos): resultado = datos)
 await process_frame
 cerrar()
 comprobar(escena.fase == "sendero", "entrada al sendero")
 for zona in ["sendero", "ruinas"]:
  comprobar(escena.fase == zona, "zona " + zona)
  escena.x = 205
  escena.direccion = 1
  escena.enemigo_reloj = 0
  tecla(KEY_A)
  comprobar(escena.enemigo_vida == 2, "enemigo protegido antes de recuperación")
  escena.enemigo_reloj = 2.6
  for i in 2:
   escena.disparo = 0
   tecla(KEY_A)
  comprobar(not escena.enemigo.visible, "enemigo derrotado " + zona)
  escena.x = 301
  escena._physics_process(0.01)
 cerrar()
 comprobar(escena.fase == "reflejos", "entrada a reflejos")
 escena.x = 70
 escena.y = 144
 tecla(KEY_D)
 cerrar()
 escena.x = 235
 tecla(KEY_D)
 cerrar()
 comprobar(escena.fragmentos.all(func(v): return v), "ecos activados")
 escena.x = 301
 escena._physics_process(0.01)
 cerrar()
 comprobar(escena.fase == "jefe", "confrontación")
 escena.x = 170
 escena.reloj = 2
 escena.disparo = 0
 tecla(KEY_A)
 comprobar(escena.jefe_vida == 6, "disparo lejano no alcanza a Veyr")
 escena.x = 205
 escena.direccion = 1
 for i in 3:
  escena.reloj = 2
  escena.disparo = 0
  tecla(KEY_A)
 comprobar(escena.jefe_vida == 3, "primera fase")
 cerrar()
 escena.reloj = 2
 escena.disparo = 0
 tecla(KEY_A)
 comprobar(escena.jefe_vida == 3, "lector impide terminar antes de identificar")
 tecla(KEY_D)
 cerrar()
 comprobar(escena.lector, "lector activado")
 comprobar(escena.enemigo.sprite_frames == escena.veyr_frames and escena.enemigo.is_playing(), "lector revela forma animada de Veyr")
 escena.set_physics_process(false)
 var frame_veyr: int = escena.enemigo.frame
 await create_timer(0.2).timeout
 comprobar(escena.enemigo.frame != frame_veyr, "animación de Veyr avanza")
 escena.set_physics_process(true)
 escena._physics_process(0.01)
 comprobar(escena.enemigo.sprite_frames == escena.veyr_frames, "identidad revelada persiste al avanzar física")
 for i in 3:
  escena.reloj = 2
  escena.disparo = 0
  tecla(KEY_A)
 comprobar(escena.fase == "ir_il", "Veyr detenido")
 comprobar(escena.iril.visible and escena.iril.is_playing(), "Iril animado visible en santuario")
 var frame_iril: int = escena.iril.frame
 await create_timer(0.2).timeout
 comprobar(escena.iril.frame != frame_iril, "animación de Iril avanza")
 comprobar(resultado.is_empty(), "todavía sin resolución")
 cerrar()
 escena.x = 210
 tecla(KEY_D)
 cerrar()
 comprobar(escena.fase == "registro" and not escena.pruebas, "Iril indica el archivo sin publicar automáticamente")
 escena.x = 76
 tecla(KEY_D)
 cerrar()
 comprobar(escena.pruebas, "Iril entrega pruebas")
 comprobar(escena.fase == "fin" and resultado.is_empty(), "regreso espera confirmación")
 tecla(KEY_D)
 comprobar(resultado.get("rusk_rescued", false) and resultado.get("contract_complete", false), "señal de salida")
 comprobar(resultado.get("evidence_published", false), "pruebas publicadas")
 print("Mímesis: %d comprobaciones, %d fallos" % [total, fallos])
 quit(1 if fallos else 0)
