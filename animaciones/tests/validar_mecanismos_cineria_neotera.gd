extends SceneTree

func _initialize() -> void:
 run.call_deferred()

func run() -> void:
 change_scene_to_file("res://scenes/cineria_mvp.tscn")
 await scene_changed
 var room = current_scene
 assert(room.platforms.size() == 5)
 assert(room.platforms[0].end.x < room.platforms[1].position.x)
 assert(room.platforms[1].end.x < room.platforms[2].position.x)
 change_scene_to_file("res://scenes/neotera_mvp.tscn")
 await scene_changed
 room = current_scene
 room.lines.clear()
 room.player.active = false
 room.player.position = Vector2(390, 160)
 await physics_frame
 var hit = room.player.move_and_collide(Vector2(50, 0))
 assert(hit != null and hit.get_collider() == room.access_gate)
 room.player.position = Vector2(340, 160)
 room.interact()
 assert(room.gate_open and room.access_gate.collision_layer == 0)
 room.lines.clear()
 room.clock = 0.2
 room.player.position = Vector2(575, 160)
 await physics_frame
 await physics_frame
 hit = room.player.move_and_collide(Vector2(-50, 0))
 assert(hit != null and hit.get_collider() == room.timed_gate)
 room.clock = 2.5
 await physics_frame
 await physics_frame
 assert(room.timed_gate.collision_layer == 0)
 room.player.position = Vector2(553, 160)
 room.clock = 0.2
 await physics_frame
 await physics_frame
 assert(room.timed_gate.collision_layer == 0)
 print("Mecanismos: vigas, acceso, puerta en ambos estados y seguridad comprobados")
 quit()
