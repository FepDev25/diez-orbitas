extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 change_scene_to_file("res://scenes/oficina.tscn")
 await scene_changed
 var office = current_scene
 assert(office._evidence_labels().is_empty())
 office.state["mission_4"] = {"three_cuts_clue": true}
 assert(office._evidence_labels() == ["3 CORTES"])
 office.state["mission_5"] = {"biometric_reader": true}
 office.state["mission_7"] = {"evidence_copied": true}
 office.state["mission_9"] = {"mimesis_chart": true}
 assert(office._evidence_labels() == ["3 CORTES", "LECTOR", "REGISTROS", "RUTA"])
 office.state["mission_10"] = {"evidence_published": true}
 assert(office._evidence_labels().back() == "PUBLICADO")
 print("Oficina: pistas visuales dependen de resultados recogidos")
 quit()
