extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 var game = load("res://mimesis/mimesis.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.set_physics_process(false)
 game.dialogos.clear()
 game.fase = "reflejos"
 game.x = 301
 game.y = 144
 game._physics_process(0.01)
 assert(game.fase == "reflejos" and game.x <= 290)
 game.x = 70
 game.y = 144
 game._interactuar()
 assert(game.fragmentos[0] and not game.fragmentos[1])
 game.dialogos.clear()
 game.x = 235
 game._interactuar()
 assert(game.fragmentos.all(func(v): return v))
 game.dialogos.clear()
 game.x = 160
 game.y = 110
 game.salud = 3
 game.invulnerable = 0
 game.haz_reloj = 1.5
 game._physics_process(0.01)
 assert(game.salud == 3) # El salto evita la descarga.
 game.x = 160
 game.y = 144
 game.salud = 1
 game.invulnerable = 0
 game.haz_reloj = 1.5
 game._physics_process(0.01)
 assert(game.salud == 3 and game.x == 35 and game.fragmentos.all(func(v): return v))
 print("Reflejos: registros y recuperación conservada comprobados")
 game.queue_free()
 await process_frame
 quit()
