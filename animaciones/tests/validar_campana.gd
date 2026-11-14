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
	var investigacion := {}
	CAMP.register_result(investigacion, 4, {"three_cuts_clue": true})
	check(investigacion.get("rusk_suspicion", 0) == 1, "Caldor despierta sospechas")
	CAMP.register_result(investigacion, 7, {"evidence_copied": true})
	check(investigacion.get("rusk_suspicion", 0) == 2, "Las pruebas de Lía refuerzan la sospecha")
	CAMP.register_result(investigacion, 8, {})
	check(investigacion.get("rusk_suspicion", 0) == 2, "La sospecha persiste entre contratos")
	var pistas := {"mission_4": {"three_cuts_clue": true}, "mission_5": {"biometric_reader": true}, "mission_7": {"evidence_copied": true}, "mission_9": {"mimesis_chart": true}}
	check(CAMP.missing_mimesis_clues(pistas).is_empty(), "Las cuatro pruebas habilitan la ruta")
	for entry in [["mission_4", "three_cuts_clue"], ["mission_5", "biometric_reader"], ["mission_7", "evidence_copied"], ["mission_9", "mimesis_chart"]]:
		var incomplete := pistas.duplicate(true)
		incomplete[entry[0]][entry[1]] = false
		check(CAMP.missing_mimesis_clues(incomplete).size() == 1, "Detecta pista ausente: %s" % entry[1])
	check(CAMP.missing_mimesis_clues({}).size() == 4, "No inventa pistas sin resultados")
	var ferruna := {"contract_complete": true, "brakk_captured": true, "cargo_recovered": true, "automata_health": 0, "automata_position": Vector2(4, 5), "player_facing_left": true, "health": 2}
	check(CAMP.settle(ferruna), "Cierre de Ferruna conserva resultado")
	check(ferruna.get("mission_1", {}).get("brakk_captured", false) and ferruna.get("mission_1", {}).get("cargo_recovered", false), "Captura y carga quedan en historial")
	check(CAMP.next_contract(ferruna), "Avanza tras Ferruna")
	check(not ferruna.has("automata_health") and not ferruna.has("automata_position") and not ferruna.has("player_facing_left"), "Limpia estado local real de Ferruna")
	check(ferruna.get("mission_1", {}).get("brakk_captured", false) and ferruna.get("mission_1", {}).get("cargo_recovered", false), "Historial sobrevive al avance")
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
	check(CAMP.CONTRACTS.size() == 10 and CAMP.CONTRACTS.all(func(c): return c.available), "Diez rutas de prototipo habilitadas")
	print("Campaña: %d comprobaciones, %d fallos" % [checks, failures])
	quit(0 if failures == 0 else 1)
