extends RefCounted

# Orden y objetivos de History.md; la disponibilidad se habilita al integrar
# explícitamente cada destino con el viaje, no solo al crear una escena.
const CONTRACTS = [
	{"world": "Ferruna", "target": "Brakk", "available": true},
	{"world": "Helíade", "target": "Talos el Falso Oráculo", "available": false},
	{"world": "Nocturna", "target": "Lady Véspera", "available": false},
	{"world": "Cineria", "target": "Ser Caldor", "available": false},
	{"world": "Neotera", "target": "Dra. Keira Vox", "available": false},
	{"world": "Brevía", "target": "Miro", "available": false},
	{"world": "Dominio Áureo", "target": "Lía Orsen", "available": false},
	{"world": "Tierra Silente", "target": "Vorrek", "available": false},
	{"world": "Última Brasa", "target": "Krann", "available": false},
	{"world": "Mímesis", "target": "El Archivista", "available": false},
]

static func current(state: Dictionary) -> int:
	return clampi(int(state.get("campaign_contract", 1)), 1, CONTRACTS.size())

static func finished(state: Dictionary) -> bool:
	return int(state.get("campaign_completed", 0)) >= CONTRACTS.size()

static func settle(state: Dictionary) -> bool:
	if not state.get("contract_complete", false) or state.get("paid", false):
		return false
	state["paid"] = true
	state["campaign_completed"] = maxi(int(state.get("campaign_completed", 0)), current(state))
	return true

static func next_contract(state: Dictionary) -> bool:
	if not state.get("paid", false) or finished(state):
		return false
	state["campaign_contract"] = current(state) + 1
	# Los datos de encuentro son locales a la misión, no progreso de campaña.
	for key in ["accepted", "contract_complete", "paid", "brakk_captured", "cargo_recovered", "boss_health", "boss_position", "boss_facing", "guard_health", "guard_position", "guard_defeated", "automaton_health", "automaton_defeated", "gate_open"]:
		state.erase(key)
	return true
