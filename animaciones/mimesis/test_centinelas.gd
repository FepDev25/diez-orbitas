extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 var scene = load('res://mimesis/mimesis.tscn').instantiate()
 root.add_child(scene)
 await process_frame
 var frames: SpriteFrames = scene.get('centinela_frames')
 if frames == null:
  push_error('Falta el centinela original de Mímesis')
  quit(1)
  return
 for name in ['idle', 'walk', 'anticipation', 'attack', 'recovery']:
  if not frames.has_animation(name) or frames.get_frame_count(name) == 0:
   push_error('Falta pose: ' + name)
   quit(1)
   return
 if frames.get_frame_count('walk') < 4:
  push_error('La patrulla necesita un ciclo de caminar')
  quit(1)
  return
 if scene.enemigo.sprite_frames != frames or scene.enemigo.offset != Vector2(-24, -48):
  push_error('El encuentro no usa el centinela original anclado')
  quit(1)
  return
 var guardian: SpriteFrames = scene.get('guardian_frames')
 if guardian == null or not guardian.has_animation('move') or guardian.get_frame_count('attack') == 0:
  push_error('Faltan poses del guardián original')
  quit(1)
  return
 scene._enemigo(guardian, Vector2(-24, -48))
 if scene.enemigo.sprite_frames != guardian or scene.enemigo.offset != Vector2(-24, -48):
  push_error('El segundo encuentro no usa el guardián anclado')
  quit(1)
  return
 print('Centinelas Mímesis: poses y anclaje integrados')
 quit()
