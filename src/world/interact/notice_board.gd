class_name NoticeBoard
extends Interactable
## Tablón de contratos.

@export var contracts: Array[StringName] = []

func _setup() -> void:
	prompt = "Mirar el tablón"
	use_sound = &"ui_pagina"
	use_size = Vector3(1.8, 2.0, 0.5)
	add_child(Props.model("tablon_misiones", Vector3(1.6, 1.8, 0.12), Color(0.36, 0.25, 0.15)))

## Contratos que se pueden tomar ahora (lista vacía = todos los repetibles).
func available() -> Array[StringName]:
	var out: Array[StringName] = []
	for q: QuestDefinition in Database.all(&"quest"):
		if q.repeatable and QuestPlaces.here(q) and (contracts.is_empty() or contracts.has(q.id)) and QuestService.can_start(q.id):
			out.append(q.id)
	return out

func _use(_player: Node) -> bool:
	if not QuestService.tutorial_done():
		say("Primero terminá tu prueba de clase.")
		return true
	UiManager.open(&"misiones", {"tablon": true, "contratos": available()})
	vfx(Color(0.8, 0.7, 0.5), 6, 1.4)
	return true
