extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 var level = load("res://scenes/cineria_mvp.tscn").instantiate()
 root.add_child(level)
 await process_frame
 level.lines.clear()
 level._update_dialog()
 level.player.position = Vector2(315, 95)
 level.player.velocity = Vector2.ZERO
 var warned := false
 for i in 100:
  await physics_frame
  if level.beam_stress >= 0.6: warned = true
  if level.beam_fallen: break
 assert(warned)
 assert(level.beam_fallen and level.beam_body.collision_layer == 0)
 # La caída es recuperable y no modifica el resultado del contrato.
 for i in 230:
  await physics_frame
  if not level.beam_fallen and level.player.position.y > 130: break
 assert(not level.beam_fallen and level.beam_body.collision_layer == 1)
 assert(level.player.position.x < 300 and level.result.is_empty())
 print("Cineria: viga cae, restaura y permite recuperación")
 level.queue_free()
 await process_frame
 quit()
