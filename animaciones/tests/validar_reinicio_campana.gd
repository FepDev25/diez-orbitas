extends SceneTree

# Preparar cada contrato aísla el reinicio; la acción probada es la tecla real R.
func frames(n: int) -> void:
	for i in n: await process_frame

func press_r() -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_R
	e.physical_keycode = KEY_R
	e.pressed = true
	Input.parse_input_event(e)
	await frames(2)
	e.pressed = false
	Input.parse_input_event(e)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for number in range(2, 11):
		var state := {"campaign_contract": number, "campaign_completed": number - 1, "accepted": true, "marker": "progreso anterior"}
		set_meta("campana_estado", state)
		set_meta("campana_etapa", "nivel")
		change_scene_to_file("res://scenes/campana_anfitrion.tscn")
		await scene_changed
		await frames(5)
		var host = current_scene
		var previous = host.module
		await press_r()
		await frames(8)
		host = current_scene
		if not is_instance_valid(host) or not host.scene_file_path.ends_with("campana_anfitrion.tscn") or host.number != number or host.state.get("marker") != "progreso anterior" or host.state.get("campaign_completed") != number - 1:
			printerr("REINICIO FALLIDO contrato ", number)
			quit(1)
			return
		if number >= 4 and is_instance_valid(previous):
			printerr("REINICIO NO RECREA MÓDULO ", number)
			quit(1)
			return
		print("REINICIO OK contrato ", number)
	quit(0)
