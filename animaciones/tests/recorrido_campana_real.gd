extends SceneTree

# Solo se generan teclas y se consultan estados. Nunca se colocan actores,
# alteran relojes o emiten señales. Un límite convierte bloqueos en fallos.
var held := {}
var level: Node

func cn_fail(message: String) -> bool:
	printerr(message)
	return false

func key(code: int, down: bool) -> void:
	if held.get(code, false) == down: return
	held[code] = down
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)

func frames(n: int) -> void:
	for i in n: await physics_frame

func tap(code: int) -> void:
	key(code, true)
	await frames(3)
	key(code, false)
	await frames(3)

func wait_scene(suffix: String, limit: int) -> bool:
	for i in limit:
		if is_instance_valid(current_scene) and current_scene.scene_file_path.ends_with(suffix): return true
		await physics_frame
	return false

func walk_to(target: float, limit: int = 900) -> bool:
	var room = current_scene
	key(KEY_RIGHT, true)
	key(KEY_S, true)
	for i in limit:
		if not is_instance_valid(room) or current_scene != room: break
		if room.player.position.x >= target: break
		if room.player.health <= 0: break
		if room.scene_file_path.ends_with("ferruna_sala_01.tscn") or room.scene_file_path.ends_with("ferruna_sala_03.tscn"):
			if i % 45 == 0: key(KEY_UP, true)
			if i % 45 == 4: key(KEY_UP, false)
			if i % 35 == 0: key(KEY_A, true)
			if i % 35 == 3: key(KEY_A, false)
		await physics_frame
	key(KEY_RIGHT, false)
	key(KEY_S, false)
	key(KEY_UP, false)
	key(KEY_A, false)
	return is_instance_valid(room) and current_scene == room and room.player.position.x >= target and room.player.health > 0

# Rutas de los contratos 2 y 3: solo entrada de teclado; los estados se leen
# para sincronizarse con animaciones y fallar si no se alcanza cada objetivo.
func orbit_walk(level: Node, target: float, limit := 1800) -> bool:
	key(KEY_RIGHT, true)
	for i in limit:
		if level.player.position.x >= target or level.player.health <= 0: break
		if i % 35 == 0 and level.player.is_on_floor(): key(KEY_UP, true)
		if i % 35 == 4: key(KEY_UP, false)
		if i % 33 == 0: key(KEY_A, true)
		if i % 33 == 3: key(KEY_A, false)
		await physics_frame
	key(KEY_RIGHT, false)
	key(KEY_UP, false)
	key(KEY_A, false)
	await frames(10)
	return level.player.position.x >= target - 4 and level.player.health > 0

func orbit_fight(level: Node, number: int) -> bool:
	for i in (1000 if number == 2 else 1200):
		if level.boss_health <= 0 or level.player.health <= 0: break
		if number == 2:
			key(KEY_UP, level.boss_phase > 1.06 and level.boss_phase < 1.14 and level.player.is_on_floor())
			key(KEY_A, level.boss_phase > 2.0 and i % 30 == 0)
		else:
			key(KEY_D, i % 180 == 0)
			key(KEY_A, i % 30 == 0)
			var danger := false
			for projectile in level.projectiles:
				var distance: float = projectile.position.x - level.player.position.x
				if absf(distance) < 38 and distance * projectile.direction < 0: danger = true
			key(KEY_UP, danger and level.player.is_on_floor())
		await physics_frame
	key(KEY_UP, false)
	key(KEY_A, false)
	key(KEY_D, false)
	return level.boss_health <= 0 and level.player.health > 0

func orbit_level(level: Node, number: int) -> bool:
	await frames(15)
	if not await orbit_walk(level, 75): return false
	for i in 6: await tap(KEY_D)
	if number == 2:
		if not await orbit_walk(level, 255): return false
		await tap(KEY_D)
	if not await orbit_walk(level, 350): return false
	for i in 10:
		await tap(KEY_A)
		await frames(32)
	if number == 2:
		if not await orbit_walk(level, 550): return false
		await tap(KEY_D)
	if not await orbit_walk(level, 600): return false
	for i in 10:
		await tap(KEY_A)
		await frames(32)
	if number == 2 and not (level.switches[0] and level.switches[1]): return false
	if not await orbit_walk(level, 965): return false
	if not await orbit_fight(level, number): return false
	if not await orbit_walk(level, level.boss_x - 30): return false
	await frames(50)
	await tap(KEY_D)
	if not await orbit_walk(level, 1200): return false
	await frames(50)
	await tap(KEY_D)
	return level.finished

func close_dialog() -> void:
	while is_instance_valid(level) and not level.lines.is_empty():
		await tap(KEY_D)

func go_to(target: float, running := false) -> bool:
	var attempts := 0
	key(KEY_S, running)
	while absf(level.player.position.x - target) > 3:
		if not level.lines.is_empty():
			key(KEY_LEFT, false)
			key(KEY_RIGHT, false)
			await close_dialog()
			key(KEY_S, running)
		attempts += 1
		if attempts > 360 or level.player.health <= 0:
			key(KEY_LEFT, false)
			key(KEY_RIGHT, false)
			key(KEY_S, false)
			return cn_fail("No se alcanzó x=%s desde %s; vida %s" % [target, level.player.position, level.player.health])
		var right: bool = level.player.position.x < target
		key(KEY_LEFT, not right)
		key(KEY_RIGHT, right)
		await frames(3)
	key(KEY_LEFT, false)
	key(KEY_RIGHT, false)
	key(KEY_S, false)
	await frames(3)
	return true

func shoot_until(property: String) -> bool:
	var attempts := 0
	while int(level.get(property)) > 0:
		attempts += 1
		if attempts > 40 or level.player.health <= 0:
			return cn_fail("Combate %s bloqueado, x=%s vida=%s" % [property, level.player.position, level.player.health])
		await tap(KEY_A)
		await frames(27)
	return true

func jump_to(target: float) -> bool:
	await tap(KEY_UP)
	if not await go_to(target, true): return false
	await frames(38)
	return true

func fight_boss(world: String) -> bool:
	var attempts := 0
	var initial_health: int = level.player.health
	var jumped_cycle := -1
	var fired_cycle := -1
	var jumps := 0
	while level.boss_hp > 0:
		attempts += 1
		if attempts > 1500 or level.player.health <= 0:
			return cn_fail("Combate final bloqueado: %s vida=%s" % [world, level.player.health])
		var cycle: int = int(level.boss_clock / 4.0)
		var t: float = fmod(level.boss_clock, 4.0)
		var jump_at := 0.65 if world == "cineria" else 1.1
		if jumped_cycle != cycle and t >= jump_at and t < jump_at + 0.15:
			if not level.player.is_on_floor(): return cn_fail("Nico no pudo reaccionar al aviso")
			await tap(KEY_UP)
			jumped_cycle = cycle
			jumps += 1
		elif fired_cycle != cycle and t >= 2.15 and t < 2.9:
			await tap(KEY_A)
			fired_cycle = cycle
		else:
			await frames(2)
	if jumps < 3 or level.player.health != initial_health:
		return cn_fail("La reacción no evitó el daño: %s saltos, %s vida" % [jumps, level.player.health])
	print("REACCIONES OK: %s saltos=%s" % [world, jumps])
	return true

func humanitarian_level(level: Node) -> void:
	var tiempo := 0.0
	var disparo := 0.0
	var salto := 0.0
	var charla := 0.0
	var ultimo_x := 0.0
	var quieto := 0.0
	var saltos_jefe := 0
	while tiempo < 120.0 and is_instance_valid(level) and not level.terminado and level.nico.health > 0:
		await physics_frame
		var dt := 1.0 / 60.0
		tiempo += dt
		disparo -= dt
		salto -= dt
		charla -= dt
		var x: float = level.nico.position.x
		if absf(x - ultimo_x) < 0.15: quieto += dt
		else: quieto = 0.0
		ultimo_x = x
		key(KEY_UP, false)
		key(KEY_A, false)
		key(KEY_D, false)
		if level.dialogo != "":
			key(KEY_RIGHT, false)
			if charla <= 0:
				key(KEY_D, true)
				charla = 0.3
			continue
		if not level.piezas.has(true):
			var destino: float = level.CARGAMENTO_X if level.capturado else level.jefe_x
			key(KEY_LEFT, x > destino + 15)
			key(KEY_RIGHT, x < destino - 15)
			if absf(x - destino) < 20 and charla <= 0:
				key(KEY_D, true)
				charla = 0.3
			continue
		var esperando_jefe: bool = not level.enemigos_vivos() and level.piezas.has(true) and x >= 740
		var enemigo_cerca := false
		var direccion := 1
		var regresar := false
		for enemigo in level.enemigos:
			var distancia: float = enemigo.x - x
			if enemigo.vida > 0 and distancia < -110: regresar = true
			var tapa: bool = minf(x, enemigo.x) < 648 and maxf(x, enemigo.x) > 600
			if enemigo.vida > 0 and absf(distancia) < 110 and not tapa:
				enemigo_cerca = true
				direccion = 1 if distancia > 0 else -1
				break
		if enemigo_cerca and level.nico.is_on_floor():
			key(KEY_LEFT, direccion < 0 and not level.nico.sprite.flip_h)
			key(KEY_RIGHT, direccion > 0 and level.nico.sprite.flip_h)
		elif esperando_jefe:
			key(KEY_LEFT, x > 752)
			key(KEY_RIGHT, x <= 752 and level.nico.sprite.flip_h)
		elif regresar:
			key(KEY_LEFT, true)
			key(KEY_RIGHT, false)
		else:
			key(KEY_LEFT, false)
			key(KEY_RIGHT, not esperando_jefe)
		key(KEY_S, false)
		if disparo <= 0:
			key(KEY_A, true)
			disparo = 0.5
		if not esperando_jefe and level.nico.is_on_floor() and salto <= 0 and (quieto > 0.25 or (x > 315 and x < 350)):
			key(KEY_UP, true)
			salto = 1.0
		elif esperando_jefe and level.nico.is_on_floor() and salto <= 0 and ((level.patron == 0 and level.jefe_reloj > 1.35 and level.jefe_reloj < 1.65) or (level.patron == 1 and level.jefe_reloj > 1.0 and level.jefe_reloj < 1.2)):
			key(KEY_UP, true)
			salto = 1.0
			saltos_jefe += 1

	for code in held.keys(): key(code, false)
	while is_instance_valid(level) and level.dialogo != "": await tap(KEY_D)

func mimesis_talk(juego: Node) -> void:
	var limit := 40
	while is_instance_valid(juego) and not juego.dialogos.is_empty() and limit > 0:
		await tap(KEY_D)
		limit -= 1

func mimesis_walk(juego: Node, code: int, condition: Callable, limit: int) -> bool:
	key(code, true)
	for i in limit:
		if condition.call(): break
		await physics_frame
	key(code, false)
	return condition.call()

func mimesis_level(juego: Node) -> bool:
	await mimesis_talk(juego)
	for zona in ["sendero", "ruinas"]:
		if juego.fase != zona: return false
		if not await mimesis_walk(juego, KEY_RIGHT, func(): return juego.x >= 72, 300): return false
		key(KEY_RIGHT, true)
		await tap(KEY_UP)
		for i in 240:
			if juego.x >= 125: break
			await physics_frame
		key(KEY_RIGHT, false)
		if juego.x < 125: return false
		if not await mimesis_walk(juego, KEY_RIGHT, func(): return juego.x >= juego.objetivo_x - 43, 300): return false
		var jumped := false
		for i in 540:
			if not juego.enemigo.visible: break
			if juego.enemigo_reloj < 1.3: jumped = false
			if juego.enemigo_reloj > 1.75 and juego.enemigo_reloj < 1.95 and not jumped:
				await tap(KEY_UP)
				jumped = true
			if juego.enemigo_reloj >= 2.5: await tap(KEY_A)
			await frames(3)
		if juego.enemigo.visible: return false
		if not await mimesis_walk(juego, KEY_RIGHT, func(): return juego.fase != zona, 360): return false
	await mimesis_talk(juego)
	if juego.fase != "reflejos": return false
	if not await mimesis_walk(juego, KEY_RIGHT, func(): return juego.x >= 65, 300): return false
	await tap(KEY_D)
	if not juego.fragmentos[0]: return false
	await mimesis_talk(juego)
	if not await mimesis_walk(juego, KEY_RIGHT, func(): return juego.x >= 110, 300): return false
	for i in 600:
		if juego.haz_reloj >= 2.0 and juego.haz_reloj < 2.2: break
		await physics_frame
	if not await mimesis_walk(juego, KEY_RIGHT, func(): return juego.x >= 230, 420): return false
	await tap(KEY_D)
	if not juego.fragmentos[1]: return false
	await mimesis_talk(juego)
	if not await mimesis_walk(juego, KEY_RIGHT, func(): return juego.fase != "reflejos", 300): return false
	await mimesis_talk(juego)
	if juego.fase != "jefe": return false
	if not await mimesis_walk(juego, KEY_RIGHT, func(): return juego.x >= 180, 420): return false
	for i in 300:
		if juego.reloj >= 1.15 and juego.reloj <= 1.5: break
		await physics_frame
	if not await mimesis_walk(juego, KEY_RIGHT, func(): return juego.x >= 203, 120): return false
	var jumped := false
	for i in 900:
		if juego.fase != "jefe": break
		if not juego.dialogos.is_empty(): await mimesis_talk(juego)
		elif juego.jefe_vida <= 3 and not juego.lector:
			if juego.reloj < 0.5: jumped = false
			if juego.reloj >= 0.55 and juego.reloj < 0.7 and not jumped:
				await tap(KEY_UP)
				jumped = true
			if juego.reloj >= 1.15: await tap(KEY_D)
			await frames(2)
		else:
			if juego.reloj < 0.5: jumped = false
			if juego.reloj >= 0.55 and juego.reloj < 0.7 and not jumped:
				await tap(KEY_UP)
				jumped = true
			if juego.reloj >= 1.15: await tap(KEY_A)
			await frames(3)
	if juego.fase != "ir_il": return false
	await mimesis_talk(juego)
	if not await mimesis_walk(juego, KEY_RIGHT, func(): return juego.x > 180, 180): return false
	await tap(KEY_D)
	await mimesis_talk(juego)
	if not await mimesis_walk(juego, KEY_LEFT, func(): return juego.x < 100, 300): return false
	await tap(KEY_D)
	await mimesis_talk(juego)
	if juego.fase != "fin" or not juego.pruebas: return false
	await tap(KEY_D)
	return true

func fail(message: String) -> void:
	for code in held.keys(): key(code, false)
	printerr("RECORRIDO REAL BLOQUEADO: ", message)
	quit(1)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://scenes/entrada.tscn")
	await scene_changed
	await frames(10)
	await tap(KEY_ENTER)
	if not await wait_scene("apertura_tierra.tscn", 120): return fail("el menú no abre la Tierra")
	for i in 7: await tap(KEY_D)
	if not await wait_scene("oficina.tscn", 120): return fail("apertura no llega a Oficina")
	await frames(10)
	if not await walk_to(130): return fail("no llega a Mara")
	await tap(KEY_D)
	for i in 3: await tap(KEY_D)
	if not current_scene.state.get("accepted", false): return fail("Mara no acepta Ferruna")
	if not await walk_to(663): return fail("no llega al hangar")
	await tap(KEY_D)
	if not await wait_scene("hangar_transicion.tscn", 120): return fail("no despega")
	if not await wait_scene("viaje_ferruna.tscn", 400): return fail("no inicia el viaje")
	key(KEY_UP, true)
	await frames(38)
	key(KEY_UP, false)
	if not await wait_scene("aterrizaje_ferruna.tscn", 1100): return fail("no completa vuelo de ida")
	if not await wait_scene("ferruna_sala_01.tscn", 400): return fail("no llega a Ferruna")
	await frames(15)
	print("RECORRIDO REAL: apertura → Oficina → Ferruna S1; salud ", current_scene.player.health)
	if not await walk_to(651, 1600): return fail("S1: no alcanza el panel; x=%s vida=%s" % [current_scene.player.position.x, current_scene.player.health])
	await frames(45)
	await tap(KEY_D)
	if not current_scene.gate_open: return fail("S1: panel no abre; x=%s y=%s vida=%s" % [current_scene.player.position.x, current_scene.player.position.y, current_scene.player.health])
	key(KEY_RIGHT, true)
	if not await wait_scene("ferruna_sala_02.tscn", 300): return fail("S1: no alcanza ascensor")
	key(KEY_RIGHT, false)
	print("RECORRIDO REAL: ascensor S2 alcanzado sin preparación")
	await frames(10)
	if not await walk_to(155): return fail("S2: no alcanza la plataforma")
	await frames(8)
	await tap(KEY_D)
	await frames(240)
	if current_scene.player.position.y > 150: return fail("S2: ascensor no subió")
	key(KEY_RIGHT, true)
	if not await wait_scene("ferruna_sala_03.tscn", 250): return fail("S2: no alcanza el depósito")
	key(KEY_RIGHT, false)
	await frames(10)
	print("RECORRIDO REAL: depósito S3 alcanzado; salud ", current_scene.player.health)
	if not await walk_to(595, 1300): return fail("S3: no atraviesa depósito; x=%s vida=%s" % [current_scene.player.position.x, current_scene.player.health])
	key(KEY_RIGHT, true)
	if not await wait_scene("ferruna_sala_04.tscn", 200): return fail("S3: no llega a la arena")
	key(KEY_RIGHT, false)
	print("RECORRIDO REAL: arena S4 alcanzada; salud ", current_scene.player.health)
	await frames(4)
	var fight = preload("res://tests/ayudante_jefe.gd").new(self, current_scene)
	if not await fight.fight(): return fail("S4: no derrota la perforadora con el recorrido existente")
	await frames(70)
	await tap(KEY_D)
	await tap(KEY_D)
	await tap(KEY_D)
	await frames(50)
	if not current_scene.carried_state.get("brakk_captured", false): return fail("S4: no captura a Brakk")
	key(KEY_S, true)
	key(KEY_LEFT, true)
	await tap(KEY_UP)
	if not await wait_scene("ferruna_sala_03.tscn", 400): return fail("S4: no regresa al depósito")
	key(KEY_LEFT, false)
	key(KEY_S, false)
	await frames(8)
	key(KEY_LEFT, true)
	for i in 160:
		if current_scene.player.position.x <= 550: break
		await physics_frame
	key(KEY_LEFT, false)
	await tap(KEY_D)
	if not current_scene.carried_state.get("contract_complete", false): return fail("S3: no recupera los núcleos")
	print("RECORRIDO REAL: Brakk capturado y núcleos recuperados")
	key(KEY_LEFT, true)
	key(KEY_S, true)
	for i in 600:
		if current_scene.scene_file_path.ends_with("ferruna_sala_02.tscn"): break
		if i % 45 == 0: key(KEY_UP, true)
		if i % 45 == 4: key(KEY_UP, false)
		await physics_frame
	key(KEY_UP, false)
	if not current_scene.scene_file_path.ends_with("ferruna_sala_02.tscn"): return fail("S3: no vuelve al ascensor; x=%s vida=%s" % [current_scene.player.position.x, current_scene.player.health])
	key(KEY_LEFT, false)
	key(KEY_S, false)
	await frames(8)
	key(KEY_LEFT, true)
	for i in 180:
		if current_scene.player.position.x <= 165: break
		await physics_frame
	key(KEY_LEFT, false)
	await frames(8)
	await tap(KEY_D)
	await frames(240)
	if current_scene.player.position.y < 300: return fail("S2: no baja el ascensor")
	key(KEY_LEFT, true)
	if not await wait_scene("ferruna_sala_01.tscn", 200): return fail("S2: no vuelve a S1")
	key(KEY_LEFT, false)
	await frames(10)
	key(KEY_LEFT, true)
	key(KEY_S, true)
	for i in 1000:
		if current_scene.player.position.x <= 150: break
		if current_scene.player.health <= 0: break
		if i % 45 == 0: key(KEY_UP, true)
		if i % 45 == 4: key(KEY_UP, false)
		await physics_frame
	key(KEY_LEFT, false)
	key(KEY_S, false)
	key(KEY_UP, false)
	await frames(35)
	await tap(KEY_D)
	await tap(KEY_D)
	await tap(KEY_D)
	if not await wait_scene("viaje_ferruna.tscn", 120): return fail("S1: no inicia regreso con Dorna; x=%s vida=%s" % [current_scene.player.position.x, current_scene.player.health])
	key(KEY_UP, true)
	await frames(38)
	key(KEY_UP, false)
	if not await wait_scene("hangar_transicion.tscn", 1100): return fail("no termina vuelo de regreso")
	if not await wait_scene("oficina.tscn", 400): return fail("no vuelve a Oficina")
	print("RECORRIDO REAL: Ferruna resuelta y regreso a Oficina")
	await frames(10)
	key(KEY_LEFT, true)
	key(KEY_S, true)
	for i in 500:
		if current_scene.player.position.x <= 180: break
		await physics_frame
	key(KEY_LEFT, false)
	key(KEY_S, false)
	await frames(4)
	await tap(KEY_D)
	for i in 4: await tap(KEY_D)
	if current_scene.state.get("campaign_completed", 0) != 1: return fail("Mara no cierra Ferruna")
	await tap(KEY_D)
	for i in 2: await tap(KEY_D)
	if current_scene.state.get("campaign_contract", 0) != 2 or not current_scene.state.get("accepted", false): return fail("Mara no ofrece Helíade")
	if not await walk_to(663): return fail("Oficina: no alcanza hangar para Helíade")
	await tap(KEY_D)
	if not await wait_scene("hangar_transicion.tscn", 120): return fail("no despega hacia Helíade")
	if not await wait_scene("campana_anfitrion.tscn", 400): return fail("no abre viaje a Helíade")
	var host = current_scene
	if host.module.contrato != 2: return fail("viaje apunta al contrato equivocado")
	key(KEY_UP, true)
	await frames(38)
	key(KEY_UP, false)
	for i in 1100:
		if is_instance_valid(host.module) and host.module.scene_file_path.ends_with("heliade.tscn"): break
		await physics_frame
	if not host.module.scene_file_path.ends_with("heliade.tscn") or not is_instance_valid(host.module.player): return fail("viaje no llega a Helíade jugable")
	print("RECORRIDO REAL: Ferruna → Helíade, viaje completo sin preparación")
	if not await orbit_level(host.module, 2): return fail("Helíade: recorrido bloqueado")
	if not await wait_scene("oficina.tscn", 500): return fail("Helíade: no vuelve a Oficina")
	print("RECORRIDO REAL: Helíade resuelta y regreso a Oficina")
	await frames(10)
	key(KEY_LEFT, true)
	key(KEY_S, true)
	for i in 500:
		if current_scene.player.position.x <= 180: break
		await physics_frame
	key(KEY_LEFT, false)
	key(KEY_S, false)
	await frames(4)
	await tap(KEY_D)
	for i in 3: await tap(KEY_D)
	if current_scene.state.get("campaign_completed", 0) != 2: return fail("Mara no cierra Helíade")
	await tap(KEY_D)
	for i in 2: await tap(KEY_D)
	if current_scene.state.get("campaign_contract", 0) != 3 or not current_scene.state.get("accepted", false): return fail("Mara no ofrece Nocturna")
	if not await walk_to(663): return fail("Oficina: no alcanza hangar para Nocturna")
	await tap(KEY_D)
	if not await wait_scene("campana_anfitrion.tscn", 500): return fail("no despega hacia Nocturna")
	host = current_scene
	if host.module.contrato != 3: return fail("viaje apunta al contrato equivocado")
	await tap(KEY_D) # continuar ante el SOS
	for i in 1100:
		if is_instance_valid(host.module) and host.module.scene_file_path.ends_with("nocturna.tscn"): break
		await physics_frame
	if not host.module.scene_file_path.ends_with("nocturna.tscn"): return fail("viaje no llega a Nocturna")
	if not await orbit_level(host.module, 3): return fail("Nocturna: recorrido bloqueado x=%s salud=%s jefe=%s" % [host.module.player.position.x, host.module.player.health, host.module.boss_health])
	if not await wait_scene("oficina.tscn", 500): return fail("Nocturna: no vuelve a Oficina")
	print("RECORRIDO REAL: Nocturna resuelta y regreso a Oficina")
	for number in [4, 5]:
		await frames(10)
		key(KEY_LEFT, true)
		key(KEY_S, true)
		for i in 500:
			if current_scene.player.position.x <= 180: break
			await physics_frame
		key(KEY_LEFT, false)
		key(KEY_S, false)
		await frames(4)
		await tap(KEY_D)
		for i in (2 if number == 5 else 3): await tap(KEY_D)
		if current_scene.state.get("campaign_completed", 0) != number - 1: return fail("Mara no cierra contrato %s" % (number - 1))
		await tap(KEY_D)
		for i in 2: await tap(KEY_D)
		if current_scene.state.get("campaign_contract", 0) != number or not current_scene.state.get("accepted", false): return fail("Mara no ofrece contrato %s" % number)
		if not await walk_to(663): return fail("Oficina: no alcanza hangar contrato %s" % number)
		await tap(KEY_D)
		if not await wait_scene("campana_anfitrion.tscn", 500): return fail("no despega contrato %s" % number)
		host = current_scene
		key(KEY_UP, true)
		await frames(38)
		key(KEY_UP, false)
		var world := "cineria" if number == 4 else "neotera"
		for i in 1100:
			if is_instance_valid(host.module) and host.module.scene_file_path.ends_with(world + "_mvp.tscn"): break
			await physics_frame
		if not host.module.scene_file_path.ends_with(world + "_mvp.tscn"): return fail("viaje no llega a " + world)
		level = host.module
		await frames(5)
		await close_dialog()
		if world == "cineria":
			if not await go_to(130): return fail("Cineria mensajera")
			await tap(KEY_D)
			await close_dialog()
			if not await go_to(160) or not await shoot_until("mercenary_hp"): return fail("Cineria mercenario")
			if not await go_to(205): return fail("Cineria viga")
			await tap(KEY_UP)
			await frames(52)
			if not await go_to(235) or not await jump_to(310) or not await jump_to(400) or not await go_to(465): return fail("Cineria plataformas")
		else:
			if not await go_to(340): return fail("Neotera consola")
			await tap(KEY_D)
			await close_dialog()
		if not await go_to(500) or not await shoot_until("enemy_hp"): return fail(world + " enemigo")
		if number == 4:
			if not await jump_to(510) or not await jump_to(585): return fail("Cineria palanca elevada")
			await tap(KEY_D)
			await close_dialog()
			if not level.muralla_open: return fail("Cineria patio cerrado")
		if number == 5:
			if not await go_to(600) or not await shoot_until("drone_hp"): return fail("Neotera dron")
			if not await go_to(700): return fail("Neotera consola")
			await tap(KEY_D)
			await close_dialog()
			if not level.security_released: return fail("Neotera acceso central")
		if not await go_to(745): return fail(world + " arena")
		await close_dialog()
		if not await fight_boss(world): return fail(world + " jefe")
		await close_dialog()
		if not await go_to(820): return fail(world + " resolución")
		await tap(KEY_D)
		await close_dialog()
		if number == 5:
			if not level.vox_captured: return fail("Neotera: Vox no detenida")
			if not await go_to(995, true): return fail("Neotera: entrada a cinta")
			for i in 300:
				var t: float = fmod(level.clock, 4.0)
				if t >= 1.85 and t < 2.1: break
				await frames(1)
			if not await go_to(1150, true): return fail("Neotera: tramo del pulso")
			await tap(KEY_D)
			await close_dialog()
		if not await wait_scene("oficina.tscn", 500): return fail(world + " no vuelve a Oficina")
		print("RECORRIDO REAL: ", world, " resuelto y regreso a Oficina")
	for number in [6, 7]:
		await frames(10)
		key(KEY_LEFT, true)
		key(KEY_S, true)
		for i in 500:
			if current_scene.player.position.x <= 180: break
			await physics_frame
		key(KEY_LEFT, false)
		key(KEY_S, false)
		await frames(4)
		await tap(KEY_D)
		for i in 3: await tap(KEY_D)
		if current_scene.state.get("campaign_completed", 0) != number - 1: return fail("Mara no cierra contrato %s" % (number - 1))
		await tap(KEY_D)
		for i in 2: await tap(KEY_D)
		if current_scene.state.get("campaign_contract", 0) != number or not current_scene.state.get("accepted", false): return fail("Mara no ofrece contrato %s" % number)
		if not await walk_to(663): return fail("Oficina: no alcanza hangar contrato %s" % number)
		await tap(KEY_D)
		if not await wait_scene("campana_anfitrion.tscn", 500): return fail("no despega contrato %s" % number)
		host = current_scene
		await tap(KEY_D) # Respuesta opcional durante el viaje real.
		for i in 1100:
			if is_instance_valid(host.module) and host.module.scene_file_path.ends_with("brevia.tscn" if number == 6 else "dominio_aureo.tscn"): break
			await physics_frame
		level = host.module
		if not level.scene_file_path.ends_with("brevia.tscn" if number == 6 else "dominio_aureo.tscn"): return fail("viaje no llega a contrato %s" % number)
		var expected := "aviso_enviado" if number == 6 else "senal_registrada"
		if host.state.get("travel_%d" % number, {}).get("incidente_resultado", "") != expected: return fail("viaje %s no conserva respuesta" % number)
		if level.talk.is_empty() or not ("aviso" in level.talk.back().to_lower() if number == 6 else "señal" in level.talk.back().to_lower()): return fail("viaje %s no cambia diálogo" % number)
		key(KEY_S, true)
		var jumped := false
		for n in 400:
			if not is_instance_valid(level) or level.phase == 3: break
			if not level.talk.is_empty(): await tap(KEY_D)
			else:
				var target: float = 790 if level.phase == 1 else 850
				key(KEY_RIGHT, level.x < target)
				if not jumped and level.x > 145 and level.x < 175:
					await tap(KEY_UP)
					jumped = true
				if number == 6 and level.phase == 0 and level.x >= 680 and not level.acceso_archivo and level.archivo_tiempo <= 0: await tap(KEY_D)
				if number == 7 and level.phase == 0 and level.x >= 680 and level.alarm and not level.alarma_acceso_abierto and level.alarma_panel_tiempo <= 0: await tap(KEY_D)
				if level.phase == 2 and level.x > 800: await tap(KEY_D)
				if level.phase != 2 and n % 4 == 0: await tap(KEY_A)
				if level.phase == 1 and n % 12 == 0: await tap(KEY_UP)
			await frames(6)
		key(KEY_RIGHT, false)
		key(KEY_S, false)
		if is_instance_valid(level):
			while is_instance_valid(level) and not level.talk.is_empty(): await tap(KEY_D)
		if not await wait_scene("oficina.tscn", 500): return fail("contrato %s no vuelve a Oficina" % number)
		print("RECORRIDO REAL: contrato ", number, " resuelto y regreso a Oficina")
	for number in [8, 9]:
		await frames(10)
		key(KEY_LEFT, true)
		key(KEY_S, true)
		for i in 500:
			if current_scene.player.position.x <= 180: break
			await physics_frame
		key(KEY_LEFT, false)
		key(KEY_S, false)
		await frames(4)
		await tap(KEY_D)
		for i in 3: await tap(KEY_D)
		if current_scene.state.get("campaign_completed", 0) != number - 1: return fail("Mara no cierra contrato %s" % (number - 1))
		await tap(KEY_D)
		for i in 2: await tap(KEY_D)
		if current_scene.state.get("campaign_contract", 0) != number or not current_scene.state.get("accepted", false): return fail("Mara no ofrece contrato %s" % number)
		if not await walk_to(663): return fail("Oficina: no alcanza hangar contrato %s" % number)
		await tap(KEY_D)
		if not await wait_scene("campana_anfitrion.tscn", 500): return fail("no despega contrato %s" % number)
		host = current_scene
		key(KEY_UP, true)
		await frames(38)
		key(KEY_UP, false)
		var path := "tierra_silente.tscn" if number == 8 else "ultima_brasa.tscn"
		for i in 1100:
			if is_instance_valid(host.module) and host.module.scene_file_path.ends_with(path): break
			await physics_frame
		level = host.module
		if not level.scene_file_path.ends_with(path): return fail("viaje no llega a contrato %s" % number)
		await humanitarian_level(level)
		if not await wait_scene("oficina.tscn", 500): return fail("contrato %s no vuelve a Oficina; x=%s vida=%s piezas=%s" % [number, level.nico.position.x, level.nico.health, level.piezas])
		print("RECORRIDO REAL: contrato ", number, " resuelto y regreso a Oficina")
	await frames(10)
	key(KEY_LEFT, true)
	key(KEY_S, true)
	for i in 500:
		if current_scene.player.position.x <= 180: break
		await physics_frame
	key(KEY_LEFT, false)
	key(KEY_S, false)
	await frames(4)
	await tap(KEY_D)
	for i in 3: await tap(KEY_D)
	if current_scene.state.get("campaign_completed", 0) != 9: return fail("Mara no cierra contrato 9")
	await tap(KEY_D)
	for i in 2: await tap(KEY_D)
	if current_scene.state.get("campaign_contract", 0) != 10 or not current_scene.state.get("accepted", false): return fail("Mara no ofrece Mímesis")
	if not await walk_to(663): return fail("Oficina: no alcanza hangar para Mímesis")
	await tap(KEY_D)
	if not await wait_scene("campana_anfitrion.tscn", 500): return fail("no despega hacia Mímesis")
	host = current_scene
	key(KEY_UP, true)
	await frames(38)
	key(KEY_UP, false)
	for i in 1100:
		if is_instance_valid(host.module) and host.module.scene_file_path.ends_with("mimesis.tscn"): break
		await physics_frame
	level = host.module
	if not level.scene_file_path.ends_with("mimesis.tscn"): return fail("viaje no llega a Mímesis")
	if not await mimesis_level(level): return fail("Mímesis: recorrido bloqueado fase=%s x=%s salud=%s" % [level.fase, level.x, level.salud])
	if not await wait_scene("oficina.tscn", 500): return fail("Mímesis: no vuelve a Oficina")
	await frames(10)
	key(KEY_LEFT, true)
	key(KEY_S, true)
	for i in 500:
		if current_scene.player.position.x <= 180: break
		await physics_frame
	key(KEY_LEFT, false)
	key(KEY_S, false)
	await frames(4)
	await tap(KEY_D)
	for i in 11: await tap(KEY_D)
	if current_scene.state.get("campaign_completed", 0) != 10: return fail("Mara no cierra Mímesis")
	if not await walk_to(663): return fail("Oficina: no alcanza salida final")
	await tap(KEY_D)
	if not await wait_scene("final_campana.tscn", 120): return fail("campaña sin epílogo")
	var final_state: Dictionary = get_meta("campana_final", {})
	if final_state.get("campaign_completed", 0) != 10: return fail("final sin diez contratos cerrados")
	if final_state.get("rusk_suspicion", 0) != 2: return fail("la sospecha sobre Rusk no llegó al final")
	for clue in [["mission_4", "three_cuts_clue"], ["mission_5", "biometric_reader"], ["mission_7", "evidence_copied"], ["mission_9", "mimesis_chart"]]:
		if not final_state.get(clue[0], {}).get(clue[1], false): return fail("falta pista al final: %s" % clue[1])
	var resolution: Dictionary = final_state.get("mission_10", {})
	if not (resolution.get("veyr_detained", false) and resolution.get("evidence_published", false) and resolution.get("rusk_rescued", false)): return fail("final sin resolución completa de Mímesis")
	await tap(KEY_D)
	if not await wait_scene("entrada.tscn", 120): return fail("pantalla final no vuelve al menú")
	print("RECORRIDO REAL: diez contratos, epílogo y retorno al menú completos")
	quit(0)
