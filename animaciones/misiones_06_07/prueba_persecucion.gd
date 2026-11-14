extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 var game = load("res://misiones_06_07/brevia.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.set_physics_process(false)
 game.talk.clear()
 game.miro_huyendo = true
 game.miro_x = 250
 game.x = 225
 game.y = 148
 game.interact()
 assert(game.credencial and game.acceso_archivo)
 game.credencial = false
 game.acceso_archivo = false
 game.miro_x = 770
 game.x = 710
 game.talk.clear()
 game.interact()
 assert(game.archivo_tiempo > 0 and not game.acceso_archivo)
 game.talk.clear()
 game._physics_process(1.0)
 assert(not game.acceso_archivo)
 game._physics_process(2.0)
 assert(game.acceso_archivo)
 print("Persecución: credencial y apertura alternativa comprobadas")
 game.queue_free()
 await process_frame
 quit()
