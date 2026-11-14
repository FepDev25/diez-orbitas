extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func key(code: Key, down: bool) -> void:
 var e := InputEventKey.new()
 e.keycode = code
 e.physical_keycode = code
 e.pressed = down
 Input.parse_input_event(e)
func run() -> void:
 change_scene_to_file("res://misiones_06_07/dominio_aureo.tscn")
 await scene_changed
 var game = current_scene
 while not game.talk.is_empty():
  key(KEY_D, true)
  await physics_frame
  key(KEY_D, false)
  await physics_frame
 key(KEY_S, true)
 # Se espera fuera de cada cono y se cruza al comienzo del intervalo apagado.
 for route in [[275.0, 420.0], [555.0, 705.0]]:
  key(KEY_RIGHT, true)
  for i in 1200:
   if game.x >= route[0]: break
   await physics_frame
  key(KEY_RIGHT, false)
  for i in 1200:
   var cycle: float = fmod(game.clock, 4.0)
   if cycle >= 2.0 and cycle < 2.15: break
   await physics_frame
  key(KEY_RIGHT, true)
  for i in 1200:
   if game.x >= route[1] or game.alarm: break
   await physics_frame
  key(KEY_RIGHT, false)
  assert(not game.alarm and game.x >= route[1])
 key(KEY_RIGHT, true)
 for i in 1200:
  if game.phase == 1: break
  await physics_frame
 key(KEY_RIGHT, false)
 key(KEY_S, false)
 assert(game.phase == 1 and not game.alarm and not game.alarma_acceso_abierto)
 print("Dominio: acceso al jefe sin alarma desde inicio por ventanas de cámara")
 quit()
