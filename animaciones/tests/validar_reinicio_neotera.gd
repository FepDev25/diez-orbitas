extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	set_meta("campana_estado", {"campaign_contract": 5, "campaign_completed": 4, "mission_4": {"three_cuts_clue": true}, "travel_5": {"sos": "seguir"}})
	set_meta("campana_etapa", "nivel")
	change_scene_to_file("res://scenes/campana_anfitrion.tscn")
	await scene_changed
	await process_frame
	var event := InputEventKey.new()
	event.keycode = KEY_R
	event.pressed = true
	Input.parse_input_event(event)
	await scene_changed
	await process_frame
	assert(current_scene.module.scene_file_path.ends_with("neotera_mvp.tscn"))
	assert(current_scene.state.mission_4.three_cuts_clue and current_scene.state.travel_5.sos == "seguir")
	assert(not current_scene.module.security_released and current_scene.module.security_gate.collision_layer == 1)
	print("R en Neotera reinicia estación y conserva pistas y viaje")
	quit()
