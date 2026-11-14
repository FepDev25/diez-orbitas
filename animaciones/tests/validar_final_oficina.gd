extends SceneTree

func _initialize() -> void:
 run.call_deferred()

func run() -> void:
 set_meta("oficina_retorno", {"campaign_contract": 10, "campaign_completed": 9, "contract_complete": true, "health": 1, "mission_10": {"veyr_detained": true, "evidence_published": true, "rusk_rescued": true}})
 change_scene_to_file("res://scenes/oficina.tscn")
 await scene_changed
 var office = current_scene
 assert(office.state.health == 3)
 for number in range(1, 11):
  office.state["campaign_contract"] = number
  assert(office.REACTIONS[number - 1].size() >= 2)
  for person in office.REACTIONS[number - 1]:
   assert(not office._reaction(person, "").is_empty())
 office.state["campaign_contract"] = 10
 office.player.position = Vector2(690, 144)
 office.interact()
 assert(current_scene == office) # No embarcar antes del cierre.
 office.get_child(-1).queue_free()
 office.player.position = Vector2(155, 144)
 office.interact()
 assert(office.state.paid and office.state.campaign_completed == 10)
 var dialogue = office.get_child(-1)
 assert(dialogue.lines.size() == 11)
 for i in 11:
  var event = InputEventKey.new()
  event.keycode = KEY_D
  event.pressed = true
  dialogue._input(event)
 office.player.position = Vector2(690, 144)
 office.interact()
 await scene_changed
 assert(current_scene.scene_file_path.ends_with("final_campana.tscn"))
 assert(get_meta("campana_final").mission_10.evidence_published)
 print("Final Oficina: cierre, diálogo, salud y embarque verificados")
 quit()
