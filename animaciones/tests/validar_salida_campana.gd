extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func press(code: Key) -> void:
 var event := InputEventKey.new()
 event.keycode = code
 event.pressed = true
 root.push_input(event)
func run() -> void:
 for item in [["01", "ferruna_desde_viaje"], ["02", "ferruna_s1_estado"], ["03", "ferruna_entrada_s3"], ["04", "ferruna_entrada_s4"]]:
  set_meta(item[1], {"accepted": true, "health": 2})
  change_scene_to_file("res://scenes/ferruna_sala_" + item[0] + ".tscn")
  await scene_changed
  var room = current_scene
  press(KEY_G)
  await process_frame
  assert(current_scene == room)
  var dialogue = room.get_child(-1)
  assert("progreso es temporal" in dialogue.lines[0][1])
  press(KEY_ESCAPE)
  await process_frame
  assert(current_scene == room and not dialogue.is_queued_for_deletion())
  press(KEY_D)
  await process_frame
  assert(current_scene == room)
 change_scene_to_file("res://scenes/ferruna_sala_01.tscn")
 await scene_changed
 press(KEY_G)
 await scene_changed
 assert(current_scene.scene_file_path.ends_with("galeria.tscn"))
 print("Salida: campaña protegida en S1–S4; galería libre en revisión aislada")
 quit()
