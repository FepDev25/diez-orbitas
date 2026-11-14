extends Node2D

const CAMPAIGN = preload("res://scripts/campana.gd")
const TRAVEL = preload("res://scenes/viajes_contratos.tscn")
const LEVELS := {
	2: "res://modulos_orbitas/heliade.tscn",
	3: "res://modulos_orbitas/nocturna.tscn",
	4: "res://scenes/cineria_mvp.tscn",
	5: "res://scenes/neotera_mvp.tscn",
	6: "res://misiones_06_07/brevia.tscn",
	7: "res://misiones_06_07/dominio_aureo.tscn",
	8: "res://misiones_08_09/tierra_silente.tscn",
	9: "res://misiones_08_09/ultima_brasa.tscn",
	10: "res://mimesis/mimesis.tscn",
}
var state: Dictionary
var number: int
var module: Node
var pending := false
var wait_time := 0.0
var pending_result: Dictionary = {}

func _ready() -> void:
	state = get_tree().get_meta("campana_estado", {})
	number = int(state.get("campaign_contract", 0))
	if not LEVELS.has(number):
		push_error("Contrato inválido para anfitrión: %d" % number)
		return
	if get_tree().get_meta("campana_etapa", "viaje") == "nivel":
		start_level()
	else:
		module = TRAVEL.instantiate()
		module.contrato = number
		module.viaje_terminado.connect(_travel_finished)
		add_child(module)

func _travel_finished(contract: int, result: Dictionary) -> void:
	if contract != number: return
	state["travel_%d" % number] = result.duplicate(true)
	get_tree().set_meta("campana_etapa", "nivel")
	module.queue_free()
	call_deferred("start_level")

func start_level() -> void:
	module = load(LEVELS[number]).instantiate()
	if number in [6, 7]:
		module.travel_context = state.get("travel_%d" % number, {}).duplicate(true)
	if number in [2, 3]:
		module.contract_resolved.connect(_resolved_world)
	elif number in [4, 5]:
		module.completed.connect(_resolved)
	elif number in [6, 7, 8, 9]:
		module.mission_completed.connect(_resolved)
	else:
		module.finalizado.connect(_resolved)
	add_child(module)

func _resolved_world(world: String, result: Dictionary) -> void:
	if world != ("heliade" if number == 2 else "nocturna"): return
	_resolved(result)

func _resolved(result: Dictionary) -> void:
	if pending: return
	if result.has("mission") and int(result["mission"]) != number: return
	if number == 10 and not (result.get("veyr_detained", false) and result.get("evidence_published", false) and result.get("rusk_rescued", false)):
		push_error("Mímesis terminó sin resolver la conspiración")
		return
	pending_result = result.duplicate(true)
	pending = true
	# En 2/3 el mensaje final no tiene diálogo que cerrar.
	wait_time = 3.0 if number in [2, 3] else 0.0

func _process(delta: float) -> void:
	if not pending: return
	# Los módulos 2/3 reinician in situ, sin recargar al anfitrión.
	if number in [2, 3] and not module.finished:
		pending = false
		pending_result.clear()
		return
	wait_time -= delta
	if wait_time > 0: return
	if number in [4, 5] and not module.lines.is_empty(): return
	if number in [6, 7] and not module.talk.is_empty(): return
	if number in [8, 9] and module.dialogo != "": return
	pending = false
	CAMPAIGN.register_result(state, number, pending_result)
	state["contract_complete"] = true
	get_tree().remove_meta("campana_estado")
	get_tree().remove_meta("campana_etapa")
	# Los viajes 2–10 solo implementan ida; no reutilizar el planeta de Ferruna.
	get_tree().set_meta("hangar_estado", state)
	get_tree().set_meta("hangar_regreso", true)
	get_tree().call_deferred("change_scene_to_file", "res://scenes/hangar_transicion.tscn")
