extends RefCounted
const DIALOGUE = preload("res://scripts/dialogo_breve.gd")

static func show(owner: Node, actor: CharacterBody2D) -> void:
 var dialogue = DIALOGUE.new()
 owner.add_child(dialogue)
 dialogue.start(actor, [["OFICINA", "Galería no disponible durante la\ncampaña. El progreso es temporal."]])
