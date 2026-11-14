extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 var game = load("res://misiones_06_07/dominio_aureo.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.set_physics_process(false)
 game.talk.clear()
 assert(not game.alarma_acceso_abierto)
 game.alarm = true
 game.x = 710
 game.y = 148
 game.interact()
 assert(game.alarma_panel_tiempo > 0 and not game.alarma_acceso_abierto)
 game.talk.clear()
 game._physics_process(1.0)
 assert(not game.alarma_acceso_abierto)
 game._physics_process(2.0)
 assert(game.alarma_acceso_abierto and game.alarm)
 print("Dominio: alarma bloquea y consola reabre sin desactivar guardias")
 game.queue_free()
 await process_frame
 quit()
