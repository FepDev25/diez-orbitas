extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
 for path in ['res://misiones_06_07/brevia.tscn', 'res://misiones_06_07/dominio_aureo.tscn']:
  var scene = load(path).instantiate()
  root.add_child(scene)
  await process_frame
  if not scene.has_method('desplazamiento_fondo'):
   push_error('Falta desplazamiento de planos: ' + path)
   quit(1); return
  scene.x = 160
  var a: Vector2i = scene.desplazamiento_fondo()
  scene.x = 800
  var b: Vector2i = scene.desplazamiento_fondo()
  if a != Vector2i.ZERO or b != Vector2i(96, 224):
   push_error('Desplazamiento incorrecto: ' + path)
   quit(1); return
  scene.queue_free()
  await process_frame
 print('Planos Brevía/Dominio: desplazamientos enteros comprobados')
 quit()
