extends RefCounted

# Orden y objetivos de History.md; la disponibilidad se habilita al integrar
# explícitamente cada destino con el viaje, no solo al crear una escena.
const CONTRACTS = [
	{"world": "Ferruna", "target": "Brakk", "available": true},
	{"world": "Helíade", "target": "Talos el Falso Oráculo", "available": true},
	{"world": "Nocturna", "target": "Lady Véspera", "available": true},
	{"world": "Cineria", "target": "Ser Caldor", "available": true},
	{"world": "Neotera", "target": "Dra. Keira Vox", "available": true},
	{"world": "Brevía", "target": "Miro", "available": true},
	{"world": "Dominio Áureo", "target": "Lía Orsen", "available": true},
	{"world": "Tierra Silente", "target": "Vorrek", "available": true},
	{"world": "Última Brasa", "target": "Krann", "available": true},
	{"world": "Mímesis", "target": "El Archivista", "available": true},
]

const BRIEFINGS = [
	[],
	[["MARA", "Helíade: Talos desvía tributos\ny hace desaparecer caravanas."], ["MARA", "Desenmascara al falso oráculo\ny detén al responsable."]],
	[["MARA", "Nocturna necesita suministros\nmédicos retenidos por Véspera."], ["MARA", "Localiza la carga y detén a\nla responsable del tráfico."]],
	[["MARA", "Cineria: orden excepcional del\ndirector. Busca a Ser Caldor."], ["MARA", "El expediente lo acusa de una\nmatanza. Comprueba los hechos."]],
	[["MARA", "Neotera: Keira Vox sabotea\ninfraestructuras automatizadas."], ["MARA", "Detén los sabotajes y devuelve\nel control a mantenimiento."]],
	[["MARA", "En Brevía, Miro altera registros\ny roba herencias y raciones."], ["MARA", "Detén al falsificador y devuelve\nlos expedientes al archivo."]],
	[["MARA", "Dominio Áureo reclama a Lía Orsen\npor un supuesto sabotaje."], ["MARA", "La orden viene del director.\nRevisa bien el expediente."]],
	[["MARA", "Tierra Silente: Vorrek saquea\nfiltros y generadores de refugios."], ["MARA", "Detén al saqueador y recupera\nlos suministros humanitarios."]],
	[["MARA", "Última Brasa: Krann intercepta\naire y comida de supervivientes."], ["MARA", "Recupera los suministros y\nentrega a Krann a la justicia."]],
	[["MARA", "Mímesis: Rusk busca al llamado\nArchivista por suplantación."], ["ENA", "La ruta coincide con las pruebas.\nLleva el lector de Neotera."]],
]

static func current(state: Dictionary) -> int:
	return clampi(int(state.get("campaign_contract", 1)), 1, CONTRACTS.size())

static func finished(state: Dictionary) -> bool:
	return int(state.get("campaign_completed", 0)) >= CONTRACTS.size()

static func register_result(state: Dictionary, number: int, result: Dictionary) -> void:
	state["mission_%d" % number] = result.duplicate(true)
	if number == 4 and result.get("three_cuts_clue", false):
		state["rusk_suspicion"] = maxi(int(state.get("rusk_suspicion", 0)), 1)
	if number == 7 and result.get("evidence_copied", false):
		state["rusk_suspicion"] = maxi(int(state.get("rusk_suspicion", 0)), 2)

static func missing_mimesis_clues(state: Dictionary) -> Array[String]:
	var missing: Array[String] = []
	for clue in [["mission_4", "three_cuts_clue", "la insignia de Caldor"], ["mission_5", "biometric_reader", "el lector de Neotera"], ["mission_7", "evidence_copied", "las copias de Lía"], ["mission_9", "mimesis_chart", "la carta de Tera"]]:
		if not state.get(clue[0], {}).get(clue[1], false):
			missing.append(clue[2])
	return missing

static func settle(state: Dictionary) -> bool:
	if not state.get("contract_complete", false) or state.get("paid", false):
		return false
	if current(state) == 1:
		# Ferruna precede al anfitrión común; conservar sus hechos antes de
		# limpiar los datos de sala al aceptar el siguiente contrato.
		state["mission_1"] = {
			"brakk_captured": state.get("brakk_captured", false),
			"cargo_recovered": state.get("cargo_recovered", false),
		}
	state["paid"] = true
	state["campaign_completed"] = maxi(int(state.get("campaign_completed", 0)), current(state))
	return true

static func next_contract(state: Dictionary) -> bool:
	if not state.get("paid", false) or finished(state):
		return false
	state["campaign_contract"] = current(state) + 1
	# Los datos de encuentro son locales a la misión, no progreso de campaña.
	for key in ["accepted", "contract_complete", "paid", "brakk_captured", "cargo_recovered", "boss_health", "boss_position", "boss_facing", "guard_health", "guard_position", "guard_defeated", "automata_health", "automata_position", "automaton_health", "automaton_defeated", "gate_open", "player_facing_left"]:
		state.erase(key)
	return true
