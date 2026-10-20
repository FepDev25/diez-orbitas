extends SceneTree

var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)


func _run() -> void:
	for path in ["galeria", "nico_idle", "nico_walk"]:
		var scene := load("res://scenes/%s.tscn" % path) as PackedScene
		check(scene != null, "No carga la escena: " + path)
		if scene == null:
			continue
		var instance := scene.instantiate()
		root.add_child(instance)
		current_scene = instance
		await process_frame
		var sprites := instance.find_children("*", "AnimatedSprite2D")
		check(sprites.size() == (2 if path == "galeria" else 1), "Número de sprites: " + path)
		var samples: Array[Dictionary] = []
		for node in sprites:
			var sprite := node as AnimatedSprite2D
			var name := sprite.animation
			var count := 4 if name == &"idle" else 8
			var fps := 6.0 if name == &"idle" else 10.0
			check(sprite.is_playing(), "No reproduce: " + path)
			check(sprite.sprite_frames.get_frame_count(name) == count, "Frames: " + path)
			check(sprite.sprite_frames.get_animation_speed(name) == fps, "FPS: " + path)
			for index in range(count):
				var texture := sprite.sprite_frames.get_frame_texture(name, index)
				check(texture.get_size() == Vector2(32, 48), "Tamaño de frame: " + path)
			var sample := {"seen": {}, "loops": 0}
			sample.seen[sprite.frame] = true
			sprite.frame_changed.connect(func(): sample.seen[sprite.frame] = true)
			sprite.animation_looped.connect(func(): sample.loops += 1)
			samples.append(sample)
		await create_timer(1.1).timeout
		for index in range(sprites.size()):
			var sprite := sprites[index] as AnimatedSprite2D
			var expected := sprite.sprite_frames.get_frame_count(sprite.animation)
			check(samples[index].seen.size() == expected, "No recorre todos los frames: " + path)
			check(samples[index].loops > 0, "No completa el bucle: " + path)
			sprite.pause()
		var paused: Array[int] = []
		for sprite in sprites:
			paused.append(sprite.frame)
		await create_timer(0.25).timeout
		for index in range(sprites.size()):
			check(sprites[index].frame == paused[index], "La pausa no conserva frame: " + path)
		instance.queue_free()
		await process_frame
		print("Validado: ", path)
	if failures.is_empty():
		print("PASS: escenas, frames, FPS, reproducción, bucle y pausa de Nico V2.")
	quit(0 if failures.is_empty() else 1)
