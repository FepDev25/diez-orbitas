extends SceneTree

# Escenarios aislados: viaje real con y sin respuesta; también escena sin anfitrión.
var fallos := 0
func check(value: bool, message: String) -> void:
	if not value:
		fallos += 1
		printerr("FALLO: ", message)
func frames(n: int) -> void:
	for i in n: await physics_frame
func tap(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await frames(3)
	event.pressed = false
	Input.parse_input_event(event)
	await frames(3)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	for number in [6, 7]:
		var path := "brevia" if number == 6 else "dominio_aureo"
		var isolated = load("res://misiones_06_07/" + path + ".tscn").instantiate()
		root.add_child(isolated)
		await frames(2)
		var baseline: Array = isolated.talk.duplicate()
		isolated.queue_free()
		await process_frame
		for answer in [false, true]:
			set_meta("campana_estado", {"campaign_contract": number})
			set_meta("campana_etapa", "viaje")
			change_scene_to_file("res://scenes/campana_anfitrion.tscn")
			await scene_changed
			await frames(5)
			var host = current_scene
			if answer: await tap(KEY_D)
			for i in 900:
				if host.module.scene_file_path.ends_with(path + ".tscn"): break
				await physics_frame
			check(host.module.scene_file_path.ends_with(path + ".tscn"), "llegada %d" % number)
			var outcome: String = host.state.get("travel_%d" % number, {}).get("incidente_resultado", "")
			check(outcome == ("aviso_enviado" if number == 6 else "senal_registrada") if answer else outcome == "sin_respuesta", "resultado real %d" % number)
			check(host.module.talk.size() == baseline.size() + int(answer), "diálogo contextual %d respuesta %s" % [number, answer])
			if answer:
				check("aviso" in host.module.talk.back().to_lower() if number == 6 else "señal" in host.module.talk.back().to_lower(), "línea contextual %d" % number)
				await tap(KEY_R)
				await frames(5)
				host = current_scene
				check(host.module.talk.size() == baseline.size() + 1, "contexto sobrevive R %d" % number)
	print("Contexto de viajes 6–7: ", "OK" if fallos == 0 else "%d fallos" % fallos)
	quit(1 if fallos else 0)
