extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 var audio = root.get_node("AudioJuego")
 assert(audio.music.playing and audio.music.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
 assert(audio.music.stream.loop_end > 0)
 audio.play_effect("interfaz")
 assert(audio.effects.playing)
 var event := InputEventKey.new()
 event.keycode = KEY_M
 event.pressed = true
 root.push_input(event)
 await process_frame
 assert(audio.muted and audio.music.stream_paused and not audio.effects.playing)
 audio.play_effect("disparo")
 assert(not audio.effects.playing)
 root.push_input(event)
 await process_frame
 assert(not audio.muted and not audio.music.stream_paused)
 audio.play_effect("impacto")
 assert(audio.effects.playing)
 audio.set_muted(true)
 audio.music.stop()
 await create_timer(0.3).timeout
 print("Audio: bucle, efectos y silencio con M comprobados")
 quit()
