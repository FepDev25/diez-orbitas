extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 var game = load("res://mimesis/mimesis.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.set_physics_process(false)
 game.dialogos.clear()
 game.fase = "jefe"
 game.objetivo_x = 245
 game.jefe_vida = 3
 game.x = 195
 game.y = 144
 game.direccion = 1
 game.reloj = 0.9
 game._interactuar()
 assert(not game.lector) # No escanear durante ataque.
 game.reloj = 1.4
 game.direccion = -1
 game._interactuar()
 assert(not game.lector) # Hay que mirar al objetivo.
 game.direccion = 1
 game.x = 160
 game._interactuar()
 assert(not game.lector) # Fuera de alcance.
 game.x = 175 # Exactamente 70 px queda fuera.
 game._interactuar()
 assert(not game.lector)
 game.x = 195
 game.y = 105
 game._interactuar()
 assert(not game.lector) # Fuera de altura.
 game.y = 144
 game.reloj = 2.8
 game._interactuar()
 assert(not game.lector) # Fin de la ventana.
 game.reloj = 1.15
 game._interactuar()
 assert(game.lector and not game.dialogos.is_empty())
 print("Lector: ventana, orientación y alcance comprobados")
 game.queue_free()
 await process_frame
 quit()
