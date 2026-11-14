extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 var level = load("res://scenes/neotera_mvp.tscn").instantiate()
 root.add_child(level)
 await process_frame
 level.lines.clear()
 level._update_dialog()
 level.phase = 2
 level.player.position = Vector2(920, 160)
 await physics_frame
 var hit = level.player.move_and_collide(Vector2(40, 0))
 assert(hit != null and hit.get_collider() == level.exit_gate)
 level.player.position = Vector2(1170, 160)
 level.interact()
 assert(not level.finished and not level.vox_captured)
 level.player.position = Vector2(850, 160)
 level.interact()
 assert(level.vox_captured and level.exit_gate.collision_layer == 0)
 assert(not level.finished)
 level.lines.clear()
 level._update_dialog()
 level.set_physics_process(false)
 level.player.position = Vector2(1040, 160)
 level.clock = 1.3
 level._physics_process(0.01)
 assert(level.player.health == 2) # Pulso activo en suelo.
 level.player.position = Vector2(1040, 110)
 level.player.invulnerable = 0
 level.hit_cooldown = 0
 level.clock = 1.3
 level._physics_process(0.01)
 assert(level.player.health == 2) # Salto evita el pulso.
 level.player.position = Vector2(1170, 160)
 level.interact()
 assert(level.finished and level.result.vox_captured and level.result.biometric_reader)
 print("Neotera: captura y control requieren orden y proximidad")
 level.queue_free()
 await process_frame
 quit()
