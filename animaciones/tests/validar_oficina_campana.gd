extends SceneTree

var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	set_meta("oficina_retorno", {"accepted": true, "contract_complete": true, "brakk_captured": true})
	change_scene_to_file("res://scenes/oficina.tscn")
	await scene_changed
	var office = current_scene
	office.player.position = Vector2(155, 144)
	office.interact()
	check(office.state.get("campaign_completed") == 1 and office.state.get("paid"), "Mara cierra Ferruna")
	office.interact()
	check(office.state.get("campaign_contract") == 2 and office.state.get("accepted") and not office.state.has("contract_complete"), "Mara ofrece Helíade")
	office.player.position = Vector2(690, 144)
	office.interact()
	await process_frame
	check(has_meta("hangar_estado") and get_meta("hangar_estado").get("campaign_contract") == 2, "Hangar recibe el contrato Helíade")
	print("Oficina campaña: %d comprobaciones, %d fallos" % [checks, failures])
	quit(0 if failures == 0 else 1)
