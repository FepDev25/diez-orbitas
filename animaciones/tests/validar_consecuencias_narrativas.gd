extends SceneTree
const CAMP = preload("res://scripts/campana.gd")
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 assert("ejecución" in CAMP.BRIEFINGS[3][1][1])
 for number in [4, 7]:
  set_meta("oficina_retorno", {"campaign_contract": number, "contract_complete": true, "mission_4": {"payment_withheld": true}, "mission_7": {"delivery_refused": true}})
  change_scene_to_file("res://scenes/oficina.tscn")
  await scene_changed
  var office = current_scene
  office.player.position = Vector2(155, 144)
  office.interact()
  var lines: Array = office.get_child(-1).lines
  assert(office.state.campaign_completed == number)
  assert(lines.all(func(line): return line[0] != "BANCO TERRESTRE"))
  assert("retenido" in lines[0][1] if number == 4 else "rechazaste" in lines[0][1])
 change_scene_to_file("res://misiones_08_09/ultima_brasa.tscn")
 await scene_changed
 var level = current_scene
 level.capturado = true
 level.piezas = [false, false]
 level.nico.position = Vector2(level.CARGAMENTO_X, 160)
 level.interactuar()
 assert(level.terminado)
 var narration: String = level.dialogo + " ".join(level.dialogo_restante)
 assert("cuando regreses" in narration and "La Oficina paga el contrato" not in narration)
 print("Consecuencias: orden de Cineria, rechazos y cobro posterior verificados")
 quit()
