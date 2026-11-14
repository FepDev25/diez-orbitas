extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func push_key(code: Key) -> void:
 var event := InputEventKey.new()
 event.keycode = code
 event.pressed = true
 root.push_input(event)
func run() -> void:
 change_scene_to_file("res://scenes/oficina.tscn")
 await scene_changed
 var office = current_scene
 assert("Mara" in office._status_label())
 office.player.position = Vector2(155, 144)
 push_key(KEY_D)
 await process_frame
 assert(office.state.get("accepted", false) and office._dialogue_open())
 push_key(KEY_G)
 await process_frame
 assert(current_scene == office and office._dialogue_open())
 push_key(KEY_ESCAPE)
 await process_frame
 assert(current_scene == office and office._dialogue_open())
 for i in 3:
  push_key(KEY_ENTER)
  await process_frame
 assert(not office._dialogue_open() and "Nave" in office._status_label())
 push_key(KEY_G)
 await process_frame
 assert(current_scene == office and office._dialogue_open())
 assert("progreso es temporal" in office.get_child(-1).lines[0][1])
 push_key(KEY_D)
 await process_frame
 office.state = {"campaign_contract": 4, "contract_complete": true}
 assert("Mara" in office._status_label() and "Cobra" not in office._status_label())
 office.state = {"campaign_contract": 10, "campaign_completed": 10, "paid": true}
 assert("Embarca" in office._status_label())
 print("Oficina: estados claros y diálogo protegido con teclado")
 quit()
