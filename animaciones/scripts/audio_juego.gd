extends Node

const MUSIC = preload("res://audio/musica.wav")
const SOUNDS = {
 "interfaz": preload("res://audio/interfaz.wav"),
 "disparo": preload("res://audio/disparo.wav"),
 "impacto": preload("res://audio/impacto.wav"),
}
var muted := false
var music: AudioStreamPlayer
var effects: AudioStreamPlayer

func _ready() -> void:
 music = AudioStreamPlayer.new()
 music.name = "Musica"
 var loop = MUSIC.duplicate()
 loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
 loop.loop_begin = 0
 loop.loop_end = int(loop.data.size() / 2)
 music.stream = loop
 music.volume_db = -12
 add_child(music)
 effects = AudioStreamPlayer.new()
 effects.name = "Efectos"
 effects.volume_db = -8
 add_child(effects)
 if DisplayServer.get_name() != "headless": music.play()

func play_effect(kind: String) -> void:
 if muted or DisplayServer.get_name() == "headless" or not SOUNDS.has(kind): return
 effects.stream = SOUNDS[kind]
 effects.play()

func set_muted(value: bool) -> void:
 muted = value
 music.stream_paused = muted
 if muted: effects.stop()

func _input(event: InputEvent) -> void:
 if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
  set_muted(not muted)

func _exit_tree() -> void:
 if is_instance_valid(music):
  music.stop()
  music.stream = null
 if is_instance_valid(effects):
  effects.stop()
  effects.stream = null
