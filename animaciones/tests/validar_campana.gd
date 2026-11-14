extends SceneTree

const CAMP = preload("res://scripts/campana.gd")
var checks := 0
var failures := 0

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)

func _initialize() -> void:
	var state := {"accepted": true, "contract_complete": true, "brakk_captured": true, "player_health": 2}
	check(CAMP.current(state) == 1 and not CAMP.finished(state), "Comienza en Ferruna")
	for number in range(1, 11):
		check(CAMP.current(state) == number, "Orden del contrato %d" % number)
		check(CAMP.settle(state), "Cierre %d" % number)
		check(not CAMP.settle(state), "No cerrar dos veces")
		check(state.campaign_completed == number, "Progreso secuencial")
		if number < 10:
			check(CAMP.next_contract(state), "Avance al contrato siguiente")
			check(not state.has("contract_complete") and not state.has("brakk_captured") and state.player_health == 2, "Limpieza local sin perder salud")
			state["accepted"] = true
			state["contract_complete"] = true
	check(CAMP.finished(state) and not CAMP.next_contract(state), "Final sin contrato once")
	check(not CAMP.settle({"accepted": true}), "No cerrar sin resolución")
	check(CAMP.CONTRACTS.size() == 10 and CAMP.CONTRACTS[0].available and not CAMP.CONTRACTS[1].available, "Rutas no integradas bloqueadas")
	print("Campaña: %d comprobaciones, %d fallos" % [checks, failures])
	quit(0 if failures == 0 else 1)
