extends SceneTree

# Usa tiempo real e InputEventKey; nunca adelanta el reloj ni recoloca objetos.
const TRIP = preload("res://scenes/viajes_contratos.tscn")
var result: Dictionary = {}
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func on_done(contract: int, data: Dictionary) -> void:
	result = {"contract": contract, "data": data}

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func tap(code: Key) -> void:
	key(code, true)
	key(code, false)

func run() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/opencode/viajes_revision")
	var flights := [2, 3, 3, 4, 5, 6, 7, 8, 9, 10]
	var sos_visit := 0
	for contract in flights:
		result = {}
		var trip = TRIP.instantiate()
		trip.contrato = contract
		trip.viaje_terminado.connect(on_done)
		root.add_child(trip)
		await create_timer(0.4).timeout
		if contract == 3:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("/tmp/opencode/viajes_revision/03_sos.png")
			sos_visit += 1
			tap(KEY_A if sos_visit == 1 else KEY_D)
		await create_timer(0.2).timeout
		await RenderingServer.frame_post_draw
		var capture := "%02d" % contract
		if contract == 3:
			capture += "_ayudar" if sos_visit == 1 else "_seguir"
		root.get_texture().get_image().save_png("/tmp/opencode/viajes_revision/%s.png" % capture)
		var start := Time.get_ticks_msec()
		var last_shot := 0
		var held := 0
		while result.is_empty() and Time.get_ticks_msec() - start < 25000:
			var target_y := 40.0
			if contract == 3 and not trip.pirates.is_empty():
				target_y = trip.pirates[0].y
				if absf(trip.ship.position.y - target_y) < 4.0 and Time.get_ticks_msec() - last_shot > 550:
					tap(KEY_A)
					last_shot = Time.get_ticks_msec()
			var next := 0
			if trip.ship.position.y > target_y + 2:
				next = KEY_UP
			elif trip.ship.position.y < target_y - 2:
				next = KEY_DOWN
			if next != held:
				if held != 0:
					key(held as Key, false)
				if next != 0:
					key(next as Key, true)
				held = next
			await create_timer(0.05).timeout
		if held != 0:
			key(held as Key, false)
		var expected := "ayudar" if sos_visit == 1 else "seguir"
		var ok: bool = not result.is_empty() and result.contract == contract and (contract != 3 or result.data.sos == expected)
		print("Contrato %d: %s, resultado=%s, tiempo=%.1fs" % [contract, "OK" if ok else "FALLO", result, (Time.get_ticks_msec() - start) / 1000.0])
		if not ok:
			failures += 1
		trip.queue_free()
		await process_frame
	print("Viajes tiempo real: %d fallos" % failures)
	quit(0 if failures == 0 else 1)
