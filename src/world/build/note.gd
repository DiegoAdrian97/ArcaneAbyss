class_name Note
extends Interactable
## Note or hint: opens the dialogue with the same id and sets leida_<id>.

@export var dialogue_id: StringName


func _setup() -> void:
	prompt = "Leer la nota" if String(dialogue_id).begins_with("nota") else "Examinar"
	use_sound = &"ui_pagina"
	use_size = Vector3(0.8, 1.3, 0.8)
	add_child(Props.box(Vector3(0.08, 0.9, 0.08), Color(0.25, 0.18, 0.12), Vector3(0, 0.45, 0)))
	add_child(Props.box(Vector3(0.34, 0.26, 0.04), Color(0.72, 0.65, 0.48), Vector3(0, 1.0, 0), 0.25))


func _use(_player: Node) -> bool:
	GameSession.set_flag(StringName("leida_" + dialogue_id), true)
	EventBus.dialogue_requested.emit(&"", dialogue_id)
	return true
