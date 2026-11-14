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
 change_scene_to_file("res://misiones_06_07/brevia.tscn")
 await scene_changed
 var game = current_scene
 key(KEY_RIGHT, true)
 key(KEY_S, true)
 for n in 1200:
  if game.credencial: break
  if not game.talk.is_empty() or (game.miro_huyendo and absf(game.x - game.miro_x) < 28):
   key(KEY_D, true)
  else:
   key(KEY_D, false)
  if n % 45 == 0: key(KEY_UP, true)
  if n % 45 == 3: key(KEY_UP, false)
  await physics_frame
 key(KEY_RIGHT, false)
 key(KEY_S, false)
 key(KEY_D, false)
 assert(game.credencial and game.acceso_archivo)
 print("Brevía: credencial obtenida desde entrada con teclado")
 quit()
