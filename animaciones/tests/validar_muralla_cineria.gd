extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 change_scene_to_file("res://scenes/cineria_mvp.tscn")
 await scene_changed
 var level = current_scene
 level.lines.clear()
 level._update_dialog()
 level.player.position = Vector2(585, 160)
 level.interact()
 assert(not level.muralla_open) # La palanca no se alcanza desde el suelo.
 level.player.position = Vector2(690, 160)
 await physics_frame
 var hit = level.player.move_and_collide(Vector2(40, 0))
 assert(hit != null and hit.get_collider() == level.muralla_gate)
 level.player.position = Vector2(585, 104)
 level.interact()
 assert(level.muralla_open and level.muralla_gate.collision_layer == 0)
 print("Cineria: paso cerrado y palanca elevada comprobados")
 quit()
