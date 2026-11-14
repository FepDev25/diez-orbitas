extends SceneTree

var failures := 0
var checks := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func frames(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame

func key(code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	await process_frame

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	# Inicio preparado en Oficina para Cineria; sin recolocar a Nico ni avanzar relojes.
	set_meta("oficina_retorno", {"campaign_contract": 4, "campaign_completed": 3, "accepted": true, "marker": "conservado"})
	change_scene_to_file("res://scenes/oficina.tscn")
	await scene_changed
	await frames(10)
	await key(KEY_RIGHT, true)
	await frames(25)
	await key(KEY_RIGHT, false)
	await key(KEY_D, true)
	await key(KEY_D, false)
	await frames(10)
	check(current_scene.scene_file_path.ends_with("hangar_transicion.tscn"), "Oficina conecta al despegue")
	await frames(310)
	check(current_scene.scene_file_path.ends_with("campana_anfitrion.tscn"), "Despegue conecta al anfitrión")
	var host = current_scene
	check(host.module.contrato == 4 and host.state.marker == "conservado", "Viaje recibe contrato y estado")
	# Volar a la ruta superior con flecha; se ejecutan los 14 segundos completos.
	await key(KEY_UP, true)
	await frames(40)
	await key(KEY_UP, false)
	await frames(860)
	check(host.module.scene_file_path.ends_with("cineria_mvp.tscn") and host.state.has("travel_4") and is_instance_valid(host.module.player), "Viaje completo aterriza en Cineria con Nico")
	await key(KEY_R, true)
	await key(KEY_R, false)
	await frames(5)
	host = current_scene
	check(host.module.scene_file_path.ends_with("cineria_mvp.tscn") and host.state.marker == "conservado" and host.state.has("travel_4"), "R reinicia nivel sin perder estado ni repetir viaje")
	# Contrato de señales: se simulan resoluciones, no se juega cada misión.
	for number in range(2, 11):
		set_meta("campana_estado", {"campaign_contract": number, "campaign_completed": number - 1, "accepted": true, "marker": "conservado", "mission_5": {"biometric_reader": true}, "mission_9": {"mimesis_chart": true}})
		set_meta("campana_etapa", "nivel")
		change_scene_to_file("res://scenes/campana_anfitrion.tscn")
		await scene_changed
		host = current_scene
		await process_frame
		var level = host.module
		check(level != null and level.scene_file_path == host.LEVELS[number], "Escena correcta %d" % number)
		if number in [2, 3]:
			check(is_instance_valid(level.player), "Nico creado en destino %d" % number)
			level.finished = true
			level.contract_resolved.emit("heliade" if number == 2 else "nocturna", {"captured": true, "evidence_recovered": true})
			host.wait_time = 0
		elif number in [4, 5]:
			level.completed.emit({"world": "cineria" if number == 4 else "neotera"})
			await frames(2)
			check(current_scene == host and not host.state.get("contract_complete", false), "Espera diálogo final %d" % number)
			level.lines.clear()
		elif number in [6, 7]:
			level.mission_completed.emit({"mission": number, "completed": true})
			await frames(2)
			check(current_scene == host and not host.state.get("contract_complete", false), "Espera diálogo final %d" % number)
			level.talk.clear()
		elif number in [8, 9]:
			level.mission_completed.emit({"mission": number, "complete": true, "puente_rearmado": number == 8, "reserva_refugio": number == 9})
			await frames(2)
			check(current_scene == host and not host.state.get("contract_complete", false), "Espera diálogo final %d" % number)
			level.dialogo = ""
		else:
			level.finalizado.emit({"contract_complete": true, "veyr_detained": true, "evidence_published": true, "rusk_rescued": true})
		await frames(4)
		check(current_scene.scene_file_path.ends_with("hangar_transicion.tscn") and current_scene.returning, "Regreso %d" % number)
		check(current_scene.state.get("contract_complete", false) and current_scene.state.get("marker") == "conservado" and current_scene.state.has("mission_%d" % number), "Resultado y estado preservados %d" % number)
		if number == 8:
			check(current_scene.state.get("mission_8", {}).get("puente_rearmado", false), "Rearme de puente preservado en campaña")
		if number == 9:
			check(current_scene.state.get("mission_9", {}).get("reserva_refugio", false), "Reserva del refugio preservada en campaña")
	print("Integración campaña: %d comprobaciones, %d fallos; señales de niveles simuladas" % [checks, failures])
	quit(0 if failures == 0 else 1)
