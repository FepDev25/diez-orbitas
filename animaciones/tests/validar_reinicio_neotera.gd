extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 set_meta("campana_estado", {"campaign_contract": 5, "mission_4": {"three_cuts_clue": true}, "accepted": true})
 set_meta("campana_etapa", "nivel")
 change_scene_to_file("res://scenes/campana_anfitrion.tscn")
 await scene_changed
 var host = current_scene
 assert(host.number == 5)
 host.module.lines.clear()
 host.module._update_dialog()
 var event := InputEventKey.new()
 event.keycode = KEY_R
 event.pressed = true
 root.push_input(event)
 await scene_changed
 host = current_scene
 assert(host.number == 5 and host.state.mission_4.three_cuts_clue)
 assert(host.module.world == "neotera" and not host.module.vox_captured)
 print("Reinicio Neotera: nivel reiniciado, resultado previo conservado")
 quit()
