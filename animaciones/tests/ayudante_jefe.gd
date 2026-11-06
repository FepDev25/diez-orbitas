extends RefCounted

var tree: SceneTree
var room: Node2D

func _init(t: SceneTree, r: Node2D) -> void:
	tree = t
	room = r

func frames(n: int) -> void:
	for i in range(n):
		await tree.physics_frame
		await tree.process_frame

func key(code: int, pressed: bool) -> void:
	code = preload("res://tests/controles_prueba.gd").actual(code)
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	await tree.process_frame

func tap(code: int) -> void:
	await key(code, true)
	await key(code, false)

func wait_state(target: String, limit: int = 500) -> bool:
	for i in range(limit):
		if room.boss.state == target: return true
		await frames(1)
	return false

func fight() -> bool:
	# Entrada normal desde el extremo izquierdo, sin recolocar a Nico ni al jefe.
	if not await wait_state("recovery"): return false
	await key(KEY_SHIFT, true)
	await key(KEY_D, true)
	await tap(KEY_J)
	for i in range(100):
		if room.player.position.x >= room.boss.position.x + 55: break
		await frames(1)
	await key(KEY_D, false)
	await key(KEY_SHIFT, false)
	await key(KEY_A, true)
	await frames(3)
	await key(KEY_A, false)
	if not await wait_state("exposed"): return false
	for cycle in range(3):
		for shot in range(2 if cycle < 2 else 1):
			await tap(KEY_K)
			await frames(27)
		if room.boss.health <= 0: return true
		if not await wait_state("anticipation"): return false
		var direction: int = -room.boss.facing
		var toward: int = KEY_D if direction > 0 else KEY_A
		var reverse: int = KEY_A if direction > 0 else KEY_D
		await key(KEY_SHIFT, true)
		await key(toward, true)
		for i in range(50):
			if absf(room.player.position.x - room.boss.position.x) < 39: break
			await frames(1)
		await tap(KEY_J)
		for i in range(120):
			if (room.player.position.x - room.boss.position.x) * direction >= 53: break
			await frames(1)
		await key(toward, false)
		await key(KEY_SHIFT, false)
		await key(reverse, true)
		await frames(3)
		await key(reverse, false)
		if not await wait_state("exposed"): return false
	return room.boss.health <= 0
