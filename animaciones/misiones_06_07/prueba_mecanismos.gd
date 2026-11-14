extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 change_scene_to_file("res://misiones_06_07/brevia.tscn")
 await scene_changed
 var game = current_scene
 game.clock = 1.1 # puerta x=300 cerrada
 assert(game.gate_is_closed(300.0))
 assert(game.gate_limit(280, 315, 300) == 290)
 assert(game.gate_limit(320, 285, 300) == 310)
 assert(game.gate_limit(295, 285, 300) == 285)
 game.clock = 0.0
 assert(not game.gate_is_closed(300.0))
 assert(game.gate_limit(280, 315, 300) == 315)
 game.talk.clear()
 game.x = 200
 var before: float = game.miro_x
 game._physics_process(0.1)
 assert(game.miro_x > before and game.miro_huyendo)
 # La huida continúa sin avanzar a Nico y se detiene ante puerta cerrada.
 game.x = 100
 game.miro_x = 290
 game.clock = 1.0
 game._physics_process(0.1)
 assert(game.miro_x == 290 and game.miro_esperando)
 game.clock = 0.0
 game._physics_process(0.1)
 assert(game.miro_x > 290 and not game.miro_esperando)
 change_scene_to_file("res://misiones_06_07/dominio_aureo.tscn")
 await scene_changed
 game = current_scene
 game.clock = 0.1
 game.x = 348
 game.y = 148
 assert(game.camera_detects(348.0))
 game.x = 450
 assert(not game.camera_detects(348.0))
 game.clock = 2.1
 game.x = 348
 assert(not game.camera_detects(348.0))
 game.phase = 1
 game.x = 800
 game.y = 148
 game.facing = 1
 game.boss_clock = 1.0
 game.shoot()
 assert(game.boss_health == 3 and game.blocked_flash > 0)
 game.shot_delay = 0
 game.boss_clock = 2.2
 game.shoot()
 assert(game.boss_health == 2)
 print("Brevía/Dominio: puertas, persecución, cámaras y escudo verificados")
 quit()
