extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 var game = load("res://misiones_06_07/dominio_aureo.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.set_physics_process(false)
 game.talk.clear()
 game.phase = 0
 game.x = 348
 game.y = 148
 game.clock = 0.1
 game._physics_process(0.01)
 assert(game.alarm) # El cono activo dispara la alarma.
 game.x = 500
 var before: float = game.guard_x
 game._physics_process(0.1)
 assert(game.guard_x < before) # La guardia responde.
 game.guard_x = 540
 game.guard2_x = 650
 game.x = 500
 game.facing = 1
 game.y = 100
 game.shot_delay = 0
 game.shoot()
 assert(game.enemy_health == 2)
 game.y = 148
 game.x = 400 # Fuera del trazo visible de 130 px.
 game.shot_delay = 0
 game.shoot()
 assert(game.enemy_health == 2)
 game.x = 500
 game.shot_delay = 0
 game.shoot()
 assert(game.enemy_health == 1)
 game.enemy_dead = true
 game.x = 610
 game.y = 100
 game.shot_delay = 0
 game.shoot()
 assert(game.guard2_health == 2)
 game.y = 148
 game.shot_delay = 0
 game.shoot()
 assert(game.guard2_health == 1)
 print("Dominio: disparos a ambos guardias respetan altura")
 game.queue_free()
 await process_frame
 quit()
